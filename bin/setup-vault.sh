#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p raw/unprocessed/{web,files,conversations} raw/processed raw/assets
mkdir -p wiki/{sources,concepts,entities,synthesis,questions,projects,meta}
mkdir -p .vault-meta/{locks,lint} .obsidian/snippets
bash scripts/detect-transport.sh --force --quiet
echo "personal-wiki vault structure is ready."

