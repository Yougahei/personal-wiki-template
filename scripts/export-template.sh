#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXPORT_DIR_INPUT="${1:-"${ROOT}/../personal-wiki-template-export"}"
EXPORT_PARENT="$(dirname "${EXPORT_DIR_INPUT}")"
EXPORT_BASE="$(basename "${EXPORT_DIR_INPUT}")"
mkdir -p "${EXPORT_PARENT}"
EXPORT_PARENT="$(cd "${EXPORT_PARENT}" && pwd)"
EXPORT_DIR="${EXPORT_PARENT}/${EXPORT_BASE}"

case "${EXPORT_DIR}" in
  "${ROOT}"|"${ROOT}/"*)
    echo "Refusing to export inside the working vault: ${EXPORT_DIR}" >&2
    exit 1
    ;;
esac

copy_file() {
  local src="$1"
  local dst="${2:-$1}"
  if [[ -f "${ROOT}/${src}" ]]; then
    mkdir -p "$(dirname "${EXPORT_DIR}/${dst}")"
    cp "${ROOT}/${src}" "${EXPORT_DIR}/${dst}"
  fi
}

copy_dir() {
  local src="$1"
  if [[ -d "${ROOT}/${src}" ]]; then
    mkdir -p "$(dirname "${EXPORT_DIR}/${src}")"
    cp -R "${ROOT}/${src}" "${EXPORT_DIR}/${src}"
  fi
}

write_file() {
  local dst="$1"
  mkdir -p "$(dirname "${EXPORT_DIR}/${dst}")"
  cat > "${EXPORT_DIR}/${dst}"
}

rm -rf "${EXPORT_DIR}"
mkdir -p "${EXPORT_DIR}"

copy_file "README.template.md" "README.md"
copy_file ".gitignore"
copy_file "AGENTS.md"
copy_file "CLAUDE.md"
copy_file "WIKI.md"

copy_dir "commands"
copy_dir "hooks"
copy_dir "agents"
copy_dir "bin"
copy_dir "scripts"
copy_dir ".claude-plugin"

mkdir -p "${EXPORT_DIR}/.obsidian"
copy_file ".obsidian/app.json"
copy_file ".obsidian/appearance.json"
copy_file ".obsidian/graph.json"
copy_file ".obsidian/community-plugins.json"
copy_file ".obsidian/core-plugins.json"
copy_dir ".obsidian/snippets"

mkdir -p \
  "${EXPORT_DIR}/raw/unprocessed/web" \
  "${EXPORT_DIR}/raw/unprocessed/files" \
  "${EXPORT_DIR}/raw/unprocessed/conversations" \
  "${EXPORT_DIR}/raw/processed" \
  "${EXPORT_DIR}/raw/assets" \
  "${EXPORT_DIR}/wiki/sources" \
  "${EXPORT_DIR}/wiki/concepts" \
  "${EXPORT_DIR}/wiki/entities" \
  "${EXPORT_DIR}/wiki/synthesis" \
  "${EXPORT_DIR}/wiki/questions" \
  "${EXPORT_DIR}/wiki/projects" \
  "${EXPORT_DIR}/wiki/meta" \
  "${EXPORT_DIR}/.vault-meta/locks" \
  "${EXPORT_DIR}/.vault-meta/lint"

touch \
  "${EXPORT_DIR}/raw/unprocessed/web/.gitkeep" \
  "${EXPORT_DIR}/raw/unprocessed/files/.gitkeep" \
  "${EXPORT_DIR}/raw/unprocessed/conversations/.gitkeep" \
  "${EXPORT_DIR}/raw/processed/.gitkeep" \
  "${EXPORT_DIR}/raw/assets/.gitkeep" \
  "${EXPORT_DIR}/wiki/entities/.gitkeep" \
  "${EXPORT_DIR}/wiki/questions/.gitkeep" \
  "${EXPORT_DIR}/wiki/projects/.gitkeep" \
  "${EXPORT_DIR}/.vault-meta/locks/.gitkeep" \
  "${EXPORT_DIR}/.vault-meta/lint/.gitkeep"

cat > "${EXPORT_DIR}/.vault-meta/auto-commit.disabled" <<'EOF'
Auto-commit hooks are disabled by default.
Remove this file only after reviewing the hook behavior.
EOF

