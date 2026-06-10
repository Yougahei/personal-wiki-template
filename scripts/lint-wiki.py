#!/usr/bin/env python3
"""Health checks for the personal LLM Wiki."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

VAULT_ROOT = Path(__file__).resolve().parent.parent
WIKI_ROOT = VAULT_ROOT / "wiki"


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace")


def frontmatter(text: str) -> dict[str, str] | None:
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end < 0:
        return None
    raw = text[4:end].strip()
    data: dict[str, str] = {}
    current_key = ""
    for line in raw.splitlines():
        stripped = line.strip()
        if current_key and line[:1].isspace() and stripped.startswith("- "):
            existing = data.get(current_key, "")
            data[current_key] = f"{existing}\n{stripped}".strip()
            continue
        if ":" not in line or line.lstrip().startswith("#"):
            continue
        key, value = line.split(":", 1)
        current_key = key.strip()
        data[current_key] = value.strip().strip('"').strip("'")
    return data


def empty_field(value: str | None) -> bool:
    return value is None or value == "" or value == "[]" or value.lower() == "null"


def wikilink_count(text: str) -> int:
    return len(re.findall(r"\[\[[^\]]+\]\]", text))


def main() -> int:
    parser = argparse.ArgumentParser(description="Lint the personal wiki.")
    parser.add_argument("--json", action="store_true", dest="as_json")
    parser.add_argument("--strict", action="store_true")
    args = parser.parse_args()

    findings: list[dict[str, str]] = []
    index_text = read_text(WIKI_ROOT / "index.md") if (WIKI_ROOT / "index.md").exists() else ""

    for path in sorted(WIKI_ROOT.rglob("*.md")):
        if path.name.startswith("."):
            continue
        rel = path.relative_to(VAULT_ROOT).as_posix()
        text = read_text(path)
        fm = frontmatter(text)
        if fm is None:
            findings.append({"level": "error", "path": rel, "message": "missing frontmatter"})
            continue

        role = fm.get("type", "")
        if empty_field(fm.get("title")):
            findings.append({"level": "warning", "path": rel, "message": "missing title"})

        if role == "source":
            for key in ("raw_note", "source_kind", "content_hash"):
                if empty_field(fm.get(key)):
                    findings.append({"level": "warning", "path": rel, "message": f"source missing {key}"})

        if role in {"synthesis", "question", "project"} and empty_field(fm.get("supports")):
            findings.append({"level": "warning", "path": rel, "message": f"{role} has no supports evidence"})

        if role != "meta" and "raw/unprocessed/" in text:
            findings.append({"level": "warning", "path": rel, "message": "contains raw/unprocessed path"})

        if role != "meta" and wikilink_count(text) == 0:
            findings.append({"level": "info", "path": rel, "message": "no wikilinks in body"})

        if path.name not in {"index.md", "hot.md", "log.md"}:
            stem = path.stem
            link_path = rel[:-3]
            wiki_link_path = path.relative_to(WIKI_ROOT).with_suffix("").as_posix()
            if (
                f"[[{stem}]]" not in index_text
                and f"[[{link_path}]]" not in index_text
                and f"[[{wiki_link_path}]]" not in index_text
                and rel not in index_text
            ):
                findings.append({"level": "info", "path": rel, "message": "not referenced from wiki/index.md"})

    result = {
        "checked_root": str(WIKI_ROOT),
        "finding_count": len(findings),
        "findings": findings,
    }

    if args.as_json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        print(f"Checked {WIKI_ROOT}")
        print(f"Findings: {len(findings)}")
        for item in findings:
            print(f'[{item["level"]}] {item["path"]}: {item["message"]}')

    if args.strict and any(f["level"] == "error" for f in findings):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
