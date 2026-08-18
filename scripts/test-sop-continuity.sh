#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
hook="$repo_root/hooks/sangfor-sop-session-start"
hook_ps="$repo_root/hooks/sangfor-sop-session-start.ps1"
cursor_rule="$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
copilot_rule="$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"
executor="$repo_root/.claude/skills/sangfor-executing-plans/SKILL.md"
verifier="$repo_root/.claude/skills/sangfor-verification-before-completion/SKILL.md"

require() {
  local file="$1" token="$2" label="$3"
  rg -q --fixed-strings "$token" "$file" || { printf 'FAIL: %s\n' "$label" >&2; exit 1; }
  printf 'PASS: %s\n' "$label"
}

require "$hook" 'After compaction/resume/side chat' 'hook treats compression as non-terminal'
require "$hook" 'active goal when present plus live Todo/`plan.md`' 'hook restores durable state first'
require "$hook" 'Pause only for checkpoint/cancel' 'hook has explicit stop boundary'
require "$hook" 'active platform goal is the primary continuation lease' 'hook prioritizes active goal continuation'
require "$hook" 'No goal permits stopping' 'hook rejects absent-goal termination'
require "$hook" 'only when current system/user authority permits that API' 'hook preserves goal API authority boundary'
require "$executor" 'After **compaction or session resume** with an active lifecycle Todo' 'executor handles compaction recovery'
require "$executor" 'resume the first unchecked task automatically' 'executor auto-resumes task chain'
require "$executor" 'An active platform goal is the primary continuation lease' 'executor prioritizes active goal continuation'
require "$executor" 'Its absence never authorizes a pause, final response, or skipped phase' 'executor rejects absent-goal termination'
require "$executor" '“Instruction unclear” is a stop condition only when' 'executor narrows unclear-instruction stop boundary'
if rg -q --fixed-strings 'You don'\''t understand an instruction' "$executor"; then
  printf 'FAIL: executor retains broad understanding stop condition\n' >&2
  exit 1
fi
printf 'PASS: executor removes broad understanding stop condition\n'
require "$hook_ps" 'After compaction/resume/side chat' 'PowerShell hook restores after compaction'
require "$hook_ps" 'active platform goal is the primary continuation lease' 'PowerShell hook prioritizes active goal continuation'
require "$hook_ps" 'No goal permits stopping' 'PowerShell hook rejects absent-goal termination'
require "$hook_ps" 'only when current system/user authority permits that API' 'PowerShell hook preserves goal API authority boundary'
require "$cursor_rule" 'restore Todo/`plan.md`, re-anchor' 'Cursor rule restores durable state'
require "$cursor_rule" 'active platform goal is the primary continuation lease' 'Cursor rule prioritizes active goal continuation'
require "$cursor_rule" 'no goal never permits stopping' 'Cursor rule rejects absent-goal termination'
require "$cursor_rule" 'only when current system/user authority permits the API' 'Cursor rule preserves goal API authority boundary'
require "$copilot_rule" 'restore Todo/`plan.md`, re-anchor' 'Copilot rule restores durable state'
require "$copilot_rule" 'no absent platform goal permits stopping' 'Copilot rule rejects absent-goal termination'
require "$verifier" '**Change-to-evidence mapping:**' 'verification defines evidence mapping'
require "$verifier" 'map every changed REQ/AC to named evidence' 'verification maps all requirements'
require "$verifier" 'MUST map to an E2E or integration scenario' 'boundary changes require E2E or integration'
require "$hook" 'final delivery MUST repeat visible `部署清单`' 'hook requires final visible deployment inventory'
require "$executor" 'Visible deployment receipt:' 'executor requires delivery receipt'
require "$verifier" 'under a visible `部署清单` heading in the final delivery response' 'verification preserves final deployment visibility'
require "$hook_ps" 'final delivery MUST repeat visible `部署清单`' 'PowerShell hook requires final inventory'
require "$cursor_rule" 'Final delivery MUST repeat a visible `部署清单`' 'Cursor rule requires final inventory'
require "$copilot_rule" 'Final delivery MUST repeat a visible `部署清单`' 'Copilot rule requires final inventory'

printf 'PASS: SOP continuity pressure scenarios (3 domains)\n'
