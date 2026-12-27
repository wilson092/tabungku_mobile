#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT/backend"
if [[ ! -x .venv/bin/python ]]; then
  echo "Backend virtualenv hilang/rusak. Jalankan: python3 -m venv backend/.venv && backend/.venv/bin/python -m pip install -r backend/requirements.txt" >&2
  exit 1
fi
if [[ ! -f .env ]]; then
  echo "backend/.env belum ada. Isi JWT_SECRET, SEED_ANDI_PASSWORD, SEED_BUDI_PASSWORD dahulu." >&2
  exit 1
fi
.venv/bin/python seed.py
exec .venv/bin/python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
