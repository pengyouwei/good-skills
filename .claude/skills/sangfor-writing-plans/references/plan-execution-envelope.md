# Plan execution envelope (mandatory — standard-profile inner / implementation layer)

This expanded envelope is for `SOP coordination profile: standard`. Eligible compact coordination plans use the execution and close checklist in `compact-coordination-profile.md`; an escalation trigger upgrades to this envelope before the next production edit.

**Two layers in one archived `plan.md`:**

| Layer | Section | Reference |
|-------|---------|-----------|
| **Outer — standard coordination** | `## SOP lifecycle envelope` | **`sop-lifecycle-envelope.md`** + **`sop-lifecycle-progress.md`** (`[sop]` lines) |
| **Inner — implementation** | `## Pass gate` + `## SOP execution envelope` + Tasks 1…N | This file + **`plan-execution-progress.md`** (`[plan]` lines) |

**DRY rule:** Shared execution policy lives in the **plan header** (once). Implementation **tasks** contain build steps only; they **reference** the default Pass gate unless this task needs **extra** gate items.

**Authoring:** After `## Multi-perspective checklist (mandatory)`, add **`## SOP lifecycle envelope`**, then **`## Pass gate (implementation tasks)`** and **`## SOP execution envelope`**, then Tasks 1…N.

| Variant | `Execute with (REQUIRED):` |
|---------|----------------------------|
| **A — Subagent (recommended)** | `sangfor-subagent-driven-development` |
| **B — Inline** | `sangfor-executing-plans` |

Executors: **STOP** if `Execute with` is missing, `TBD`, or disagrees with the Pass gate variant in the header.

**Progress (mandatory):** **`references/plan-execution-progress.md`** — **one compact `[plan]` line** per step end (and re-anchor after side chat); not a full table every time.

## Standing execution authorization (default)

Once `Plan execution authorization` is recorded by the passing auto-execute gate or a resolved manual path, treat it as standing authorization through Tasks 1…N, Task N+1 review-risk decision, and Task N+2 full verification. Progress summaries, worker terminal receipts, task boundaries, and review entry are **not** human checkpoints.

Pause and ask only when forward progress requires information or authority that cannot be resolved safely from the confirmed artifacts, repository, or existing user instructions: a material scope/design choice, missing credential or permission, destructive/external action not already authorized, unresolved blocker or repeated verification failure, or an explicitly requested human checkpoint. At Task N+3, ask for the branch integration choice only when not already selected.

Status/progress messages are non-blocking: emit them and continue working in the same turn. Do not end a turn merely to announce that the next step is review or verification.

---

## Header: `## Pass gate (implementation tasks)` — copy once

Place in the **plan header block** (after multi-perspective checklist, before `## SOP execution envelope`). Pick **one** variant.

**Skill mapping** (for executors — not repeated per task):

| Gate item | Satisfied by |
|-----------|----------------|
| Run workflow | Header **`Execute with:`** skill |
| Worktree | `sangfor-using-git-worktrees` (Task 0) |
| Test strategy | Short plan classifier; load the TDD Skill (`sangfor-test-driven-development`) only for `test-first` |
| Combined task review | Implementer checks spec compliance + code quality and records fresh test/diff evidence |
| Independent review escalation | One fresh combined reviewer only for a recorded high-risk trigger |
| Fresh evidence before “done” | `sangfor-verification-before-completion` (closing Task N+2) |
| **100%** coverage on plan-delta files | Plan §A — every changed production file has fresh scoped evidence (Task N+2); TDD order is selected independently per slice |
| No green-by-weakening product logic | Plan header **`Test integrity`** + §A′ (Task N+2 audit) |
| Branch / PR / cleanup | `sangfor-finishing-a-development-branch` (closing Task N+3) |
| Memory | `sangfor-memory` capture-or-skip (closing Task N+3) |
| Progress visible every step | **`references/plan-execution-progress.md`** |

### Variant A — Subagent (default)

```markdown
## Pass gate (implementation tasks)

Applies to **every** implementation task (Tasks 1…N) unless a task declares **Pass gate: task-specific** below.

An owning worker closes every included task gate before its terminal receipt (procedures per header **Execute with:**).

- [ ] This task’s tests pass (fresh command + output in session)
- [ ] Implementer combined self-review complete: spec compliance + code quality
- [ ] Fresh test command/output and diff summary recorded
- [ ] Review risk recorded: `default` or `high` with trigger
- [ ] If `high`: one independent combined review approved (no open Critical/Important)
- [ ] This task’s implementation-step checkboxes in `plan.md` updated
```

### Variant B — Inline

```markdown
## Pass gate (implementation tasks)

Applies to **every** implementation task (Tasks 1…N) unless a task declares **Pass gate: task-specific** below.

Do **not** start the next task until **all** items for the current task pass (procedures per header **Execute with:**).

- [ ] Selected strategy completed: `test-first` = RED→GREEN; `test-required` = automated tests added/run; `verification-only` = deterministic evidence run
- [ ] This task’s tests pass (fresh command + output in session)
- [ ] Record the task summary and evidence; continue automatically under standing execution authorization unless a listed pause condition applies or the human explicitly requested per-task checkpoints
- [ ] This task’s implementation-step checkboxes in `plan.md` updated
```

---

## Per-task gate line (in each Task 1…N)

Each Task declares **`Agent group / logical ownership`**, **`Owned tasks`**, **`Impact closure`**, and **`Stop boundary`**. A worker may own multiple tightly coupled Tasks and closes them end to end without controller approval between internal steps. Paths are entry points, not file allowlists; impact closure may expand to all task-relevant consumers, dependencies, siblings, tests, contracts, configuration, runtime/deploy wiring, and documentation.

