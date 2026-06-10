#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 scripts/retrieve-lite.py "personal wiki" --top 3 >/dev/null || true
echo "retrieve-lite is available. Use: python3 scripts/retrieve-lite.py \"query\" --top 5"

