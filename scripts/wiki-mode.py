#!/usr/bin/env python3
"""Simple route helper for the personal LLM Wiki."""

from __future__ import annotations

import argparse
import json
import re
from datetime import datetime, timezone
from pathlib import Path

VAULT_ROOT = Path(__file__).resolve().parent.parent
MODE_PATH = VAULT_ROOT / ".vault-meta" / "mode.json"
VALID_TYPES = {
    "source": "wiki/sources",
    "concept": "wiki/concepts",
    "entity": "wiki/entities",
    "synthesis": "wiki/synthesis",
    "question": "wiki/questions",
    "project": "wiki/projects",
    "meta": "wiki/meta",
}


def slugify(name: str) -> str:
    s = re.sub(r"[^\w\-]+", "-", name, flags=re.UNICODE)
    s = re.sub(r"-+", "-", s).strip("-")
    return s or "untitled"


def load_mode() -> dict:
    if MODE_PATH.exists():
        try:
            return json.loads(MODE_PATH.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            pass
    return {"schema_version": 1, "mode": "personal-llm-wiki"}


def save_mode(mode: str) -> None:
    MODE_PATH.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "schema_version": 1,
        "mode": mode,
        "configured_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    MODE_PATH.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def route(role: str, name: str) -> str:
    folder = VALID_TYPES.get(role)
    if folder is None:
        raise SystemExit(f"invalid role: {role}")
    return f"{folder}/{slugify(name)}.md"


def main() -> int:
    parser = argparse.ArgumentParser(description="Personal wiki mode helper.")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("get")
    sub.add_parser("config")
    set_p = sub.add_parser("set")
    set_p.add_argument("mode")
    route_p = sub.add_parser("route")
    route_p.add_argument("role")
    route_p.add_argument("name")
    args = parser.parse_args()

    if args.cmd == "get":
        print(load_mode().get("mode", "personal-llm-wiki"))
    elif args.cmd == "config":
        print(json.dumps(load_mode(), ensure_ascii=False, indent=2))
    elif args.cmd == "set":
        save_mode(args.mode)
        print(args.mode)
    elif args.cmd == "route":
        print(route(args.role, args.name))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

