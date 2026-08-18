# Sangfor SOP hooks (bash + PowerShell — no Python)

Install: `bash scripts/bash/sangfor-sop.sh install <cursor|claude|codex|gemini|copilot|all>`
Windows: `scripts\cmd\sangfor-sop.cmd install <tool>`

The default set is bounded: Claude/Codex use `SessionStart` + `UserPromptSubmit`; Gemini uses `SessionStart`; Cursor uses a User Rule; Copilot uses an instructions file because its `sessionStart` stdout is not model context. Manifest and merge ownership remain in `manifest.json` and `merge-sangfor-hooks.{sh,ps1}`.

## Context contract

| Event | Purpose | Budget |
|---|---|---:|
| `SessionStart` | Point to native `use-sangfor-sop` loading, engineering envelope, coordination profile, and safety gates | ≤ 4,000 UTF-8 bytes |
| `UserPromptSubmit` | Point to five-way re-entry classification, artifact/Todo ordering, and pre-push handoff | ≤ 2,000 UTF-8 bytes |

Hooks do not embed Skill/reference bodies and do not read or inject Memory Palace map/index data. Agents load skills and Memory L0/L1/L2 on demand. Missing skill installation fails open with a short actionable hint.

The JSON shape remains platform-compatible: Claude/Codex use `hookSpecificOutput.additionalContext`, Gemini fixes the event name to `SessionStart`, and the fallback/Cursor form uses `additional_context`.

## Runtimes and files

| File | Role |
|---|---|
| `sangfor-sop-session-start` | Unix bounded context generator |
| `sangfor-sop-session-start.ps1` | Windows bounded context generator |
| `sangfor-sop-run-hook.cmd` | Runtime router |
| `manifest.json` | Hook definitions SSOT |
| `merge-sangfor-hooks.ps1` / `.sh` | User configuration merge |

Codex: after `install codex`, restart/open Codex and run `/hooks` to review and trust managed hooks.
