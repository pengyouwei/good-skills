# Cross-Tool SOP Enforcement Plan

## Why the Old Full Hook Set Did Not Achieve the Goal

The previous hook set tried to enforce SOP with command hooks:

- `PreToolUse`
- `PostToolUse`
- `UserPromptSubmit`
- `Stop`
- `SubagentStart`

Those hooks depended on `.sangfor-sop/cycle-state.json`, but no supported AI tool consistently created or maintained that state as part of the normal skill flow. In practice, the gates were mostly inert unless someone manually created state. Keeping them installed increased platform adaptation risk without reliably improving SOP compliance.

The cleanup to `SessionStart` / native skills / instructions did not remove a working hard-enforcement system. It removed an incomplete one.

## Supported Tool Scope

This plan covers every currently supported AI tool:

| Tool | Current entry mechanism | Preferred enforcement surface |
|------|-------------------------|-------------------------------|
| Cursor | **User Rules** + skills symlink | Cursor todo API + `plan.md` |
| Claude | `SessionStart` + `UserPromptSubmit` hooks + skills symlink | TodoWrite + `plan.md` |
| Codex | native skills + `SessionStart` / `UserPromptSubmit` hooks | `update_plan` + `plan.md` |
| Gemini | `SessionStart` hook + skills symlink | `write_todos` + `plan.md` |
| Copilot | instructions + skills symlink | `todos` table via `sql` + `plan.md` |

The default solution should be tool-native. Do not add scripts unless they provide a materially different effect that platform-native workflows cannot provide.

## Actual Target

The target is not "restore many hooks." The target is:

1. Agents reliably enter SOP across all supported tools.
2. Agents create and maintain live platform todos during every artifact-backed SOP cycle.
3. `plan.md` remains the committed audit trail.
4. Agents do not claim completion before review, verification, memory, and artifact gates are done.
5. The workflow avoids unnecessary scripts and platform-specific brittle glue.

## Principles

1. **Platform-native first.** Use each tool's own todo/task mechanism.
2. **Plan file as archive.** Use `plan.md` for durable, reviewable state.
3. **SessionStart only for context injection.** It should remind; it should not guess task state.
4. **Instructions over scripts when effects are equivalent.** If a rule can be enforced by skill text + platform todo + plan checks, prefer that.
5. **Scripts only for hard guarantees.** Add command hooks only when they produce a capability unavailable through native tool mechanisms.

## Cross-Tool Enforcement Model

### Layer 1: Entry

Current state:

- Cursor injects `use-sangfor-sop` via **User Rules** (every message, all projects) only — no SessionStart hook.
- Claude and Codex use lightweight `SessionStart` / `UserPromptSubmit` hooks for entry and existing-session re-entry reminders (plus native skills).
- Copilot uses instructions because command `sessionStart` output is not model context.

This is the right default and should stay slim.

### Layer 2: Live Progress

Every artifact-backed SOP cycle must create platform todos immediately after `Path: locked`, using the compact or standard coordination track selected only after the engineering envelope is locked:

- Cursor: Cursor todo API
- Claude: `TodoWrite`
- Codex: `update_plan`
- Gemini: `write_todos`
- Copilot: `sql` rows in `todos`

This is the portable live rail. It is more reliable than a separate script-owned JSON file because it is visible inside the tool's own planning surface.

### Layer 3: Durable Audit

`plan.md` remains the committed archive:

- SOP lifecycle envelope
- Task 0 / Tasks 1..N / closing tasks
- Verification evidence
- Memory gate result
- Final artifact alignment

Platform todos and `plan.md` must be reconciled on every meaningful phase change.

### Layer 4: Completion Check

Completion should be checked by skill rules before final language, commit, push, PR, or branch finish:

- review done
- verification done
- memory captured or skipped
- artifacts updated
- platform todos and `plan.md` aligned

This avoids a `Stop` hook trap while still preserving the goal.

## Gaps After Hook Cleanup

The current slim setup still leaves these gaps:

1. **No machine-hard block** prevents a model from writing before todos.
2. **No machine-hard mid-session re-entry block** when the user adds new work in an existing chat.
3. **No machine-hard completion block** before final answer.

These are real gaps, but they should not be fixed with scripts unless instruction-native enforcement proves insufficient.

## Next Plan to Reach the Goal

### Phase 1: Strengthen Tool-Native SOP

Update the skills and injected reminders so every supported tool sees the same concrete sequence:

1. `Path: locked`
2. create platform todos
3. record `[sop]`
4. create/update `plan.md`
5. reconcile after interruptions
6. finish review / verify / memory / artifacts before completion

Deliverables:

- `platform-todo-sync.md` explicitly maps each supported tool.
- `sop-lifecycle-todo-gate.md` uses the same cross-tool language.
- Copilot instructions match the same flow.
- Codex docs state native skills + `update_plan` plus lightweight entry/re-entry hooks, with no runtime gate hooks.

### Phase 2: Add a Script-Free Checklist Gate

Add a lightweight checklist section to `plan.md` and skill text:

```markdown
## SOP live-state checklist

- [ ] Platform todos created
- [ ] Platform todos reconciled with plan.md
- [ ] Review gate done
- [ ] Verification gate done
- [ ] Memory gate done or skipped
- [ ] Artifact gate done
```

This gives all tools a shared state surface without extra runtime scripts.

### Phase 3: Measure Whether Scripts Are Needed

Only consider scripts if real usage shows repeated failures that skills + todos + plan checklist do not prevent.

Evidence needed before adding scripts:

- Which tool failed?
- Which phase failed?
- Was the platform todo missing?
- Was `plan.md` checklist missing or stale?
- Would a hook have prevented it without blocking valid work?

### Phase 4: Optional Strict Mode, Not Default

If scripts become justified, implement strict mode as opt-in:

- not installed by default
- per tool or per repo
- Codex command hooks stay limited to `SessionStart` + `UserPromptSubmit` unless runtime gates prove necessary
- no Copilot command hooks for context
- start with only `PreToolUse`

Do not restore `Stop` or `SubagentStart` until `PreToolUse` has proven useful.

## Recommended Immediate Work

1. Keep the slim hook install as-is.
2. Do not add new runtime scripts now.
3. Update cross-tool skill docs to make the platform-native lifecycle harder to miss. **Implemented in this iteration.**
4. Add the script-free `SOP live-state checklist` to plan authoring guidance. **Implemented in this iteration.**
5. Surface the same checklist through SessionStart / Copilot entry reminders. **Implemented in this iteration.**
6. Add an explicit existing-session re-entry rule for appended changes, so every new user message is classified before work. **Implemented in this iteration.**
7. Verify the docs mention all supported tools: Cursor, Claude, Codex, Gemini, Copilot.

This direction matches the updated goal: all supported AI tools are covered, Codex is not special-cased, and scripts are avoided unless they create a clearly different enforcement effect.
