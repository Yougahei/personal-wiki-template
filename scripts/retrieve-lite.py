#!/usr/bin/env python3
"""Local-only lightweight retrieval over wiki markdown files."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

VAULT_ROOT = Path(__file__).resolve().parent.parent
WIKI_ROOT = VAULT_ROOT / "wiki"


def tokenize(text: str) -> list[str]:
    return [t.lower() for t in re.findall(r"\w+", text, flags=re.UNICODE) if len(t) > 1]


def snippet(text: str, terms: list[str], size: int = 180) -> str:
    lower = text.lower()
    positions = [lower.find(t) for t in terms if lower.find(t) >= 0]
    start = max(min(positions) - 60, 0) if positions else 0
    raw = text[start:start + size].replace("\n", " ").strip()
    return raw + ("..." if start + size < len(text) else "")


def score(text: str, terms: list[str]) -> float:
    lower = text.lower()
    title_weight = 2.0
    total = 0.0
    first_line = lower.splitlines()[0] if lower.splitlines() else ""
    for term in terms:
        total += lower.count(term)
        if term in first_line:
            total += title_weight
    return total


def main() -> int:
    parser = argparse.ArgumentParser(description="Local-only wiki retrieval.")
    parser.add_argument("query")
    parser.add_argument("--top", type=int, default=5)
    parser.add_argument("--json", action="store_true", dest="as_json")
    args = parser.parse_args()

    terms = tokenize(args.query)
    hits = []
    for path in sorted(WIKI_ROOT.rglob("*.md")):
        if path.name.startswith("."):
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        s = score(text, terms)
        if s <= 0:
            continue
        rel = path.relative_to(VAULT_ROOT).as_posix()
        hits.append({
            "path": rel,
            "score": s,
            "snippet": snippet(text, terms),
        })

    hits.sort(key=lambda h: (-h["score"], h["path"]))
    hits = hits[:args.top]

    if args.as_json:
      print(json.dumps({"query": args.query, "hits": hits}, ensure_ascii=False, indent=2))
    else:
        for h in hits:
            print(f'{h["score"]:>5.1f} {h["path"]} - {h["snippet"]}')
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

