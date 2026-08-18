#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec_skill="$repo_root/.claude/skills/sangfor-executing-plans/SKILL.md"
finish_skill="$repo_root/.claude/skills/sangfor-finishing-a-development-branch/SKILL.md"
entry_skill="$repo_root/.claude/skills/use-sangfor-sop/SKILL.md"
entry_hook="$repo_root/hooks/sangfor-sop-session-start"

assert_contains() {
  local file="$1" pattern="$2" label="$3"
  if ! rg -q --fixed-strings "$pattern" "$file"; then
    printf 'FAIL: %s\n' "$label" >&2
    exit 1
  fi
  printf 'PASS: %s\n' "$label"
}

assert_absent() {
  local file="$1" pattern="$2" label="$3"
  if rg -q --fixed-strings "$pattern" "$file"; then
    printf 'FAIL: %s\n' "$label" >&2
    exit 1
  fi
  printf 'PASS: %s\n' "$label"
}

# 1. Normal completion actively reminds in the same turn.
assert_contains "$exec_skill" 'In this same turn, enter `sangfor-finishing-a-development-branch`' 'normal completion enters finishing in same turn'
assert_contains "$finish_skill" 'present the menu in this same turn as the active next-step reminder' 'unresolved choice produces active reminder'

# 2. Reminder is not authorization to push or create a PR.
assert_contains "$finish_skill" 'It only asks the human to choose the next action; it never selects an option, authorizes push/PR' 'menu does not authorize external action'
assert_contains "$entry_skill" 'show deployment handoff (branch + services + scripts) only for closeout choice `1`' 'handoff remains choice-gated'

# 3. Structured choice still skips the repeated menu.
assert_contains "$finish_skill" 'structured closeout choice in the current cycle' 'structured choice path remains'
assert_contains "$finish_skill" 'do not present the options again; execute that authorized choice' 'structured choice skips duplicate menu'

# 4. Failed verification remains a hard stop.
assert_contains "$exec_skill" 'Verification fails repeatedly' 'verification failure remains a stop condition'
assert_contains "$exec_skill" 'Fail-closed final-response gate' 'final response cannot bypass closeout lifecycle'
assert_contains "$entry_hook" 'Completion hard gate: implementation or verification success is not a final response' 'session entry carries completion gate'
assert_contains "$entry_skill" 'indexed CodeGraph is primary' 'entry prioritizes CodeGraph for structural exploration'
assert_contains "$exec_skill" 'CodeGraph priority gate' 'plan execution preserves CodeGraph priority'
assert_contains "$entry_skill" 'Capability priority' 'entry prioritizes authoritative native tools'
assert_contains "$entry_hook" 'Capability priority' 'session entry carries capability routing'

# 5. No deferred wording may require another continue message to display the menu.
assert_absent "$exec_skill" 'wait for a later user message merely to display it' 'no deferred reminder wording'

printf 'PASS: closeout auto-reminder pressure scenarios (5/5)\n'
