# Personal LLM Wiki - Claude Code Rules

This vault is <your-github-user>'s private personal LLM Wiki.

Claude Code should follow the same rules as Codex in `AGENTS.md`. The short version:

1. Read `wiki/hot.md` first.
2. Read `wiki/index.md` second.
3. Read `WIKI.md` when structure or workflow is unclear.
4. Read only the specific pages needed for the task.
5. Keep raw source bodies local. Do not commit raw content.
6. Prefer local source pages over external URLs when citing evidence.

## Purpose

This is not a course wiki and not a clone of another template. It is a personal knowledge base built around Karpathy's LLM Wiki pattern:

- `raw/` stores original material.
- `wiki/` stores compiled knowledge.
- this file plus `AGENTS.md` and `WIKI.md` tell agents how to maintain it.

## Commands

Use these workflow names consistently:

- `ingest_raw`: compile new raw material into the wiki.
- `approve_ingest`: approve an ingest and move raw into local processed storage.
- `query_wiki`: answer from the compiled wiki.
- `save_conversation`: save valuable AI conversation into the wiki.
- `lint_wiki`: check wiki health.
- `update_hot`: refresh `wiki/hot.md`.

## Privacy

The GitHub remote is intended to be private: `<your-github-user>/<your-private-wiki-repo>`.

Raw source bodies under `raw/unprocessed/`, `raw/processed/`, and `raw/assets/` are ignored by Git. Do not bypass this unless the user explicitly asks.

## Required Query Behavior

When answering from this vault:

1. Use `wiki/hot.md` for recent context.
2. Use `wiki/index.md` to find relevant pages.
3. Read 3 to 5 specific pages.
4. Cite local `wiki/sources/` pages for important claims.
5. If the answer should persist, offer to file it in `wiki/questions/` or `wiki/synthesis/`.

## v2 Tooling

This vault has a private personal-wiki tool layer:

- Commands live in `commands/`.
- Hooks live in `hooks/hooks.json`.
- Local scripts live in `scripts/`.
- Sub-agent prompts live in `agents/`.
- Local plugin metadata lives in `.claude-plugin/plugin.json`.

Auto-commit is disabled by default through `.vault-meta/auto-commit.disabled`. Do not remove that file unless the user explicitly asks.

Use the current `raw/` directory. Do not copy public plugin publishing or promotional behavior into this private vault.
