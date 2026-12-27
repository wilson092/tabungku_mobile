"""Create the two local development accounts using passwords from backend/.env."""

import os
import sys

from dotenv import load_dotenv

from app.database import connection, initialize_database
from app.security import configured_secret, hash_password


def main() -> None:
    load_dotenv()
    configured_secret()
    credentials = {
        "andi": os.getenv("SEED_ANDI_PASSWORD", ""),
        "budi": os.getenv("SEED_BUDI_PASSWORD", ""),
    }
    missing = [username for username, password in credentials.items() if len(password) < 8]
    if missing:
        print(
            "Set SEED_ANDI_PASSWORD and SEED_BUDI_PASSWORD in backend/.env "
            "(each at least 8 characters). No accounts were seeded.",
            file=sys.stderr,
        )
        raise SystemExit(1)

    initialize_database()
    with connection() as conn:
        for username, password in credentials.items():
            conn.execute(
                "INSERT INTO users (username, password_hash) VALUES (?, ?) "
                "ON CONFLICT(username) DO UPDATE SET password_hash = excluded.password_hash",
                (username, hash_password(password)),
            )
    print("Seed accounts andi and budi are ready (passwords were read from .env).")


if __name__ == "__main__":
    main()