**Default** — one line at the end of the task (no duplicated checklist):

```markdown
**Review risk:** `default` | `high` — `<trigger if high>`
**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.
```

**Authoring-time:** `Review risk` is required when writing Tasks 1…N (see `sangfor-writing-plans` **Authoring-time Review risk**). Pass gate “Review risk recorded” at execute time **must match** the plan line (or document a justified upgrade to `high`).

**Task-specific** — only when this task needs **extra** conditions beyond the default (runtime evidence, manual token approval, schema publish/readback, etc.):

```markdown
**Pass gate:** task-specific — default items **plus**:
- [ ] [Extra condition only for this task]
```

Do **not** copy the default checklist into the task when referencing suffices.

---

## `## SOP execution envelope` — Task 0 + closing tasks

### Task 0: Execution setup (mandatory)

- [ ] **Step 1:** Announce and load the skill named in header **`Execute with (REQUIRED):`**
- [ ] **Step 2:** Isolated workspace (`sangfor-using-git-worktrees`, unless human opted out in writing)
- [ ] **Step 3:** Read **`plan.md`** and **`design.md`** (Design line) from disk
- [ ] **Step 3b:** CodeGraph — if **configured-indexed** (not `codegraph-skip:`), run `codegraph sync` in the code project root; for each Task with **`Structural probe:`**, run probe before dispatch (`use-sangfor-sop/references/codegraph-usage-by-phase.md`)
- [ ] **Step 4:** Confirm `## Multi-perspective checklist (mandatory)` is complete — else stop and return to `sangfor-writing-plans`
- [ ] **Step 5:** TodoWrite for **lifecycle L-Entry…L-Artifacts** + Task 0 through closing tasks; extract full text of Tasks 1…N
- [ ] **Step 5b:** Read logical-ownership metadata; dispatch one self-contained ownership packet per independent deliverable. The worker owns investigation through review fixes and terminal verification; the controller retains only ownership-conflict coordination, integration, whole-scope review, and full verification.
- [ ] **Step 6:** **`PLAN_EXECUTION`** + check **L-Implement** when starting Task 0; one opening **`[sop]`** (if lifecycle not already active) + **`[plan]`** per **`references/plan-execution-progress.md`**

### Task N+1: Whole-implementation review (optional, at most once)

- [ ] Record whether a whole-scope review is warranted and continue without asking the human: run it for residual cross-task risk or interacting high-risk slices; otherwise record `not warranted` and proceed directly to Task N+2. Absence of an earlier whole-scope review alone does not warrant one. If warranted, review the complete BASE/HEAD range and every changed production file once with `code-reviewer.md` and **`REPORT_MODE: minimal`**. A review with that complete declared scope is equivalent; reference it and do not dispatch another. **Task N+1** and **final review** are the same gate.
- [ ] After fixes, precisely re-review named findings and directly changed dimensions; expand to full combined re-review only when a fix changes behavior or files outside the finding's reviewed scope. Fix Critical/Important before Task N+2.

### Task N+2: Verification

- [ ] **Full tier** only here (not during each implementation micro-step): run **`## Verification (pre-merge)`** — **§A mandatory** (**100%** on plan-delta files with fresh scoped output; TDD order remains per-slice); §B–F when present — per **`../../references/evidence-and-verification-tiers.md`** §2
- [ ] **Observable full-verify:** Shell shows the plan/project **entire** full command set with **exit 0** each; record the state-bound full-verify receipt. A subset does **not** substitute (`sangfor-verification-before-completion`)
- [ ] **Test integrity:** production behavior changes vs baseline are **only** real defects (documented), confirmed `design.md`/AC, or behavior-neutral refactors — not “make tests green” edits; wrong tests were **fixed in test code**
- [ ] If **`## Verification (pre-merge)`** is missing §A, stop and return to `sangfor-writing-plans` before any completion claim
- [ ] When **`## Operational metrics & reconciliation`** exists: prove §2 formula (ingest accounting **and** SQL entity count) per **`references/ingest-sync-operational-metrics.md`**
- [ ] **Doc–implementation alignment:** `design.md` / `plan.md` match delivered behavior (config, concurrency, migrations); update Addendum if code preceded docs — no stale sample metrics in plan tasks

### Task N+3: Close cycle

- [ ] Finish branch (4 options) + worktree cleanup per chosen option
- [ ] Memory gate: `sangfor-memory` capture-or-skip before final “done” wording

---

## Authoring checklist

1. Header: **`Execute with (REQUIRED):`** + **`## SOP lifecycle envelope`** per **`sop-lifecycle-envelope.md`** (pre-check L-Entry / L-Design when already done).
2. Header: **`## Pass gate (implementation tasks)`** (one variant, once).
3. Header: **`Test coverage and evidence:`** (100% on plan-delta files; TDD order selected independently) + **`Test integrity (business logic):`** per `sangfor-writing-plans/SKILL.md`.
4. Body: **`## Verification (pre-merge)`** with §A + §A′; **`## SOP execution envelope`** with Task 0 + closing tasks.
5. Each implementation task: steps only + **`Review risk:`** + **one** Pass gate line (`default` or `task-specific`).
6. Self-review: lifecycle + inner envelopes; no duplicated default gate checklists; **§A finalize** (no hedges); `feature`/`defect` REQ/AC map; Scope closure — per `sangfor-writing-plans` Self-Review.
