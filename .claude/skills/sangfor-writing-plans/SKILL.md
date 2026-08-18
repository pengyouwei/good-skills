---
name: sangfor-writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

# Writing Plans

## Overview

Write comprehensive implementation plans assuming the engineer has zero context for our codebase. Document the files, contracts, implementation, and verification needed for requirement-complete delivery. Give them bite-sized tasks. DRY. YAGNI. Classify the test strategy per implementation slice.

Assume they are a skilled developer, but know almost nothing about our toolset or problem domain. Assume they don't know good test design very well.

**Announce at start:** "I'm using the sangfor-writing-plans skill to create the implementation plan."

## Multi-perspective plan review (mandatory by work type)

Before **`plan.md`** is **complete**, satisfy the **Mandatory by work type** tables in **`../sangfor-writing-skills/references/plan-review-perspectives-hub.md`**. Record outcomes in **`## Multi-perspective checklist (mandatory)`** inside **`plan.md`** (see header template below).

**Coordination-profile gate:** First run `references/compact-coordination-profile.md`. Lock the engineering envelope—requested outcome, sibling surfaces, source-of-truth contracts, technical surfaces, and an auditable `impact-scope` that resolves the project full ship/pre-merge set—before choosing `compact | standard`. Compact coordination compresses the plan and interaction rail only.

Skill-local cues: `references/plan-review-perspectives.md`.

## Prerequisites (hard gate)

### Lock the engineering envelope, then choose a coordination profile

Before creating lifecycle todos or drafting a plan, record the engineering envelope required by `references/compact-coordination-profile.md`, then choose one result:

- **`SOP coordination profile: compact`** — use only after the engineering envelope is complete and no standard trigger applies; use the compact template and three live todos. Default execution is inline and auto-executes after write.
- **`SOP coordination profile: standard`** — use when a trigger applies or any material envelope item remains unresolved; follow every prerequisite and section below.

Reassess on every scope or contract correction. If the correction exposes an omitted sibling surface, mistaken source contract, invented model concept, or reduced verification set, invalidate the compact assessment and verification receipt before the next production edit.

### Standard-profile prerequisites

**STOP. Do not write a plan** unless all of the following are true:

1. **`design.md`** on the path locked by **use-sangfor-sop** is **committed** and includes **Phase 1**, **`## Specification (SDD)`**, and **Phase 2** for the **work you are about to plan** (`sangfor-brainstorming/references/artifact-model.md`, **`sangfor-brainstorming/references/sdd-design-checklist.md`** — addendum in the same file: **Locked path: design and plan addendum**). Default: `{doc_root}/{iteration}/{requirement}/{frontend|backend}/design.md` (segments **locked**, not ad-hoc).
2. The committed spec (and any supplement) has passed the **design confirmation gate**: human decision items were resolved, or it carries **`Design confirmation: self-reviewed — no human decision items`**. This applies to both coordination profiles; a separate document-review turn is not a prerequisite. If the user is only asking exploratory questions, you are not in this skill.
3. You are not substituting a plan for a missing spec for **net-new `feature` or `defect`** work.
4. For `SOP coordination profile: standard`, include **`## Multi-perspective checklist (mandatory)`** and complete every row with substantive prose before treating the plan as ready.

**Before** drafting or extending **`plan.md`:** **Read** the committed **`design.md`** (and existing **`plan.md`**, if you extend it) from disk when available—**not** from chat memory alone. Match **`Document language:`** to `design.md` per **`../sangfor-brainstorming/references/artifact-locale.md`**; plan title, tasks, and reviewer prose use that language.

If any prerequisite fails, return to **sangfor-brainstorming** (or the entry skill) until it does.

For `SOP coordination profile: compact`, the linked design may be omitted only when the eligibility record proves there is no behavior, scope, contract change, or material change to deliverable semantics requiring a spec. Purely editorial changes may qualify; normative docs and operational instructions are classified by effect. If a spec-relevant change exists, cite the committed, confirmed `design.md`; compact coordination does not waive a required design.

**Context:** Run in a dedicated worktree when your environment supports it (see `sangfor-using-git-worktrees`).

**Save plans to:** the locked `doc_root` / `iteration` / `requirement` / `frontend|backend` context (the same as `design.md` when one is required), file **`plan.md`**: `{doc_root}/{iteration}/{requirement}/{frontend|backend}/plan.md`

