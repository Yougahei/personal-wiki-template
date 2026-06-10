#!/usr/bin/env bash
# List raw files waiting for ingest.

set -euo pipefail

VAULT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$VAULT_ROOT"

find raw/unprocessed \
  -type f \
  ! -name ".gitkeep" \
  ! -name ".DS_Store" \
  -print | sort

