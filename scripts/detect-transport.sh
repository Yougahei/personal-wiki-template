#!/usr/bin/env bash
# Detect available vault transport. Filesystem is always the safe default.

set -euo pipefail

VAULT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
META_DIR="${VAULT_ROOT}/.vault-meta"
OUT="${META_DIR}/transport.json"
MODE="write"
QUIET=false

while [ $# -gt 0 ]; do
  case "$1" in
    --peek) MODE="peek" ;;
    --force) MODE="write" ;;
    --quiet) QUIET=true ;;
    -h|--help)
      echo "Usage: scripts/detect-transport.sh [--peek] [--force] [--quiet]"
      exit 0
      ;;
    *) echo "ERR: unknown flag: $1" >&2; exit 2 ;;
  esac
  shift
done

mkdir -p "$META_DIR"

json_string() {
  python3 -c 'import json,sys; print(json.dumps(sys.stdin.read().strip()), end="")'
}

timestamp="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
cli_present=false
cli_binary=""
cli_version=""

if command -v obsidian-cli >/dev/null 2>&1; then
  cli_present=true
  cli_binary="obsidian-cli"
  cli_version="$(obsidian-cli --version 2>/dev/null | head -1 || true)"
fi

preferred="filesystem"
if [ "$cli_present" = true ]; then
  fallback='["filesystem","cli"]'
else
  fallback='["filesystem"]'
fi

obsidian_running=false
if command -v pgrep >/dev/null 2>&1 && pgrep -if 'obsidian' >/dev/null 2>&1; then
  obsidian_running=true
fi

cli_binary_json="$(printf '%s' "$cli_binary" | json_string)"
cli_version_json="$(printf '%s' "$cli_version" | json_string)"

payload="$(cat <<JSON
{
  "schema_version": 1,
  "detected_at": "${timestamp}",
  "preferred": "${preferred}",
  "fallback_chain": ${fallback},
  "manual_override": false,
  "transports": {
    "cli": {
      "present": ${cli_present},
      "binary": ${cli_binary_json},
      "version": ${cli_version_json}
    },
    "filesystem": {
      "present": true,
      "notes": "Always available in Codex/Claude file workspace."
    },
    "mcp": {
      "present": null,
      "notes": "Not auto-configured in v2. Configure later if needed."
    }
  },
  "obsidian_running": ${obsidian_running}
}
JSON
)"

if [ "$MODE" = "peek" ]; then
  printf '%s\n' "$payload"
else
  printf '%s\n' "$payload" > "$OUT"
  $QUIET || printf '%s\n' "$payload"
fi
