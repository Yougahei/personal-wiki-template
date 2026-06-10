---
description: Ingest raw material into the Personal LLM Wiki.
---

Read the `ingest_raw` skill and run that workflow.

Rules:

1. Use `raw/unprocessed/web/`, `raw/unprocessed/files/`, or `raw/unprocessed/conversations/`.
2. List pending files recursively first:
   ```bash
   bash scripts/list-pending-raw.sh
   ```
3. Check `raw/.manifest.json` before processing.
4. Create a source page first.
5. Update index, log, hot cache, raw index, and manifest.
6. Leave raw in pending review until the user approves.

If pending files are listed, do not report that the queue is empty.