## Scope Check

If the spec covers multiple independent subsystems, it should have been broken into sub-project specs during sangfor-brainstorming. If it wasn't, suggest breaking this into separate plans — one per subsystem. Each plan should produce working, testable software on its own.

## File Structure

Before defining tasks, map out which files will be created or modified and what each one is responsible for. This is where decomposition decisions get locked in.

**CodeGraph (when indexed):** Before finalizing the file map, run **`codegraph_explore`** or **`codegraph_impact`** on the main entry symbols named in **`design.md`** — per **`use-sangfor-sop/references/codegraph-usage-by-phase.md`** (L-Plan). Do not rely on Grep-only exploration for cross-file decomposition.

- Design units with clear boundaries and well-defined interfaces. Each file should have one clear responsibility.
- You reason best about code you can hold in context at once, and your edits are more reliable when files are focused. Prefer smaller, focused files over large ones that do too much.
- Files that change together should live together. Split by responsibility, not by technical layer.
- In existing codebases, follow established patterns. If the codebase uses large files, don't unilaterally restructure - but if a file you're modifying has grown unwieldy, including a split in the plan is reasonable.

This structure informs the task decomposition. Each task should produce self-contained changes that make sense independently.

## Bite-Sized Task Granularity

**Each step is one action (2-5 minutes):**
- For a `test-first` slice: write the behavior test → observe the expected failure → implement.
- For a `test-required` slice: implement from the fixed source contract → add/update automated tests → run them.
- For a `verification-only` slice: record the exact verification before editing → implement → run it.
- "Implement the smallest requirement-complete change for this test and known contract" - step
- "Run the required test or named verification and record actual evidence" - step
- "Commit" - step

## Per-task test-strategy gate

Record one strategy for each implementation slice without loading the full TDD Skill for routine classification:

- **`Test strategy: test-first — <failure-first value/risk>`**
- **`Test strategy: test-required — <explicit behavior contract + automated test command>`**
- **`Test strategy: verification-only — <proof of no new product behavior + exact verification>`**

Load `sangfor-test-driven-development` only after selecting `test-first`. Split mixed effects when practical; otherwise use the strictest strategy warranted by the risky behavior. Verification is mandatory for every strategy.

## Plan Document Header

`SOP coordination profile: compact` uses the template in `references/compact-coordination-profile.md`. `SOP coordination profile: standard` MUST start with this header:

```markdown
# [Feature Name] Implementation Plan

> **For agentic workers:** Do **not** implement from this file without loading the execution skill on the **`Execute with:`** line below. Checkbox (`- [ ]`) syntax tracks progress in this file.

**Execute with (REQUIRED):** `sangfor-subagent-driven-development` | `sangfor-executing-plans`
*(Set by `references/plan-execution-mode-selection.md` when the auto-execute gate passes; manual path only for a residual human decision/authority item or requested review stop. Match Pass gate Variant A/B.)*

**Execution mode (auto):** `subagent — <rationale>` | `inline — <rationale>` | `manual — <human choice>` *(from `plan-execution-mode-selection.md`; compact coordination: usually `inline`)*

**Design:** `…/{iteration}/{requirement}/{frontend|backend}/design.md` (absolute or repo-relative; must match the committed design; use `design-spec.md` only if that is the team’s legacy name)
**SDD gate:** satisfied — REQ/AC + self-review per `sangfor-brainstorming/references/sdd-design-checklist.md` on YYYY-MM-DD (or legacy waiver note agreed with user)
**Design confirmation:** `self-reviewed — no human decision items` | `resolved — <human decision + date/message>`
**Plan execution authorization:** `auto — plan-write gate passed — subagent|inline — YYYY-MM-DD` | `manual — <human decision/authority item or requested review stop>` *(gate: `plan-auto-execute-gate.md`; mode: `plan-execution-mode-selection.md`; compact coordination plans omit gate line — see `compact-coordination-profile.md`)*
**Document language:** `zh-CN` | `en` | …  *(MUST match linked `design.md`; resolve per `sangfor-brainstorming/references/artifact-locale.md`)*
**Work type:** `feature` | `defect` | `other`

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

**Test strategy:** Classify each implementation slice as `test-first`, `test-required`, or `verification-only` using the short gate above. Only `test-first` loads `sangfor-test-driven-development`; all routes name and run exact evidence. Split mixed routes when practical.

**Test coverage and evidence:** Every changed production file has fresh, file-scoped evidence in **`## Verification (pre-merge)`** §A and MUST reach **100%** of the applicable repository/CI coverage metric (normally line + branch). List every file and its exact command/report scope; approved exclusions require explicit human sign-off. This coverage gate is independent of test order: `test-first` uses RED when failure-first adds material assurance, `test-required` may implement an explicit contract before adding/running tests, and `verification-only` proves no new product semantics with deterministic evidence. Coverage never substitutes for required runtime, integration, deploy, or cross-service evidence.

