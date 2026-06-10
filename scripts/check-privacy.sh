#!/usr/bin/env bash
# Ensure private raw source bodies are not tracked by Git.

set -euo pipefail

VAULT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$VAULT_ROOT"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERR: not inside a git repository" >&2
  exit 2
fi

tracked_raw="$(git ls-files 'raw/unprocessed/**' 'raw/processed/**' 'raw/assets/**' | grep -v '/.gitkeep$' || true)"
if [ -n "$tracked_raw" ]; then
  echo "ERR: raw source bodies are tracked:" >&2
  printf '%s\n' "$tracked_raw" >&2
  exit 1
fi

tmp_files=(
  "raw/unprocessed/web/.privacy-check.tmp"
  "raw/processed/.privacy-check.tmp"
  "raw/assets/.privacy-check.tmp"
)

cleanup() {
  rm -f "${tmp_files[@]}"
}
trap cleanup EXIT

for path in "${tmp_files[@]}"; do
  mkdir -p "$(dirname "$path")"
  printf 'privacy-check\n' > "$path"
done

if ! git check-ignore "${tmp_files[@]}" >/dev/null; then
  echo "ERR: .gitignore does not ignore raw private paths" >&2
  exit 1
fi

echo "PRIVACY_OK: raw source bodies are ignored and untracked"

