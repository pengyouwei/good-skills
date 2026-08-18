#!/usr/bin/env python3
"""Manage Sangfor SOP Cursor User Rule install metadata (content hash + rule id).

Cursor User Rules are applied via Cursor Settings (cursor_dialog MCP or manual).
This script records the installed content hash and rule id for uninstall/update.
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

RULE_TITLE = "Sangfor SOP (Cursor)"
MARKER = "@sangfor-sop-suite:sangfor-sop/v1"


def rule_body_from_file(path: Path) -> str:
    lines = path.read_text(encoding="utf-8").splitlines()
    if lines and lines[0].startswith("<!--") and MARKER in lines[0]:
        lines = lines[1:]
    return "\n".join(lines).strip() + "\n"


def content_hash(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def cmd_install(src: str, dst: str, meta: str) -> int:
    src_path = Path(src)
    dst_path = Path(dst)
    meta_path = Path(meta)
    body = rule_body_from_file(src_path)
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    dst_path.write_text(f"<!-- {MARKER} — managed by install cursor -->\n{body}", encoding="utf-8")
    payload = {
        "marker": MARKER,
        "title": RULE_TITLE,
        "mergeStrategy": "standalone",
        "contentSha256": content_hash(body),
        "sourcePath": str(dst_path),
        "ruleId": None,
    }
    if meta_path.is_file():
        try:
            existing = json.loads(meta_path.read_text(encoding="utf-8"))
            if isinstance(existing, dict) and existing.get("ruleId"):
                payload["ruleId"] = existing["ruleId"]
        except json.JSONDecodeError:
            pass
    meta_path.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"[cursor] user rule file: {dst_path}")
    if payload.get("ruleId"):
        print(f"[cursor] user rule id (for uninstall): {payload['ruleId']}")
    else:
        print("[cursor] next: 在 Cursor Agent 中说「同步 sangfor cursor user rule」")
        print("[cursor]       (bash 只能写 instructions 文件；Settings 内 User Rules 需 Agent 用 cursor_dialog 合并)")
    return 0


def cmd_uninstall(meta: str) -> int:
    meta_path = Path(meta)
    if not meta_path.is_file():
        return 0
    try:
        data = json.loads(meta_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError:
        return 0
    rule_id = data.get("ruleId")
    if rule_id:
        print(f"[cursor] 从 User Rules 中移除 id={rule_id} 里 <!-- {MARKER} --> 段落（或整条规则若仅此内容）")
    return 0


def cmd_record_id(meta: str, rule_id: str) -> int:
    meta_path = Path(meta)
    if not meta_path.is_file():
        print("sync-cursor-user-rule: meta file missing; run install cursor first", file=sys.stderr)
        return 1
    data = json.loads(meta_path.read_text(encoding="utf-8"))
    data["ruleId"] = rule_id
    meta_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print(f"[cursor] recorded user rule id: {rule_id}")
    return 0


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__, file=sys.stderr)
        return 2
    action = sys.argv[1]
    if action == "install" and len(sys.argv) == 5:
        return cmd_install(sys.argv[2], sys.argv[3], sys.argv[4])
    if action == "uninstall" and len(sys.argv) == 3:
        return cmd_uninstall(sys.argv[2])
    if action == "record-id" and len(sys.argv) == 4:
        return cmd_record_id(sys.argv[2], sys.argv[3])
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