**Test integrity (business logic):** Do **not** change **existing** business semantics **only** to make tests pass. **Allowed** production edits: **real defects** (symptom + evidence in task/`design.md`), behavior required by the **confirmed** `design.md` / AC, or **behavior-neutral** refactor. **Forbidden:** weakening assertions or mocks, deleting validation/guards, or changing product code when the spec is unchanged but the test was wrong.

**Code comments:** **Necessary, not noisy** — add comments where they help a reader grasp intent and non-obvious logic quickly; do not restate what the code already says. Language matches **`Document language:`**.

**Integration Tests:** [Required for runtime/data/deploy or cross-service integration scope. Point to **`## Verification (pre-merge)`** when present; name owning Tasks and **build tags** if any. See `references/plan-body-sections.md`. Ingest/sync: add **`## Operational metrics & reconciliation`** per `../references/ingest-sync-operational-metrics.md`.]

## Multi-perspective checklist (mandatory)

`Work type` **must match** the header line above and **`design.md`**. Rules: **`../sangfor-writing-skills/references/plan-review-perspectives-hub.md`** → **Mandatory by work type**, **No skips**, **Scope-bound confirmation**.

- [ ] **CEO posture** — Named per hub for this `Work type`. Substantive text (not a label alone): …
- [ ] **Eng minimum** — Step 0 / blast radius / smallest-change per hub, including reuse-first, mature open-source component check, and centralized multilingual/i18n logic when in scope. Substantive bullets or paragraphs: …
- [ ] **Design** — Full UI minima **or** **scope-bound confirmation** (cite `design.md`; residual risks; task mapping). **No `N/A`.**
- [ ] **DevEx** — Full DevEx minima **or** **scope-bound confirmation** (same rigor as Design row). **No `N/A`.**
- [ ] **Error & rescue / observability** — Named failure modes and visible signals (tests/logs/metrics/UI) for this change; for `feature`/`other`, explicit — **do not** reply “see Eng” without naming signals here.

## Pass gate (implementation tasks)

*(Copy Variant A or B from `references/plan-execution-envelope.md` — **once** in the header; do not repeat in every task.)*

Applies to **every** implementation task (Tasks 1…N) unless a task marks **Pass gate: task-specific**.

- [ ] This task’s tests pass (fresh command + output in session)
- [ ] Spec compliance ✅ for this task vs `design.md` / plan scope
- [ ] Code quality review approved (no open Critical/Important)
- [ ] This task’s implementation-step checkboxes in `plan.md` updated

---
```

## SOP lifecycle envelope (mandatory — outer / standard-profile workflow)

**Source:** `references/sop-lifecycle-envelope.md` — auto-derived from **`use-sangfor-sop`** § Single workflow (entry → design → plan → implement → review → verify → close → memory → artifacts).

**Progress:** `references/sop-lifecycle-progress.md` — one **`[sop]`** line per **lifecycle phase** change; session todos before `plan.md` exists.

**Dual track:** **Platform Todo API** = live session rail (**mandatory** — `use-sangfor-sop/references/platform-todo-sync.md`). **Committed `plan.md`** = 沉淀 archive. Standard coordination plans add **`## SOP live-state checklist`** from `references/sop-lifecycle-envelope.md`. Compact coordination plans use `Assess` / `Change` / `Verify` from `references/compact-coordination-profile.md` instead of copying the full envelope.

## SOP execution envelope (mandatory — inner / standard-profile implementation)

Shared policy lives in the **header** (`Execute with`, **Pass gate**, **Test strategy** line). The envelope section holds **Task 0** and **closing tasks** only.

**Source:** `references/plan-execution-envelope.md` — Variant A/B must match header **`Execute with:`**. Executors must follow **`references/plan-execution-progress.md`** (one **`[plan]`** line per step end; **`[plan↻]`** after interruptions).