cat > "${EXPORT_DIR}/.vault-meta/transport.json" <<'EOF'
{
  "schema_version": 1,
  "detected_at": "",
  "preferred": "filesystem",
  "fallback_chain": ["filesystem"],
  "manual_override": false,
  "transports": {
    "cli": {
      "present": false,
      "binary": "",
      "version": ""
    },
    "filesystem": {
      "present": true,
      "notes": "Always available when the agent can read and write this vault folder."
    },
    "mcp": {
      "present": null,
      "notes": "Optional future enhancement. Not required for the template."
    }
  },
  "obsidian_running": false
}
EOF

cat > "${EXPORT_DIR}/raw/.manifest.json" <<'EOF'
{
  "schema_version": 1,
  "updated": "",
  "sources": {}
}
EOF

cat > "${EXPORT_DIR}/raw/index.md" <<'EOF'
---
type: meta
title: Raw Intake Index
updated: ""
---

# Raw Intake Index

This file tracks what has entered the local intake queue. Keep original source bodies local.

## Queue

- `web/`: web clippings and article extracts.
- `files/`: PDFs, documents, exports, and other local files.
- `conversations/`: AI chats and meeting notes worth preserving.

## Processed

No processed materials yet.
EOF

cat > "${EXPORT_DIR}/wiki/index.md" <<'EOF'
---
type: meta
title: Wiki Index
updated: ""
---

# Wiki Index

Start here when reading the vault.

## Core

- [[overview]]
- [[hot]]
- [[log]]

## Workflow Rules

- [[meta/workflow]]
- [[meta/page-roles]]
- [[meta/privacy-and-git]]
- [[meta/lint-checklist]]
- [[meta/tooling-v2]]

## Example Knowledge

- [[sources/example-source]]
- [[concepts/example-concept]]
- [[synthesis/example-synthesis]]
EOF

cat > "${EXPORT_DIR}/wiki/overview.md" <<'EOF'
---
type: meta
title: Overview
updated: ""
---

# Overview

This template separates original materials from compiled knowledge.

- `raw/` stores local intake materials.
- `wiki/` stores durable, linked Markdown notes.
- AI agents read rules first, then maintain the wiki through small, reviewable edits.
EOF

cat > "${EXPORT_DIR}/wiki/hot.md" <<'EOF'
---
type: meta
title: Hot Cache
updated: ""
---

# Hot Cache

Use this page for recent context, active projects, and the next likely actions.

## Current Focus

- Set up the vault.
- Add the first source.
- Run `ingest_raw`.
EOF

cat > "${EXPORT_DIR}/wiki/log.md" <<'EOF'
---
type: meta
title: Wiki Log
updated: ""
---

# Wiki Log

## Entries

- Template initialized.
EOF

cat > "${EXPORT_DIR}/wiki/meta/workflow.md" <<'EOF'
---
type: meta
title: Workflow
updated: ""
---

# Workflow

## Ingest

1. Add material to the raw queue.
2. Create a source note.
3. Update related concepts, entities, questions, projects, or syntheses.
4. Update `wiki/index.md`, `wiki/log.md`, and `wiki/hot.md`.
5. Record the source in `raw/.manifest.json`.

## Query

1. Read `wiki/hot.md`.
2. Read `wiki/index.md`.
3. Open the 3 to 5 most relevant pages.
4. Answer from the wiki, citing source notes when making important claims.
EOF

cat > "${EXPORT_DIR}/wiki/meta/page-roles.md" <<'EOF'
---
type: meta
title: Page Roles
updated: ""
---

# Page Roles

- `source`: evidence summary for one material.
- `concept`: reusable idea.
- `entity`: concrete person, tool, company, product, project, book, or place.
- `synthesis`: cross-source judgment or method.
- `question`: question and durable answer.
- `project`: context and decisions for a real project.
- `meta`: rules, indexes, logs, and health checks.
EOF

cat > "${EXPORT_DIR}/wiki/meta/privacy-and-git.md" <<'EOF'
---
type: meta
title: Privacy And Git
updated: ""
---

# Privacy And Git

The reusable framework can be public. Your real working vault should usually stay in a restricted repository.

Do not publish:

- raw originals
- private conversations
- workplace documents
- secrets, tokens, passwords, or API keys
- local Obsidian plugin binaries

Before publishing, run a privacy scan and review the output manually.
EOF

