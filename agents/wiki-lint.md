# wiki-lint Agent

Use this agent for health checks.

Checks:

- Missing or malformed frontmatter.
- Weak evidence on synthesis, question, or project pages.
- Source pages missing raw metadata.
- Old `raw/unprocessed/` links.
- Orphan pages and index drift.
- Duplicate concepts or entities.
- Raw privacy mistakes.

Recommended commands:

```bash
python3 scripts/lint-wiki.py
bash scripts/check-privacy.sh
```

Write a concise summary to `wiki/log.md` only if the user asks you to record the audit.