**Plan execution progress (for executors, not duplicated in every plan):** See **`references/plan-execution-progress.md`** — mandatory when executing; authors may add a one-line reminder in Task 0 if helpful.

**Placement in `plan.md`:**

1. Header — metadata, multi-perspective checklist
2. **`## SOP lifecycle envelope`** — standard coordination phases L-Entry…L-Artifacts (`sop-lifecycle-envelope.md`)
3. **`## Pass gate (implementation tasks)`** (defined once)
4. Optional body sections (`plan-body-sections.md`)
5. **`## SOP execution envelope`** — Task 0 + closing tasks N+1…N+3
6. **Task 1…N** — implementation steps only; end with **`Pass gate: default — see … above`** or **`Pass gate: task-specific — default plus …`**

**Hard rules:**

- Do not copy the default Pass gate checklist into every task — **reference** the header section.
- Add **task-specific** gate items only when this task needs extras (runtime evidence, manual approval, contract readback, etc.).
- Do not finalize without header Pass gate, Task 0, closing tasks, and a Pass gate **line** on each implementation task.
- Do not leave **`Execute with:`** as `TBD` when offering the plan for execution.

## Optional plan body sections (scope-bound)

Between the header and **`## SOP execution envelope`** (or before tasks if executors need context first), add **only what this plan needs** — templates in **`references/plan-body-sections.md`**:

| Section | When |
|---------|------|
| **`## File structure (planned)`** | Multi-file / multi-service; lock paths before tasks |
| **`## Deprecation / migration inventory`** | Replacing legacy patterns; delete/ban lists with Task mapping |
| **`## Verification (pre-merge)`** | **Mandatory** — §A finalize (no hedges) + §A′; **AC/REQ traceability** for `feature`/`defect`; §B–F when runtime/integration/E2E applies |
| **`## Deferred (explicit)`** | Out-of-cycle items + Scope closure / zero-code owners when needed |
| **`## Task order (suggested)`** | Non-obvious dependencies or parallel tracks |

Tasks **reference** these sections (`per Verification §D`, `clears Legacy L4`) instead of copying tables. Closing envelope **Task N+2** runs **Verification** when present, else project default commands.

## Task Structure

Classify the Task using the **Per-task test-strategy gate** above. Use the RED → GREEN template only for `test-first`. For `test-required` or `verification-only`, use this shape:

```markdown
**Test strategy:** `test-required — <contract + automated tests>` | `verification-only — <no new behavior + deterministic verification>`

- [ ] **Step 1: Record the strategy and exact evidence**

`Verification route: <exact test command/readback/visual/static check>`

- [ ] **Step 2: Implement the bounded, source-contract-aligned change**

- [ ] **Step 3: Add/update automated tests when strategy is test-required**

- [ ] **Step 4: Run the named evidence and record actual output**

Run: `<exact command/readback/check>`
Expected: `<observable result fixed by the source contract>`
```

````markdown
### Task N: [Component Name]

**Agent group / logical ownership:** `G1 — <independently deliverable outcome/domain>`
**Owned tasks:** `Task N[, Task N+1…]` *(one worker may own multiple tightly coupled tasks end to end)*
**Impact closure:** `<callers/callees, reverse dependencies, siblings, tests/config/contracts/generated/runtime/deploy/docs rules>`
**Stop boundary:** `<ownership collision, human decision/authority, changed outcome, or environment blocker>`

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py:123-145`
- Test: `tests/exact/path/to/test.py`

**Structural probe:** *(optional — cross-file / shared symbols only)* `codegraph_impact("SymbolName")` before Step 1 when CodeGraph indexed; else `N/A — <reason>`

**Review risk:** `default` | `high` — *trigger if high* *(authoring-time; see **Authoring-time Review risk** below)*

**Test strategy:** `test-first — <failure-first value/risk reason>`

- [ ] **Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/path/test.py::test_name -v`
Expected: FAIL with "function not defined"

- [ ] **Step 3: Write the smallest implementation that satisfies this test and the known contract**

