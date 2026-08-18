---
name: sangfor-v0-supplemental-kit
description: Use when v0 migration references are requested, or when brainstorming/planning/coding needs optional evidence-oriented structure without changing SOP gates
---

# V0 Supplemental Kit (Dynamic, Non-Gating)

Reference source: `git@itgitlab.sangfor.com:x-central/front-workspace.git`

This skill is an **add-on package**. Load it only when needed. It must never replace the main SOP chain or hard gates.

## Hard Rules

- Keep this supplemental. Main workflow remains `use-sangfor-sop -> brainstorming -> writing-plans -> TDD -> execution -> review -> finishing/verification`.
- Do not enforce 1:1 migration of v0 historical document structure or wording.
- Keep only additions that improve decision quality, implementation clarity, or verifiable evidence.
- If any suggestion here conflicts with a main skill, ignore this skill and follow the main skill.
- This add-on must produce explicit outputs when loaded (see **Output Contract** below).

## Multi-perspective plan review

**Mandatory at `plan.md`:** thresholds by **`Work type`** — **`sangfor-writing-skills/references/plan-review-perspectives-hub.md`** (**No skips**). Cues: **`references/plan-review-perspectives.md`**. (This add-on remains non-gating **relative to v0 supplements only** — it does **not** relax the checklist.)

## Dynamic Load Triggers

Load this skill only when at least one condition is true:

1. User explicitly asks to reference/migrate v0 style.
2. Brainstorming is stuck because options are vague and handoff is weak.
3. Plan quality is weak on "why now / proof / rollback".
4. Execution quality is weak on per-step intent and evidence sync.

## Brainstorming Supplement (Optional)

Use this lightweight set:

- **Outcome Card**
  - one-sentence user value
  - explicit non-goals
  - hard constraints
- **Approach Stress Test**
  - compare 2-3 options by cost, risk, reversibility, evidence
  - recommend one option and state why now
- **Plan Handoff Anchors**
  - first smallest testable seam
  - first risk that must be tested early
  - evidence expected for AC closure

## Planning Supplement (Optional)

For each task, optionally add:

- **Why now** - why this is the next smallest valuable slice
- **Proof** - exact command/output/artifact proving completion
- **Rollback/Abort** - what to do if assumption fails

Keep this concise and do not duplicate mandatory plan headers.

## Coding Supplement (Optional)

Run per-step mini-loop only when useful:

1. **Intent**
2. **Signal**
3. **Change**
4. **Evidence**
5. **Sync**

For subagent mode, this loop is controller-side and does not replace spec/quality review loops.

## Output Contract (Required When Loaded)

When this add-on is loaded, produce at least one concrete output for the active phase:

- **Brainstorming phase**
  - Required minimum: `Outcome Card` + at least one `Plan Handoff Anchor`
- **Planning phase**
  - Required minimum: each active task has at least one `Proof` line
  - For risk-heavy tasks, include `Rollback/Abort`
- **Coding phase**
  - Required minimum: at least one complete `Intent -> Signal -> Change -> Evidence -> Sync` loop record

The contract is mandatory for this add-on but remains non-gating for the main SOP chain.

## Effect Check

Before leaving this add-on, confirm:

- Added structure improved clarity or verification signal
- No SOP gate was bypassed or weakened
- Added content stayed minimal (no template bloat)
- Output contract requirements were actually produced for the active phase
