#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 -m json.tool hooks/hooks.json >/dev/null
mkdir -p .vault-meta
touch .vault-meta/auto-commit.disabled
echo "hooks/hooks.json is valid. Auto-commit remains disabled via .vault-meta/auto-commit.disabled."