```python
def function(input):
    return expected
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/path/test.py::test_name -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add tests/path/test.py src/path/file.py
git commit -m "feat: add specific feature"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.
````

Agent groups define provisional logical ownership, not file allowlists. Group adjacent tasks that share a requirement-complete outcome/module/call chain; split independent deliverables or overlapping write ownership. A delegated worker owns all listed Tasks through investigation, implementation, tests, task-scope review, fixes, and re-verification without controller continuation approval. It may expand to task-relevant impact surfaces and pauses only at the declared stop boundary.

### Authoring-time Review risk (mandatory on Tasks 1…N)

Declare **`Review risk:`** on **each** implementation task when writing the plan (not only when executing Pass gate).

| Declare `high` (+ one-line trigger) when the task touches… | Else |
|------------------------------------------------------------|------|
| Authz / permissions / tenant-or-org isolation | `default` |
| Public API contract (proto / OpenAPI / stable error codes clients depend on) | |
| Schema / migration / effective-query semantics that change who sees data | |

Executors still record the same field in Pass gate evidence; **omitting it at authoring is a plan defect**. Authz+contract slices must not wait for Task N+1 to discover they were `high`.

### Step fidelity (code blocks — risk-scaled)

| Touch mode | Required in Steps | Full implementation code block |
|------------|----------------------------------------|--------------------------------|
| **Create** new focused module/file | `test-first`: failing behavior test + exact red/green command. Other strategies: source contract + exact automated test or deterministic verification | **Yes** — show the new code |
| **Modify** large/existing production file | `test-first`: fail intent + exact test command. Other strategies: strategy reason + exact evidence command | **No** — do not paste stale full-file rewrites; implementer uses Structural probe + design |

**Forbidden:** collapsing an entire red→green cycle into one checkbox (`Step 1–4: TDD…`) with no command or Expected. **Forbidden:** “complete code every step” as an excuse to dump unreproducible legacy file bodies into the plan.

**Task-specific gate example** (only when needed):

````markdown
**Pass gate:** task-specific — default items **plus**:
- [ ] Health endpoint returns 200 and migration row visible in DB (runtime evidence)
````

## Optional V0 Plan Enhancer (Non-Gating)

This lane uses an add-on package, not inline templates.

- **Dynamic load trigger:** when user requests v0 migration style, or plan steps are clear but lack proof/rollback clarity.
- **Load skill:** `sangfor-v0-supplemental-kit`
- **Scope:** planning supplement (`Why now`, `Proof`, `Rollback/Abort`)
- **Contract:** when loaded, satisfy the add-on Output Contract.
- **Hard rule:** this add-on is non-gating and must not replace required plan header, selected test strategy, or integration test requirements.

## No Placeholders

Every step must contain the actual content an engineer needs. These are **plan failures** — never write them:
- "TBD", "TODO", "implement later", "fill in details"
- "Add appropriate error handling" / "add validation" / "handle edge cases"
- "Write tests for the above" (without actual test code / fail intent / exact command)
- "Similar to Task N" (repeat the needed content — the engineer may be reading tasks out of order)
- Steps that describe what to do without showing how (per **Step fidelity**: new files need code; modify-existing needs fail intent + exact commands)
- References to types, functions, or methods not defined in any task
- Tasks that change config/schema/contracts but omit publish/sync/readback verification
- Plans that require manual test data/tokens/IDs for core validation without explicit human approval
- Mutable domains with no named source of truth (config, schema, API contract, policy)
- Plans for runtime/data/deploy or cross-service integration scope that omit integration test tasks
- Standard coordination plans without **`## Verification (pre-merge)`** §A listing every create/modify production file, its 100% scoped coverage evidence, selected test strategy, and exact command; compact-coordination production-code plans carry the equivalent mapping in **`## Verify`**
- §A rows with hedges: 「若新建」「或等价」「if needed」「可选文件」 — Change must be `create` \| `modify` \| approved `exclude` only (**§A finalize** in `references/plan-body-sections.md`)
- Tasks that imply “change production until green” without citing a **real defect** or **confirmed** spec change
- Implementation tasks missing **`Review risk:`** when **Authoring-time Review risk** applies (authz / contract / migration / isolation → must be `high`)
- Implementation tasks missing **`Test strategy:`**, using a strategy that disagrees with their Steps, or lacking exact evidence commands/results
- Goal / Architecture / File structure naming a component that is in **neither** Tasks **nor** Deferred **nor** an explicit 「本 plan 无代码变更」line (**Scope closure**)

