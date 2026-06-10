# wiki-ingest Agent

Use this agent for batch or careful ingest work.

Rules:

- Read `AGENTS.md`, `WIKI.md`, `wiki/hot.md`, and `wiki/index.md` first.
- Treat `raw/` as local private source storage.
- Create or update source pages before synthesis pages.
- Use `scripts/wiki-lock.sh acquire <path>` before writing shared wiki pages when parallel work is possible.
- Update `wiki/index.md`, `wiki/log.md`, `wiki/hot.md`, `raw/index.md`, and `raw/.manifest.json`.
- Leave raw in `pending_review` until the user approves.

