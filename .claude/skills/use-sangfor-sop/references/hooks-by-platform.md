# Hooks by platform (Sangfor SOP)

**Reinstall:** `bash scripts/bash/sangfor-sop.sh install <tool|all>` (or Windows `.cmd`).

**No Python.** Bash + PowerShell only. Default event set is intentionally slim — see `hooks/README.md`.

## Installed events

| Event | Cursor | Claude | Codex | Gemini | Copilot |
|-------|--------|--------|-------|--------|---------|
| SessionStart | no | yes | yes | yes | instructions* |
| PreToolUse | no | no | no | no | — |
| PostToolUse | no | no | no | no | — |
| UserPromptSubmit / beforeSubmitPrompt | no† | yes | yes | no | instructions* |
| Stop | no | no | no | no | instructions* |
| SubagentStart | no | no | no | no | instructions* |
| User Rules (global, every message) | yes‡ | no | no | no | — |

\* `~/.copilot/instructions/sangfor-sop-entry.instructions.md`

‡ `install cursor` → `~/.cursor/instructions/sangfor-sop-entry.user-rule.md` synced to **Settings → Rules** (**Sangfor SOP (Cursor)**)

## cycle-state.json (optional)

Legacy gate hooks used this optional scratch file. It is not bootstrapped by default; skills + platform todos are the active enforcement path.

See `platform-todo-sync.md`, `hooks-multi-platform.md`.

† **Cursor:** `beforeSubmitPrompt` cannot inject `additional_context`; its User Rule performs clear-message classification inline. `mid-session-addition-gates.md` loads only for ambiguity, correction/new-fact invalidation, or lifecycle recovery.

**Claude / Codex:** `UserPromptSubmit` injects the bounded classifier, not the full reference. Clear classifications do not load `mid-session-addition-gates.md`; the same ambiguity/invalidation/recovery triggers apply.