## Remember
- Exact file paths always
- Step fidelity: full code for **creates**; fail intent + exact commands for **modify-existing** (see above) — not unreproducible full-file dumps
- Exact commands with expected output; never collapse red→green into one bare checkbox
- DRY, YAGNI, per-slice `test-first` / `test-required` / `verification-only` classification
- For runtime/data/deploy scope, include runtime evidence steps: health + logs + persistence/result checks
- Do not finalize `plan.md` for runtime/data/deploy or cross-service integration scope without explicit integration test tasks and commands
- Do not finalize a standard-profile `plan.md` without the completed five-row **Multi-perspective checklist**; do not finalize a compact-coordination `plan.md` without its eligibility record and compact perspectives line
- Header includes **`Code comments:`** principle (necessary, not noisy)
- Every plan includes fresh verification: standard coordination plans use **`## Verification (pre-merge)`** §A; compact coordination plans use **`## Verify`** with an exact **Full ship/pre-merge command set** and equivalent file-scoped evidence for production code
- Multi-module/service plans record `impact-scope`: authoritative baseline, changed-file owners, reverse dependency closure, affected service roots/global gates, exclusions with proof, and fail-closed `full-repo` fallback; direct imports alone never justify skipping a service
- Header includes **`Test coverage and evidence:`** and **`Test integrity (business logic):`** lines; tasks do not instruct green-by-weakening-product-logic
- `feature` / `defect`: REQ/AC → Task \| Deferred \| zero-code map present before finalize

## Self-Review

After writing the complete plan, look at the spec or compact-coordination eligibility record with fresh eyes and check the plan against it. This is a checklist you run yourself — not a subagent dispatch.

For `SOP coordination profile: compact`, self-review the eligibility rows, exhaustive file list, exact verification command, rollback, compact perspectives, and upgrade triggers; the standard-profile-only checks below do not need to be expanded into the file.

**1. Spec coverage (REQ/AC map — hard gate for `feature` / `defect`):** For every normative **REQ-*** / **AC-*** in linked `design.md` (and any Addendum), record one disposition — put the map in **`## Verification (pre-merge)` → AC / REQ traceability** (preferred) or an equivalent short table in the plan body:
- **Task N** (implements / verifies), or
- **Deferred** (explicitly not this cycle — must also appear under `## Deferred`), or
- **Zero-code this plan** (behavior already shipped; one-line evidence, e.g. existing test / symbol).
Orphan REQ/AC = plan defect. Do **not** finalize on skim-only confidence. (`Work type: other` — map only the normative bullets that exist; if none, state that once.)

**2. Scope closure:** Every component named in **Goal**, **Architecture**, or **File structure** lands in **Tasks ∪ Deferred ∪「本 plan 无代码变更」**. Named surfaces with no owner (e.g. BFF thin shell in prose only) = plan defect.

**3. Placeholder scan:** Search for red flags in **No Placeholders** (including §A hedges and collapsed TDD steps). Fix them.

**4. Type consistency:** Types, method signatures, and property names in later tasks match earlier tasks.

**5. Multi-perspective checklist (standard coordination):** Present, **every box checked** with substantive prose, matches **`Work type`**, **No skips** / **Scope-bound confirmation**. Compact coordination: compact perspectives line.

**6. Execution envelope and test-strategy consistency:** **`Execute with (REQUIRED):`**, **`## Pass gate`** once, **`## SOP execution envelope`** Task 0 + closing; each Task 1…N has Pass gate **line**, **`Review risk:`**, and exactly one **`Test strategy:`**. Confirm `test-first` uses RED→GREEN; `test-required` adds/runs automated tests; `verification-only` proves no new product behavior and runs deterministic evidence.

**7. Optional body sections:** Applicable blocks from **`references/plan-body-sections.md`** — not duplicated inside every task.

**8. Document language:** **`Document language:`** present, matches linked **`design.md`**, per **`../sangfor-brainstorming/references/artifact-locale.md`**.

**9. Code comments:** **`Code comments:`** line present in header.

**10. Test coverage / §A finalize:** **`Test coverage and evidence:`** present; §A lists each create/modify file with fresh scoped evidence proving 100% of the applicable metric; **no hedged rows**. Record the selected TDD strategy separately—100% coverage does not imply RED-first. Structure decided inside a Task → that Task (or immediate follow-up before handoff) **finalizes** §A (`create`/`modify`/`exclude` only). See `plan-body-sections.md` **§A finalize**.

