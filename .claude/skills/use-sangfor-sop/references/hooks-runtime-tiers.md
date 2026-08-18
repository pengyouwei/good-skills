# Hooks — cross-platform (no Python)

**SOP compliance** = skills + platform Todo API (always). **Hooks** = bash (Unix) + PowerShell (Windows) accelerators. The default installed hook set is intentionally slim: `SessionStart` where command hook output is useful, plus Claude/Codex `UserPromptSubmit` re-entry reminders for existing-session additions. **Cursor** uses User Rules instead of hooks.

See **`hooks-multi-platform.md`**.

## What installs

| Layer | Runtime | Events |
|-------|---------|--------|
| Skills | none | SOP logic (mandatory) |
| Hook scripts | bash / PowerShell | SessionStart for Claude / Codex / Gemini; UserPromptSubmit for Claude / Codex; Cursor uses User Rules |
| Config merge | Unix: bash + awk; Windows: PowerShell | `dist/events` + `lib/merge-one.awk` |

**Install:** `bash scripts/bash/sangfor-sop.sh install <tool>` (mac/Linux) or `scripts\cmd\sangfor-sop.cmd install <tool>` (Windows). **Auto-selects** platform scripts — see `hooks-multi-platform.md`.

## Legacy cycle-state.json

Older gate hooks used optional scratch state after Path lock for artifact-backed SOP cycles. Those gates are not installed by default because this skill tree does not bootstrap the state file. Skills + todos remain source of truth.

## Script policy

Avoid new runtime scripts when the effect is equivalent to skills + platform todos + `plan.md`. Strict command hooks should be opt-in only after observed failures show that platform-native enforcement is insufficient.

## Copilot

No command hooks — `~/.copilot/instructions/sangfor-sop-entry.instructions.md`.
