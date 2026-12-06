#!/usr/bin/env bash
# Shared helpers: load .env from project root.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
[ -f .env ] || { echo "Missing .env (cp .env.example .env)"; exit 1; }
set -a; . ./.env; set +a
mkdir -p "$DUMPS_DIR" "$RESTORE_DIR"
KOPIA_EXEC=(docker compose exec -T kopia kopia)