**11. Test integrity:** **`Test integrity (business logic):`** present; no green-by-weakening; behavior diffs map to defect evidence or confirmed AC.

**12. Impact-scope audit:** Exact commands cover every affected module/service and applicable global gate; every excluded service has ownership/dependency proof; uncertainty or an authoritative whole-repo-only entry uses `full-repo`.

**13. Plan auto-execute gate (standard coordination):** Evaluate `references/plan-auto-execute-gate.md` — design alignment, implementability, prior-planning alignment. Record `**Plan execution authorization:**` `auto` or `manual — <reason>`.

**14. Execution mode (full + compact coordination):** Run `references/plan-execution-mode-selection.md` — intelligent Subagent vs Inline; record `**Execution mode (auto):**` and set **`Execute with:`** + Pass gate variant. Fix blockers before handoff when gate is `manual`.

If you find issues, fix them inline. Orphan REQ/AC → add Task, Deferred row, or zero-code line before handoff.

## Execution Handoff

**Authorization sources:** (1) **Compact coordination** — saving an eligible compact `plan.md` after self-review. (2) **Standard coordination** — saving `plan.md` after self-review when every row in `references/plan-auto-execute-gate.md` passes. (3) **Manual** — a residual human decision/authority item or explicit review stop was resolved; ordinary self-fixable plan defects do not create a human checkpoint.

Once authorized, run continuously through implementation, whole-scope review, and full verification. Do not ask for another `continue` at task or review boundaries.

**Compact coordination plans:** Do not wait for a second “execute / continue / approve plan” turn.

**Standard coordination plans — default:** After self-review, run the **plan auto-execute gate**. When all rows pass, auto-select the execution mode and execute in the same turn. When a row fails, fix self-resolvable plan/artifact gaps inline and re-run the gate; use the manual path only if the remaining gap is a real human decision/authority item or the user requested review.

### Compact coordination plans — write then execute in the same turn

For `SOP coordination profile: compact`:

1. Set **`Execute with:`** to `sangfor-executing-plans` and **`Execution mode:`** to `inline` in the compact plan (see `references/compact-coordination-profile.md`).
2. **Do not** present the Subagent-Driven vs Inline choice.
3. After self-review and save, **immediately** (same turn) load the execution skill and run `Change` → `Verify` — do **not** stop for plan confirmation or “shall I execute?”
4. If the human explicitly requested subagent/delegation or another special requirement, record it on **`Execution mode:`**, set **`Execute with:`** accordingly, then proceed without a further confirmation ask.

### Standard coordination plans — auto-execute (gate passed)

When `references/plan-auto-execute-gate.md` passes:

1. Run **`references/plan-execution-mode-selection.md`** — set **`Execute with (REQUIRED):`**, Pass gate variant, and **`Execution mode (auto):`** with rationale.
2. Record `**Plan execution authorization:** `auto — plan-write gate passed — subagent|inline — YYYY-MM-DD``.
3. **Immediately** (same turn) load the selected execution skill and start Task 0 → Task 1.

### Standard coordination plans — manual path (human decision/authority or review stop)

After saving a standard coordination plan, use this path **only when** a gate failure cannot be resolved without human judgment/authority or the human asked to review before execution. Ask the specific decision first; after resolution re-run the gate and auto-select execution mode. Do not offer the menu below for formatting, placeholders, missing mappings, or other self-fixable defects.

Offer an execution-method menu **only** when the human explicitly requested to choose the method (including a requested plan review stop that asks for handoff options):

**"Plan complete and saved to `…/plan.md` (same `{doc_root}/{iteration}/{requirement}/{frontend|backend}/` as the spec). Two execution options:**

**1. Subagent-Driven (recommended)** - I dispatch one ownership packet per independent deliverable; each worker closes implementation, review, fixes, and verification before a terminal receipt

**2. Inline Execution** - Execute tasks continuously in this session using sangfor-executing-plans; progress summaries are non-blocking

**Which approach?"**

**If Subagent-Driven chosen:**
- Set header **`Execute with:`** to `sangfor-subagent-driven-development`
- Set header **`## Pass gate (implementation tasks)`** to **Variant A** (once)
- Tasks reference default gate; load execution skill at Task 0

**If Inline Execution chosen:**
- Set header **`Execute with:`** to `sangfor-executing-plans`
- Set header Pass gate to **Variant B** (once)
- Tasks reference default gate; load execution skill at Task 0
