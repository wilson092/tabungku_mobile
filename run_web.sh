#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
exec flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=http://localhost:8000
