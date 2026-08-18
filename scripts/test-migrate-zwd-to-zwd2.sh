#!/usr/bin/env bash
# Integration: zwd-era user install → zwd2 install/uninstall (no Python).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMPHOME="$(mktemp -d)"
export HOME="$TMPHOME"
ZWD=origin/zwd

fail() { echo "FAIL: $*" >&2; exit 1; }
ok() { echo "OK: $*"; }

require_git_ref() {
  git -C "$REPO_ROOT" rev-parse --verify "$ZWD" >/dev/null 2>&1 \
    || fail "missing git ref $ZWD (fetch origin/zwd first)"
}

seed_zwd_cursor() {
  mkdir -p "$HOME/.cursor/hooks"
  git -C "$REPO_ROOT" show "$ZWD:hooks/sangfor-run-hook.cmd" >"$HOME/.cursor/hooks/sangfor-run-hook.cmd"
  git -C "$REPO_ROOT" show "$ZWD:hooks/sangfor-session-start" >"$HOME/.cursor/hooks/sangfor-session-start"
  chmod +x "$HOME/.cursor/hooks/sangfor-session-start"
  cat >"$HOME/.cursor/hooks.json" <<'EOF'
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {"command": "./hooks/sangfor-run-hook.cmd sangfor-session-start cursor"}
    ]
  }
}
EOF
}

seed_zwd_copilot() {
  mkdir -p "$HOME/.copilot/instructions" "$HOME/.copilot/hooks"
  git -C "$REPO_ROOT" show "$ZWD:hooks/copilot-sangfor-sop-entry.instructions.md" \
    >"$HOME/.copilot/instructions/sangfor-sop-entry.instructions.md"
  cp "$HOME/.cursor/hooks/sangfor-run-hook.cmd" "$HOME/.copilot/hooks/"
  cp "$HOME/.cursor/hooks/sangfor-session-start" "$HOME/.copilot/hooks/"
}

seed_zwd_claude() {
  mkdir -p "$HOME/.claude/hooks"
  cp "$HOME/.cursor/hooks/sangfor-run-hook.cmd" "$HOME/.claude/hooks/"
  cp "$HOME/.cursor/hooks/sangfor-session-start" "$HOME/.claude/hooks/"
  cat >"$HOME/.claude/settings.json" <<'EOF'
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|resume|clear|compact",
        "hooks": [
          {
            "type": "command",
            "command": "\"$HOME/.claude/hooks/sangfor-run-hook.cmd\" sangfor-session-start claude",
            "async": false
          }
        ]
      }
    ]
  }
}
EOF
}

assert_no_file() {
  [[ ! -e "$1" ]] || fail "expected absent: $1"
}

assert_file() {
  [[ -f "$1" ]] || fail "expected file: $1"
}

assert_no_sangfor_in() {
  local f="$1"
  [[ -f "$f" ]] || return 0
  if rg -q 'sangfor-run-hook|sangfor-session-start' "$f" 2>/dev/null; then
    fail "legacy sangfor markers still in $f"
  fi
}

require_git_ref
seed_zwd_cursor
seed_zwd_copilot
seed_zwd_claude

bash "$REPO_ROOT/scripts/bash/sangfor-sop.sh" --lang en install all >/dev/null

assert_file "$HOME/.cursor/instructions/sangfor-sop-entry.user-rule.md"
assert_no_file "$HOME/.cursor/hooks/sangfor-run-hook.cmd"
assert_no_file "$HOME/.cursor/hooks/sangfor-session-start"
assert_no_sangfor_in "$HOME/.cursor/hooks.json"

assert_file "$HOME/.claude/hooks/sangfor-sop-run-hook.cmd"
assert_file "$HOME/.claude/hooks/sangfor-sop-session-start"
assert_no_file "$HOME/.claude/hooks/sangfor-run-hook.cmd"
assert_no_sangfor_in "$HOME/.claude/settings.json"
rg -q 'sangfor-sop-run-hook' "$HOME/.claude/settings.json" || fail "claude settings missing new hook"
rg -q 'UserPromptSubmit' "$HOME/.claude/settings.json" || fail "claude settings missing UserPromptSubmit"
rg -q 'SessionStart' "$HOME/.claude/settings.json" || fail "claude settings missing SessionStart"

head -1 "$HOME/.copilot/instructions/sangfor-sop-entry.instructions.md" | grep -qF '@sangfor-sop-suite' \
  || fail "copilot instructions not upgraded"
assert_no_file "$HOME/.copilot/hooks/sangfor-run-hook.cmd"

ok "install all migrates zwd → zwd2"

# zwd copilot-only uninstall
rm -rf "$HOME"
export HOME="$(mktemp -d)"
mkdir -p "$HOME/.copilot/instructions" "$HOME/.copilot/hooks"
git -C "$REPO_ROOT" show "$ZWD:hooks/copilot-sangfor-sop-entry.instructions.md" \
  >"$HOME/.copilot/instructions/sangfor-sop-entry.instructions.md"
git -C "$REPO_ROOT" show "$ZWD:hooks/sangfor-run-hook.cmd" >"$HOME/.copilot/hooks/sangfor-run-hook.cmd"

bash "$REPO_ROOT/scripts/bash/sangfor-sop.sh" --lang en uninstall copilot >/dev/null
assert_no_file "$HOME/.copilot/instructions/sangfor-sop-entry.instructions.md"
assert_no_file "$HOME/.copilot/hooks/sangfor-run-hook.cmd"
ok "uninstall copilot removes zwd-era instructions"

# full uninstall after migrate
export HOME="$TMPHOME"
bash "$REPO_ROOT/scripts/bash/sangfor-sop.sh" --lang en uninstall all >/dev/null
assert_no_file "$HOME/.cursor/skills/sangfor-sop"
assert_no_file "$HOME/.cursor/instructions/sangfor-sop-entry.user-rule.md"
assert_no_file "$HOME/.claude/hooks/sangfor-sop-run-hook.cmd"
ok "uninstall all cleans zwd2 install"

rm -rf "$TMPHOME" "$HOME"
echo "All migration checks passed."
