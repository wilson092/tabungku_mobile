from __future__ import annotations

from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient

from app.database import connection
from app.main import app
from app.security import hash_password


@pytest.fixture
def client(tmp_path, monkeypatch):
    monkeypatch.setenv("JWT_SECRET", "test-only-secret-with-more-than-32-characters")
    monkeypatch.setenv("ACCESS_TOKEN_EXPIRE_MINUTES", "60")
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "test.sqlite3"))
    with TestClient(app) as test_client:
        yield test_client


def create_user(username: str, password: str) -> int:
    with connection() as conn:
        cursor = conn.execute(
            "INSERT INTO users (username, password_hash) VALUES (?, ?)",
            (username, hash_password(password)),
        )
        return cursor.lastrowid


def login(client: TestClient, username: str, password: str) -> str:
    response = client.post(
        "/auth/login", data={"username": username, "password": password}
    )
    assert response.status_code == 200
    return response.json()["access_token"]


def test_register_login_me_and_wrong_password(client):
    registered = client.post(
        "/auth/register", json={"username": "andi", "password": "password-andi"}
    )
    assert registered.status_code == 201
    assert registered.json() == {"id": 1, "username": "andi"}
    assert client.post(
        "/auth/register", json={"username": "andi", "password": "password-andi"}
    ).status_code == 409

    token = login(client, "andi", "password-andi")
    assert client.get("/auth/me", headers={"Authorization": f"Bearer {token}"}).json() == {
        "id": 1,
        "username": "andi",
    }
    assert client.post(
        "/auth/login", data={"username": "andi", "password": "incorrect-password"}
    ).status_code == 401


def test_registration_rejects_short_password(client):
    response = client.post(
        "/auth/register", json={"username": "andi", "password": "short"}
    )
    assert response.status_code == 422


def test_protected_endpoint_rejects_missing_and_malformed_tokens(client):
    assert client.get("/auth/me").status_code == 401
    assert client.get(
        "/auth/me", headers={"Authorization": "Bearer definitely-not-a-jwt"}
    ).status_code == 401


def test_cors_preflight_allows_localhost_8080(client):
    response = client.options(
        "/transactions",
        headers={
            "Origin": "http://localhost:8080",
            "Access-Control-Request-Method": "POST",
            "Access-Control-Request-Headers": "authorization,content-type",
        },
    )
    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "http://localhost:8080"
    assert "POST" in response.headers["access-control-allow-methods"]
    assert "authorization" in response.headers["access-control-allow-headers"].lower()


def test_transaction_create_list_detail_and_validation(client):
    create_user("andi", "password-andi")
    token = login(client, "andi", "password-andi")
    headers = {"Authorization": f"Bearer {token}"}
    payload = {
        "judul": "Gaji",
        "jenis": "pemasukan",
        "nominal": 5000000,
        "tanggal": "2026-12-24",
        "catatan": None,
    }
    created = client.post("/transactions", json=payload, headers=headers)
    assert created.status_code == 201
    transaction = created.json()
    assert transaction["user_id"] == 1
    assert transaction["judul"] == "Gaji"
    assert client.get("/transactions", headers=headers).json() == [transaction]
    assert client.get(f"/transactions/{transaction['id']}", headers=headers).json() == transaction

    invalid = {**payload, "nominal": 0}
    assert client.post("/transactions", json=invalid, headers=headers).status_code == 422
    invalid = {**payload, "jenis": "transfer"}
    assert client.post("/transactions", json=invalid, headers=headers).status_code == 422
    assert client.post("/transactions", json=payload).status_code == 401


def test_user_cannot_list_or_read_another_users_transactions(client):
    andi_id = create_user("andi", "password-andi")
    create_user("budi", "password-budi")
    andi_token = login(client, "andi", "password-andi")
    budi_token = login(client, "budi", "password-budi")
    andi_headers = {"Authorization": f"Bearer {andi_token}"}
    budi_headers = {"Authorization": f"Bearer {budi_token}"}

    created = client.post(
        "/transactions",
        json={
            "judul": "Milik Andi",
            "jenis": "pengeluaran",
            "nominal": 10000,
            "tanggal": "2026-12-24",
        },
        headers=andi_headers,
    )
    assert created.status_code == 201, created.text
    transaction_id = created.json()["id"]

    assert client.get("/transactions", headers=andi_headers).json()[0]["user_id"] == andi_id
    assert client.get("/transactions", headers=budi_headers).json() == []
    assert client.get(f"/transactions/{transaction_id}", headers=budi_headers).status_code == 404


def test_expired_token_is_rejected(client):
    user_id = create_user("andi", "password-andi")
    # Re-encode with an expiration in the past to verify the protected endpoint's behavior.
    import jwt

    expired = jwt.encode(
        {
            "sub": str(user_id),
            "iat": datetime.now(timezone.utc) - timedelta(minutes=3),
            "exp": datetime.now(timezone.utc) - timedelta(minutes=2),
        },
        "test-only-secret-with-more-than-32-characters",
        algorithm="HS256",
    )
    response = client.get("/auth/me", headers={"Authorization": f"Bearer {expired}"})
    assert response.status_code == 401
    assert "kedaluwarsa" in response.json()["detail"]


def test_detail_of_missing_transaction_returns_404(client):
    create_user("andi", "password-andi")
    token = login(client, "andi", "password-andi")
    response = client.get("/transactions/999", headers={"Authorization": f"Bearer {token}"})
    assert response.status_code == 404