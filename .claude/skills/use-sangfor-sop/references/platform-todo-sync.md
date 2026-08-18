# Platform Todo sync (mandatory — all supported tools)

**User expectation:** Use each platform’s native task/todo API as the live **phase** tracker. `plan.md` is the detailed task/evidence archive. Keep them aligned at **phase transition, scope change, and final reconcile** instead of duplicating every tool action.

**Forbidden:** Progress only in chat, only in `plan.md` without touching platform todos, or only in IDE Plan mode UI without todos.

**Q&A/read-only: no Status, no plan read, no Todo call.** This exception applies only while the message does not resume execution, change scope/state, or request commit/push/closeout.

---

## Enforcement (all platforms — mandatory)

**Model + this doc + platform Todo API** is the portable path. Do not wait for hooks.

**On Path locked:** first lock, in order, the requested outcome; sibling surfaces; source-of-truth contracts; technical surfaces; `impact-scope` from authoritative diff/dependency evidence; and full ship/pre-merge command set. Only then classify the coordination profile per `sangfor-writing-plans/references/compact-coordination-profile.md` and call the **platform Todo API in the same turn**. Use Wave 1 lifecycle items for a standard coordination plan or the three compact-coordination items for a plan eligible for compact coordination. Sync `plan.md` when it exists.

## Command hooks (when installed — bash/PS, no Python)

Default hooks inject `SessionStart` context for Claude / Codex / Gemini. Claude and Codex also install a lightweight `UserPromptSubmit` re-entry reminder for existing-session additions. **Cursor** uses **User Rules** only (`install cursor` → `~/.cursor/instructions/sangfor-sop-entry.user-rule.md`) + **`cursor-tools.md`** § TodoWrite for per-message re-anchor — no SessionStart hook. Copilot uses instructions. Older gate hooks are not installed because `.sangfor-sop/cycle-state.json` is not bootstrapped by default. See `hooks-multi-platform.md`, `hooks-by-platform.md`.

---

## Dual track (same truth, two surfaces)

| Track | Surface | When | Purpose |
|-------|---------|------|---------|
| **A — Platform Todo** | Tool API (below) | On Path lock and lifecycle changes | Live phase / active-task rail |
| **B — Archive** | `plan.md` `- [ ]` / `- [x]` | Detailed task steps and evidence | 沉淀、审计、跨会话恢复 |

**Sync rule:** synchronize both tracks at a **phase transition, scope change, or final reconcile**. Within a phase, update detailed step checkboxes only in `plan.md`; update Track A when the active task or lifecycle state changes. Do not mirror read/tool micro-steps into both surfaces.

**Mid-session additions:** When the user adds scope on a locked path, **Track A + B update before production code**. Classify from the short pointer; clear classifications do not load `mid-session-addition-gates.md`. Load it only for ambiguity, correction-driven envelope/receipt invalidation, or missing/conflicting lifecycle recovery. Checking `Artifact gate done` while `Platform todos created` is still open is a **hard violation**.

**Incident anti-patterns (forbidden):**

| Pattern | Fix |
|---------|-----|
| Session with **0 TodoWrite** then many `app/**` edits | Stop; Wave 1 or `merge: true` reconcile **before** next code |
| Code merged; docs “回补” in a later turn only | Invalid for that slice — gate is **per user message** |
| User “提交” → immediate `git commit` | L-Verify + todo reconcile + deployment handoff first |

## Script-free live-state checklist

When `plan.md` exists, keep this checklist in the plan and update it with the platform todos. It is the shared state surface across Cursor, Claude, Codex, Gemini, and Copilot; do not create a separate script-owned state file unless strict hooks are explicitly being designed.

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

---

## Platform API (use the real tool — not “mental checklist”)

| Platform | Skill says `TodoWrite` | **You MUST call** |
|----------|------------------------|-------------------|
| **Cursor** | TodoWrite | **`TodoWrite`** — `merge: true` for updates; stable ids `L-*` / `task-*`; **full API + examples:** `cursor-tools.md` § TodoWrite; **User Rule:** `Sangfor SOP (Cursor)` via `install cursor` |
| **Claude Code** | TodoWrite | **`TodoWrite`** |
| **Codex** | TodoWrite | **`update_plan`** — plan steps = todos |
| **Gemini CLI** | TodoWrite | **`write_todos`** |
| **Copilot CLI** | TodoWrite | **`sql`** on session **`todos`** table (insert/update rows) |

Mapping detail: `copilot-tools.md`, `codex-tools.md`, `gemini-tools.md`, `cursor-tools.md`.

