# Platform Todo gate (SessionStart / Copilot instructions)

**Injected at session start** — compact reminder; full rules: **`platform-todo-sync.md`**.

---

## Mandatory on standard coordination work

When **Path: locked** (or you are about to lock path) and the thread is **not** pure Q&A, lock the engineering envelope in this order: requested outcome; sibling surfaces; source-of-truth contracts; technical surfaces; `impact-scope` from authoritative diff/dependency evidence; full ship/pre-merge command set. Then assess the coordination profile per `sangfor-writing-plans/references/compact-coordination-profile.md`:

- Engineering-envelope-first assessment finds no concrete escalation trigger → create `Assess`, `Change`, `Verify` only.
- Concrete escalation trigger or a specific material risk remains unresolved after a bounded assessment → follow the nine-item lifecycle below.

The numbered lifecycle rules below apply to the standard coordination plan only; do not create both tracks for an eligible compact coordination plan.

1. **Call your platform todo API immediately** (do not wait for `plan.md`):
   - Cursor → **TodoWrite** (`cursor-tools.md` § TodoWrite; User Rule **Sangfor SOP (Cursor)**)
   - Claude → **TodoWrite**
   - Codex → **update_plan**
   - Gemini → **write_todos**
   - Copilot → **sql** on **`todos`**
2. Create **9 lifecycle items**: `L-Entry`, `L-Design`, `L-Plan`, `L-Implement`, `L-Review`, `L-Verify`, `L-Close`, `L-Memory`, `L-Artifacts`.
3. Mark **`L-Entry`** `in_progress` until CodeGraph gate (`configured-indexed`, `codegraph-skip:`, or `codegraph-fallback:`) + path locked; then complete it.
4. Update platform Todo at a **phase transition, scope change, active-task change, or final reconcile**. Detailed plan-step checkboxes live only in `plan.md`.
5. At **Task 0**: add inner todos (Task 0 … N+3) per committed `plan.md`; keep lifecycle todos visible until **L-Artifacts**.
6. After side chat, do nothing until execution resumes. On resume, re-read `plan.md`, reconcile the active lifecycle/task Todo, emit one re-entry marker, and continue the first open item.
7. Before any final “done/fixed/complete/verified” wording: re-read `plan.md` and call the platform todo API one final time so Track A matches Track B, including `L-Artifacts` and N+2/N+3.

## Existing-session additions

`SessionStart` is only the first reminder. On **every user message** after that, classify the request before any Write/Bash/Edit/subagent work:

- **Same locked path, additional change:** re-read `plan.md`, extend/update tasks if needed, merge new platform todos, and emit `[sop↻]` / `[plan↻]`.
- **New scope/path:** re-lock Path and recreate lifecycle todos for the new cycle before substantive work.
- **Pure Q&A/read-only: no Status, no plan read, no Todo call.** Preserve open lifecycle items unchanged; re-anchor only when execution resumes.

Do not treat a mid-session "also add/change/fix" request as exempt just because `SessionStart` already ran.

**Binding detail:** clear classifications do not load `references/mid-session-addition-gates.md`; the short pointer carries normal actions. Load the full detail only for ambiguity, correction-driven envelope/receipt invalidation, or missing/conflicting lifecycle recovery (including 0-TodoWrite drift).

## Script-free live-state checklist

For a standard-profile `plan.md`, keep this section in it and update it with the platform todos. Compact coordination plans use the three-section template and `Assess / Change / Verify` items instead:

```markdown
## SOP live-state checklist

- [ ] Platform todos created
- [ ] Platform todos reconciled with `plan.md`
- [ ] Review gate done
- [ ] Verification gate done
- [ ] Memory gate done or skipped
- [ ] Artifact gate done
```

Before `plan.md` exists, represent the same rows in the platform todo API.

**Anti-pattern:** Checkbox-only in markdown, chat-only “I’ll do review later”, or skipping TodoWrite because “the skill file is enough”.

**Archive:** `plan.md` remains committed 沉淀; platform todos are **not** a substitute for the file — they are the **session execution rail**.
