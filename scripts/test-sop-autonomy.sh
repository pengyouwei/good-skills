#!/usr/bin/env bash
set -euo pipefail
root=$(git rev-parse --show-toplevel)
need() { rg -q --fixed-strings "$1" "$2" || { echo "FAIL: $1" >&2; exit 1; }; }
need 'Default terminal state is **push-ready**' "$root/.claude/skills/sangfor-executing-plans/SKILL.md"
need 'outcome-changing decision' "$root/.claude/skills/sangfor-executing-plans/SKILL.md"
need 'create a unique `dev_`-prefixed branch' "$root/.claude/skills/sangfor-executing-plans/SKILL.md"
need 'explicitly requests visual output' "$root/.claude/skills/sangfor-brainstorming/SKILL.md"
need 'entry-revision: 2026-07-28.2' "$root/hooks/sangfor-sop-session-start"
need 'N+1 review, N+2 full-verify receipt, N+3 finishing' "$root/hooks/sangfor-sop-session-start"
"$root/tools/render-sop-hooks.sh"
reentry=$(bash "$root/hooks/sangfor-sop-session-start" codex UserPromptSubmit)
printf %s "$reentry" | rg -q 'entry-revision: 2026-07-28.2'
printf %s "$reentry" | rg -q 'exact three-option menu'
(( $(printf %s "$reentry" | wc -c | tr -d ' ') <= 1600 )) || { echo 'FAIL: re-entry too large' >&2; exit 1; }
echo 'PASS: autonomy policy and re-entry contract'