**Codex goal boundary:** When the platform exposes an active goal, treat it as the primary continuation state and keep it open through closeout; `update_plan` plus `plan.md` remain the mandatory cross-platform phase record. The absence of a goal never permits a pause or completion. Call goal-creation/update APIs only when current system/user authority explicitly allows them; SOP text does not create that authority.

**Plan mode** (Cursor / Claude EnterPlanMode / Gemini `enter_plan_mode`) does **not** replace Track A. Optional for read-only design research only.

---

## Compact track and standard-profile waves

### Compact coordination — bounded low-risk work

Start with the engineering-envelope-first assessment in `sangfor-writing-plans/references/compact-coordination-profile.md`. When its bounded check finds no concrete escalation trigger, create only `Assess`, `Change`, and `Verify`. Final reconciliation is still mandatory. If concrete escalation evidence appears or a specific material risk remains unresolved, stop before the next production edit and replace/extend these with Wave 1 + Wave 2 for the standard coordination plan.

### Wave 1 — Lifecycle (Path **locked**, standard coordination chain)

Create **9 items** — ids **`L-Entry`** … **`L-Artifacts`** — per `sangfor-writing-plans/references/sop-lifecycle-envelope.md`.

- Set current phase `in_progress`; completed `completed`.
- Emit **`[sop]`** on each phase transition.

### Wave 2 — Inner plan (start **L-Implement** / Task 0)

When executing committed `plan.md`, keep lifecycle todos plus at most the **active task** when the platform benefits from it. Tasks 0…N+3 and their step checkboxes remain authoritative in `plan.md`; do not copy the full inner checklist into the platform Todo rail.

### Wave 3 — Scope change

- New tasks in plan → **merge** new todo items (do not wipe completed work).
- Re-run review/verify → set **L-Review** / **L-Verify** back to `pending` / unchecked in SQL.
- After **`[sop↻]`** / **`[plan↻]`** → re-read `plan.md`, **reconcile** todos to file (file wins).

---

## Re-anchor after side chat (mandatory)

When execution resumes after side chat: read `plan.md`, reconcile the lifecycle/active-task Todo, emit one `[sop↻]` or `[plan↻]`, and continue the first unchecked task. Pure Q&A that does not resume or change the cycle needs no Todo call.

Hooks remind you at session start — see **`sop-lifecycle-todo-gate.md`**.

## Final reconcile gate (mandatory before completion wording)

Before any final response or message that says the SOP cycle is **done**, **fixed**, **complete**, **verified**, **ready**, or equivalent:

1. **Read** the current `plan.md` from disk.
2. Compare Track B with Track A: compact coordination `Assess` / `Change` / `Verify`, or standard-profile lifecycle + inner checkboxes including N+2/N+3.
3. Call the real platform Todo API one final time and set the platform todo state to match the file and lifecycle outcome.
   - **Codex:** call `update_plan` with final `completed` / `pending` / `in_progress` states.
   - Cursor / Claude: call `TodoWrite`.
   - Gemini: call `write_todos`.
   - Copilot: update the session `todos` table.
4. If `plan.md` says a task is complete but platform Todo still shows it open, completion wording is forbidden until reconciled.
5. If the platform UI appears stale after the API call, treat that as a completion blocker unless you can verify the API state reflects the final lifecycle and explain the UI delay.

This gate is separate from ordinary per-step sync. It exists to catch drift introduced by long runs, side chat, compaction, or model resumes.

## Existing-session additions (mandatory)

SessionStart does not run again when the user adds work inside an existing chat. On **every new user message**, classify the message before substantive work:

| Message type | Required action |
|--------------|-----------------|
| Same locked path, additional change | Re-read `plan.md`, extend/update tasks if needed, merge new platform todos, reset review/verification todos when scope changes |
| New scope or path | Re-lock Path; rebuild requested outcome → sibling surfaces → source-of-truth contracts → technical surfaces → `impact-scope` → full ship/pre-merge command set; choose `compact | standard`; create `Assess / Change / Verify` or a fresh Wave 1 set accordingly |
| Pure Q&A / status / side chat | Answer directly; preserve Todo state unchanged. Resume handling uses the row below. |

Never skip platform todos because the session already started earlier.

---

## Done wording

**SOP cycle complete** only when platform todos show either **L-Artifacts** (+ inner N+2/N+3) for a standard coordination plan or **Verify** for a compact coordination plan, `plan.md` matches, and the memory gate is satisfied.
