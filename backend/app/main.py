from __future__ import annotations

import os
import sqlite3
from contextlib import asynccontextmanager
from datetime import date
from typing import Annotated, Literal

from dotenv import load_dotenv
from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from pydantic import BaseModel, ConfigDict, Field, StringConstraints

from .database import connection, initialize_database
from .security import (
    configured_secret,
    create_access_token,
    decode_access_token,
    hash_password,
    verify_password,
)

load_dotenv()
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")
Username = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=50)]
Password = Annotated[str, StringConstraints(min_length=8, max_length=128)]


@asynccontextmanager
async def lifespan(_: FastAPI):
    configured_secret()
    initialize_database()
    yield


app = FastAPI(title="TabungKu API", version="1.0.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:8080"],
    allow_credentials=False,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "Accept"],
)


class RegisterRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    username: Username
    password: Password


class UserResponse(BaseModel):
    id: int
    username: str


class TransactionCreate(BaseModel):
    model_config = ConfigDict(extra="forbid")
    judul: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=120)]
    jenis: Literal["pemasukan", "pengeluaran"]
    nominal: int = Field(gt=0)
    tanggal: date
    catatan: Annotated[str, StringConstraints(max_length=1000)] | None = None


class TransactionResponse(BaseModel):
    id: int
    judul: str
    jenis: Literal["pemasukan", "pengeluaran"]
    nominal: int
    tanggal: date
    catatan: str | None
    user_id: int


def current_user(token: Annotated[str, Depends(oauth2_scheme)]) -> dict:
    try:
        payload = decode_access_token(token, configured_secret())
        user_id = int(payload["sub"])
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Sesi tidak valid atau telah kedaluwarsa.",
            headers={"WWW-Authenticate": "Bearer"},
        ) from exc
    with connection() as conn:
        row = conn.execute("SELECT id, username FROM users WHERE id = ?", (user_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=401, detail="Sesi tidak valid atau telah kedaluwarsa.")
    return dict(row)


@app.post("/auth/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def register(request: RegisterRequest):
    try:
        with connection() as conn:
            cursor = conn.execute(
                "INSERT INTO users (username, password_hash) VALUES (?, ?)",
                (request.username, hash_password(request.password)),
            )
            return {"id": cursor.lastrowid, "username": request.username}
    except sqlite3.IntegrityError as exc:
        raise HTTPException(status_code=409, detail="Username sudah digunakan.") from exc


@app.post("/auth/login")
def login(form: Annotated[OAuth2PasswordRequestForm, Depends()]):
    with connection() as conn:
        user = conn.execute(
            "SELECT id, username, password_hash FROM users WHERE username = ? COLLATE NOCASE",
            (form.username.strip(),),
        ).fetchone()
    if user is None or not verify_password(form.password, user["password_hash"]):
        raise HTTPException(
            status_code=401,
            detail="Username atau kata sandi salah.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    expires_minutes = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60"))
    if expires_minutes < 1:
        raise HTTPException(status_code=500, detail="Konfigurasi masa berlaku token tidak valid.")
    return {
        "access_token": create_access_token(user["id"], configured_secret(), expires_minutes),
        "token_type": "bearer",
        "expires_in": expires_minutes * 60,
    }


@app.get("/auth/me", response_model=UserResponse)
def me(user: Annotated[dict, Depends(current_user)]):
    return user


@app.get("/transactions", response_model=list[TransactionResponse])
def list_transactions(user: Annotated[dict, Depends(current_user)]):
    with connection() as conn:
        rows = conn.execute(
            "SELECT id, judul, jenis, nominal, tanggal, catatan, user_id "
            "FROM transactions WHERE user_id = ? ORDER BY tanggal DESC, id DESC",
            (user["id"],),
        ).fetchall()
    return [dict(row) for row in rows]


@app.get("/transactions/{transaction_id}", response_model=TransactionResponse)
def get_transaction(transaction_id: int, user: Annotated[dict, Depends(current_user)]):
    with connection() as conn:
        row = conn.execute(
            "SELECT id, judul, jenis, nominal, tanggal, catatan, user_id "
            "FROM transactions WHERE id = ? AND user_id = ?",
            (transaction_id, user["id"]),
        ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Data tidak ditemukan.")
    return dict(row)


@app.post(
    "/transactions",
    response_model=TransactionResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_transaction(
    request: TransactionCreate, user: Annotated[dict, Depends(current_user)]
):
    with connection() as conn:
        cursor = conn.execute(
            "INSERT INTO transactions (user_id, judul, jenis, nominal, tanggal, catatan) "
            "VALUES (?, ?, ?, ?, ?, ?)",
            (
                user["id"],
                request.judul,
                request.jenis,
                request.nominal,
                request.tanggal.isoformat(),
                request.catatan,
            ),
        )
        row = conn.execute(
            "SELECT id, judul, jenis, nominal, tanggal, catatan, user_id "
            "FROM transactions WHERE id = ?",
            (cursor.lastrowid,),
        ).fetchone()
    return dict(row)