cat > "${EXPORT_DIR}/wiki/meta/lint-checklist.md" <<'EOF'
---
type: meta
title: Lint Checklist
updated: ""
---

# Lint Checklist

Run:

```bash
python3 scripts/lint-wiki.py
```

Review missing frontmatter, weak source evidence, orphan pages, and stale raw paths.
EOF

cat > "${EXPORT_DIR}/wiki/meta/tooling-v2.md" <<'EOF'
---
type: meta
title: Tooling V2
updated: ""
---

# Tooling V2

This template includes command prompts, hooks, scripts, agent role files, lightweight Obsidian settings, and a local plugin manifest. Optional retrieval and terminal integrations can be added later.
EOF

cat > "${EXPORT_DIR}/wiki/sources/example-source.md" <<'EOF'
---
type: source
title: Example Source
source_kind: article
raw_note: local example source
content_hash: example
created: ""
updated: ""
---

# Example Source

This is a placeholder source note. It demonstrates how one raw material can support [[concepts/example-concept]] and [[synthesis/example-synthesis]].

## Evidence

- Replace this with a short summary of the source.
- Keep important claims close to their evidence.
EOF

cat > "${EXPORT_DIR}/wiki/concepts/example-concept.md" <<'EOF'
---
type: concept
title: Example Concept
created: ""
updated: ""
---

# Example Concept

An example concept is a reusable idea distilled from [[sources/example-source]]. It can later connect to entities, projects, questions, and syntheses.
EOF

cat > "${EXPORT_DIR}/wiki/synthesis/example-synthesis.md" <<'EOF'
---
type: synthesis
title: Example Synthesis
supports:
  - "[[sources/example-source]]"
created: ""
updated: ""
---

# Example Synthesis

This page demonstrates how a synthesis turns one or more sources into a durable conclusion. It currently depends on [[sources/example-source]] and explains [[concepts/example-concept]].
EOF

cat > "${EXPORT_DIR}/.claude-plugin/plugin.json" <<'EOF'
{
  "name": "personal-wiki-template",
  "version": "0.2.0",
  "description": "Local-first Personal LLM Wiki template plugin for Obsidian, Codex, and Claude Code workflows.",
  "author": {
    "name": "<your-name>",
    "url": "https://github.com/<your-github-user>"
  },
  "license": "MIT",
  "homepage": "https://github.com/<your-github-user>/personal-wiki-template",
  "repository": "https://github.com/<your-github-user>/personal-wiki-template",
  "keywords": [
    "obsidian",
    "llm-wiki",
    "personal-knowledge-base",
    "markdown",
    "local-first",
    "codex",
    "claude"
  ]
}
EOF

python3 - "${EXPORT_DIR}" <<'PY'
from __future__ import annotations

import sys
from pathlib import Path

root = Path(sys.argv[1])
replacements = [
    ("https://github.com/<your-github-user>/<your-private-wiki-repo>", "https://github.com/<your-github-user>/<your-private-wiki-repo>"),
    ("<your-github-user>/<your-private-wiki-repo>", "<your-github-user>/<your-private-wiki-repo>"),
    ("<your-vault-path>", "<your-vault-path>"),
    ("<your-home>", "<your-home>"),
    ("<your-github-user>", "<your-github-user>"),
    ("<your-user>", "<your-user>"),
    ("your name", "your name"),
    ("user-owned GitHub repository", "user-owned GitHub repository"),
    ("personal knowledge repository", "personal knowledge repository"),
    ("Local-first Personal LLM Wiki plugin", "Local-first Personal LLM Wiki plugin"),
    ('"license": "MIT"', '"license": "MIT"'),
]

for path in root.rglob("*"):
    if not path.is_file() or path.is_symlink():
        continue
    if path.stat().st_size > 1_000_000:
        continue
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        continue
    new_text = text
    for old, new in replacements:
        new_text = new_text.replace(old, new)
    if new_text != text:
        path.write_text(new_text, encoding="utf-8")
PY

rm -rf \
  "${EXPORT_DIR}/.git" \
  "${EXPORT_DIR}/.obsidian/plugins" \
  "${EXPORT_DIR}/.obsidian/workspace.json" \
  "${EXPORT_DIR}/.obsidian/workspace-mobile.json" \
  "${EXPORT_DIR}/.obsidian/cache"

echo "Exported template to: ${EXPORT_DIR}"
