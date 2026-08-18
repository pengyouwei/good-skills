#Requires -Version 5.1
# @sangfor-sop-suite:sangfor-sop/v1
# Bounded SessionStart/UserPromptSubmit context for Claude/Codex/Gemini.
param(
  [Parameter(Position = 0)]
  [string]$Platform = 'auto',
  [Parameter(Position = 1)]
  [string]$HookEvent = 'SessionStart'
)

$ErrorActionPreference = 'Stop'

if ($Platform -eq 'copilot') {
  Write-Output '{}'
  exit 0
}

$skillPaths = @{
  cursor  = Join-Path $HOME '.cursor\skills\sangfor-sop\use-sangfor-sop\SKILL.md'
  claude  = Join-Path $HOME '.claude\skills\sangfor-sop\use-sangfor-sop\SKILL.md'
  codex   = Join-Path $HOME '.codex\skills\sangfor-sop\use-sangfor-sop\SKILL.md'
  gemini  = Join-Path $HOME '.gemini\skills\sangfor-sop\use-sangfor-sop\SKILL.md'
  copilot = Join-Path $HOME '.copilot\skills\sangfor-sop\use-sangfor-sop\SKILL.md'
}

$skillFile = $skillPaths['cursor']
if ($skillPaths.ContainsKey($Platform)) {
  $skillFile = $skillPaths[$Platform]
}

$skillHint = ''
if (-not (Test-Path -LiteralPath $skillFile)) {
  $skillHint = " Skill file is not readable at $skillFile; install sangfor-sop. Only pure Q&A/read-only may continue; stop before engineering edits."
}

$sessionContext = @'
## Sangfor SOP entry (bounded)

entry-revision: 2026-07-28.2 — if this differs from the last revision observed in the active cycle, reload `use-sangfor-sop` once; otherwise do not reload it.

MANDATORY ENTRY GATE: Before any repository/runtime/contract/test/build/delivery action, load `use-sangfor-sop` through the platform-native skill mechanism. If intent is ambiguous but could lead to engineering work, classify it as engineering and load first. Only explicitly pure Q&A/read-only work may bypass. If the Skill is unavailable, stop before edits and report the installation issue. This hook is a pointer, not the Skill body. Read references only when the active phase needs them.

For modifying work, lock the engineering envelope in this order: requested outcome; sibling surfaces; source-of-truth contracts; technical surfaces; impact-scope from the authoritative diff and dependency graph; full ship/pre-merge command set. Then choose `SOP coordination profile: compact | standard`: compact uses Assess/Change/Verify; standard uses L-Entry…L-Artifacts. Use the platform Todo rail for live phases and `plan.md` for detailed tasks/evidence.

Codex: an active platform goal is the primary continuation lease—resume/update it through closeout. No goal never permits pausing, finalizing, or skipping a phase; continue from Todo/`plan.md`. Create/update a goal only when current system/user authority permits that API.

Do not preload Memory Palace data. Invoke `sangfor-memory` only when prior preferences/fixes may affect the task or at a required cycle close. Preserve per-slice test strategy, full verification, destructive-action safety, and deployment handoff before push.

Completion hard gate: implementation or verification success is not a final response. Before completion, the agent MUST execute N+1 review decision, N+2 full-verify receipt validation, N+3 finishing, the exact three-option closeout menu (or record a structured current-cycle choice), memory gate, and final plan/Todo reconciliation. If any gate is missing, continue or report the blocking gate; do not stop after “implemented” or “verified”.

Capability priority: before lookup/exploration, identify and use the authoritative/native tool first; generic shell/file scanning is for confirmation or explicit fallback. For structural code work, run the CodeGraph gate first. Repair/retry native-tool failures or record the specific fallback/skip reason.
'@

if ($HookEvent -eq 'UserPromptSubmit') {
  $sessionContext = @'
## Sangfor SOP re-entry (bounded)

entry-revision: 2026-07-28.2 — reload `use-sangfor-sop` once only when this revision changed.

MANDATORY RE-ENTRY GATE: Load/resume `use-sangfor-sop`; ambiguous=engineering. Only explicitly pure Q&A/read-only work may bypass. Clear classifications do not load; load only for ambiguity, invalidation, or recovery.

Additions update design/plan + todos; new scope re-locks Path: requested outcome; sibling surfaces; source-of-truth contracts; technical surfaces; impact-scope; full ship/pre-merge; choose `compact | standard`, then create only that profile's todos.

After compaction/resume/side chat, restore active goal when present plus live Todo/`plan.md`; re-anchor and continue to push-ready. No goal permits stopping. Pause only for checkpoint/cancel, outcome decision, authority/credential, blocker, or push choice; unclear instructions block only when unresolved evidence changes the outcome.

Before closeout: N+1 review, N+2 full-verify receipt, N+3 finishing, memory/Todo reconcile; exact three-option menu if unresolved. Before push/PR output branch + services + scripts; final delivery MUST repeat visible `部署清单` (or `无需部署变更`). Unchanged authorized push retry validates branch/tree/target/receipt; do not reload phase skills or Memory.
'@
}

$sessionContext += $skillHint
$escaped = $sessionContext.Replace('\', '\\').Replace('"', '\"').Replace("`r", '\r').Replace("`n", '\n').Replace("`t", '\t')

if ($Platform -eq 'claude' -or $Platform -eq 'codex') {
  $result = @"
{
  "hookSpecificOutput": {
    "hookEventName": "$HookEvent",
    "additionalContext": "$escaped"
  }
}
"@
} elseif ($Platform -eq 'gemini') {
  $result = @"
{
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": "$escaped"
  }
}
"@
} else {
  $result = @"
{
  "additional_context": "$escaped"
}
"@
}

Write-Output $result
