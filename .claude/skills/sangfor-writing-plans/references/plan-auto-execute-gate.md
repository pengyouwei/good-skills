# Plan auto-execute gate — after write (compact + standard coordination)

## Purpose

Reduce redundant “plan complete — shall I execute?” checkpoints when planning faithfully followed the committed spec and prior thread scope. **Compact-coordination** plans always auto-execute when eligible (`compact-coordination-profile.md`). **Standard-profile** plans auto-execute when every row in **Gate criteria** passes below.

## Gate criteria (standard coordination — all must pass)

Record `**Plan execution authorization:** `auto — plan-write gate passed — YYYY-MM-DD`` only when **every** row is true after **Self-Review** in `sangfor-writing-plans`:

| Check | Requirement |
|-------|-------------|
| **Design alignment** | Linked `design.md` is committed and unchanged in scope/contracts/AC for this plan slice. Plan REQ/AC map has no orphans. No new product/tech trade-off surfaced during plan write that belongs in design. **Design** multi-perspective row satisfied (full UI minima or scope-bound confirmation with residual risks named). |
| **Implementability** | Self-review found **no** difficult-to-land items: no placeholders/TBD, no deferred architecture choice, no discovery-heavy “figure it out during implement” steps, and no **standard trigger** newly revealed by decomposition. Structural/file map is concrete; verification commands and §A are finalized. |
| **Prior planning alignment** | Plan matches the thread’s **Locked** path, user-stated scope, and any prior `design.md` / `plan.md` addenda — no contradiction with earlier commitments, open steering, or mid-session additions not yet recorded in artifacts. |

**Any failed row** → first fix every self-resolvable plan/artifact gap inline and re-run the gate. Record `manual — <specific human decision/authority item>` and stop only when the remaining gap materially changes scope/trade-offs/risk, needs new authority, or the user requested review. Formatting, placeholders, missing mappings, incomplete file lists, or an agent-selectable execution mode are not human checkpoints.

## Auto-execute procedure (standard coordination)

When the gate passes, in the **same turn** after save/commit of `plan.md`:

1. Run **`references/plan-execution-mode-selection.md`** — set **`Execute with (REQUIRED):`**, Pass gate variant (**A** = subagent, **B** = inline), and **`**Execution mode (auto):**`** with one-line rationale. **Do not** default to inline; **do not** ask the human.
2. Record `**Plan execution authorization:** `auto — plan-write gate passed — subagent|inline — YYYY-MM-DD``.
3. Mark **L-Plan** complete; set **L-Implement** / Task 0 in progress; sync platform todos.
4. Load the selected execution skill and start Task 0 → Task 1 without “Which approach?” or “shall I execute?”.

**Forbidden** after a passing gate:

- Ending the turn with plan-approval / continue / execution-method prompts
- Waiting for a separate “approve this plan” message before the first scoped edit

**Still stop and ask** for: material blockers, missing authority (credentials, destructive discard), unresolved **closeout** push menu, or an explicitly requested checkpoint — **not** for Subagent vs Inline when the gate passed and **`plan-execution-mode-selection.md`** recorded the mode.

## Manual handoff (human decision/authority or requested review stop)

When a gate row still fails **after self-fix attempts** because resolution needs human judgment/authority, or the human asked to review the plan before execution:

1. Record `manual — <reason>` on the authorization line.
2. Present one focused decision/authority gap; **do not** ask for general plan approval.
3. After resolution, re-run the gate. If it passes, follow **Auto-execute procedure**; if the human explicitly chose an execution method during resolution, honor that choice once — no repeat ask.

### Execution method choice (manual path only)

Use only when the human explicitly requested to choose the execution method. Resolving another decision/authority gap does not by itself create an execution-method checkpoint; re-run the gate and auto-select instead.

**"Plan complete and saved to `…/plan.md`. Two execution options:**

**1. Subagent-Driven (recommended)** — dispatch by provisional agent group

**2. Inline Execution** — `sangfor-executing-plans` in this session

**Which approach?"**

Apply header/envelope updates per `sangfor-writing-plans` **Execution Handoff — manual path**.

## Compact coordination

Eligible **`SOP coordination profile: compact`** plans **always** auto-execute after write (`compact-coordination-profile.md` — **Auto-execute after write**). This reference’s standard-profile gate does not replace compact-coordination eligibility; compact coordination does not use the Subagent vs Inline menu.

## Cross-references

- `use-sangfor-sop` — **Plan authorization** (compact + standard coordination)
- `plan-execution-mode-selection.md` — intelligent Subagent vs Inline (no human menu)
- `sangfor-executing-plans` — inline path
- `sangfor-subagent-driven-development` — subagent path when selection chooses it
