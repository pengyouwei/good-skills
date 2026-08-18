---
name: sangfor-executing-plans
description: Use when you have a written implementation plan to execute in a separate session
---

# Executing Plans

## Overview

Load the plan, review critically, execute continuously through review-risk classification and full verification, then request only any still-unresolved final integration choice.

**Announce at start:** "I'm using the sangfor-executing-plans skill to implement this plan."

## Multi-perspective plan review

**Mandatory at `plan.md`:** thresholds by **`Work type`** — **`sangfor-writing-skills/references/plan-review-perspectives-hub.md`**. Cues: **`references/plan-review-perspectives.md`**.

## Prerequisites (hard gate)

### Compact coordination plan (`SOP coordination profile: compact`)

When the plan header records **`SOP coordination profile: compact`** and matches **`sangfor-writing-plans/references/compact-coordination-profile.md`**:

1. Compact `plan.md` is present, readable, self-reviewed, and has no placeholders.
2. **`Execute with:`** is `sangfor-executing-plans` (unless the human explicitly forced subagent — then use that skill instead).
3. **Authorization:** if this plan was just written/saved in the same session under the compact coordination, that save **is** standing authorization — do **not** wait for a separate “execute” message (`compact-coordination-profile.md` — **Auto-execute after write**).
4. Skip standard-profile-only gates: full multi-perspective table, **`## SOP lifecycle envelope`**, **`## SOP execution envelope`** / Task 0…N+3. Use **`Assess` / `Change` / `Verify`** and the compact sections instead.
5. Prefer worktrees when the environment supports them unless the human opted out; before the first code change, **Read** `plan.md` (and `design.md` only when the **Design:** line cites one). For **compact coordination**, skip creating a worktree by default when the main workspace is clean and isolation was not requested (`compact-coordination-profile.md` interaction reductions).
6. Apply **Path default lock**, the **CodeGraph priority gate** (non-structural compact work may auto-skip; structural work must probe CodeGraph or record an explicit fallback), and the **closeout push-oriented three-option menu** from `compact-coordination-profile.md` when they apply — do not re-ask Path/CodeGraph; **do** present closeout options when unresolved. Local commit after plan authorization is the default (phased + finish).

### Standard coordination plan

**Do not start execution** until:

1. A **plan file** from **sangfor-writing-plans** is present, readable, and matches the locked path and current scope.
2. The plan includes the **standard-profile header** with at least `**Goal:**`, `**Design:**`, **`SDD gate:`**, and **`Execute with (REQUIRED):`** set to `sangfor-executing-plans` (per **sangfor-writing-plans**) consistent with **`sangfor-brainstorming/references/sdd-design-checklist.md`** (or an explicit, documented legacy waiver).
3. The plan includes **`## SOP lifecycle envelope`** per **`sangfor-writing-plans/references/sop-lifecycle-envelope.md`** and **`## SOP execution envelope`** with **Task 0** and closing tasks per **`plan-execution-envelope.md`** (Variant B). If the header says `sangfor-subagent-driven-development`, **stop** — use that skill instead.
4. **Authorization:** if **`Plan execution authorization:`** records `auto — plan-write gate passed` (with `subagent` or `inline`), or the plan was just written in-session and satisfies **`plan-auto-execute-gate.md`** + **`plan-execution-mode-selection.md`**, that save **is** standing authorization — do **not** wait for a separate “execute” or Subagent vs Inline message. **`Execute with:`** must match the recorded mode.
5. If your platform supports isolated work, prefer **using-git-worktrees** before the first code change, unless the human has opted out in writing.
6. **Before the first code change:** **Read** the current **`plan.md`** and the file the plan’s **Design:** line points to (typically **`design.md`**) from disk when available. Do not execute from chat memory or summary alone if those files are readable.

If a **standard-profile** **`plan.md`** lacks **`## Multi-perspective checklist (mandatory)`**, or any row is **unchecked**, **empty**, solely **`N/A`**, **pointer-only** without substantive prose, or **attempts to waive** multi-perspective minima, **stop** and return to **`sangfor-writing-plans`** (hub **No skips**). Do **not** apply this stop to plans eligible for compact coordination (they use the compact perspectives line).

If the plan is missing, stale, or disagrees with current scope, **stop** and go back to **sangfor-writing-plans** (or **sangfor-brainstorming** if the design is wrong), not ad-hoc patching in this skill.

**Note:** For **standard-profile** plans, **`plan-execution-mode-selection.md`** chooses inline vs subagent at plan handoff. Use **this skill** when **`Execute with:`** is `sangfor-executing-plans`. **Compact-coordination** plans stay **inline** unless the human explicitly requested delegation.

## SOP lifecycle + plan execution progress (mandatory)

**Sources:**

- **Outer lifecycle:** `sangfor-writing-plans/references/sop-lifecycle-progress.md` — **`[sop]`** on phase changes (**L-Implement** … **L-Artifacts** during this skill).
- **Inner implementation:** `sangfor-writing-plans/references/plan-execution-progress.md` — **`[plan]`** on Task/step completion.

While **`PLAN_EXECUTION`** is active (Task 0 → N+3):

- **One `[plan] …` line** at **end** of each plan step (template in `plan-execution-progress.md`); optional **one** line before commands **>~30s**.
- **One `[sop]` line** when checking **L-Review**, **L-Verify**, **L-Close**, **L-Memory**, **L-Artifacts** (and when entering **L-Implement** at Task 0).
- After **unrelated** user chat: re-read `plan.md`, emit **`[sop↻]`** + **`[plan↻]`** as applicable, continue first unchecked step.
- After **compaction or session resume** with an active lifecycle Todo: perform the same re-anchor before any substantive work. Treat the live Todo plus `plan.md` as the compact state source; resume the first unchecked task automatically unless the user explicitly cancelled or requested a pause.
- No “done/complete” for the **SOP cycle** until **L-Artifacts** + N+2 + N+3 memory gate. Sync lifecycle + inner checkboxes in `plan.md` + platform todos when emitting lines.
- Before final completion wording, re-read `plan.md` from disk and call the platform Todo API one last time to reconcile Track A with Track B. If `plan.md` is checked but the platform todo UI/API remains open, do not claim completion.

## The Process

### Automatic execution default

**Standard coordination:** `**Plan execution authorization:** auto — plan-write gate passed` (or a resolved manual authorization) is standing authorization through Tasks 1…N, Task N+1, and Task N+2; no separate plan review is required.

**Compact coordination:** Writing/saving the eligible compact plan is standing authorization through `Change` → `Verify`; `Verify` runs its exact **Full ship/pre-merge command set**.

**Codex continuation state:** An active platform goal is the primary continuation lease: resume and update it through the lifecycle, and do not complete it before the closeout gates. Its absence never authorizes a pause, final response, or skipped phase; use the required Todo/`plan.md` state to continue. Create or update a platform goal only when the current system/user authority permits that API call—this Skill does not grant that authority.

Before the first implementation edit, if `git branch --show-current` is `main` or `master`, create a unique `dev_`-prefixed branch and continue unless the human explicitly forbade branch creation. Direct implementation on `main`/`master` still requires explicit human consent; branch selection is otherwise not a checkpoint.

Do not stop at batch/task boundaries, before the whole-scope review decision, or before verification merely to ask whether to continue. Progress updates are informational and non-blocking.

Default terminal state is **push-ready**: after plan authorization, autonomously complete implementation, task review, full verification, local commit and closeout receipt. Pause only for an explicit checkpoint/cancel, an outcome-changing decision, missing authority/credential or unapproved external side effect, an unrecoverable environment blocker after bounded self-repair, or the branch-finish **push** closeout menu when the human has not already chosen it — **same for compact and standard coordination** (推送并输出部署清单 / 不推送 / 其他). Do **not** pause only to ask whether to commit after plan authorization.

### Step 1: Load and Review Plan
1. Read plan file; confirm **`Execute with:`** is `sangfor-executing-plans`
2. **Compact coordination:** sync `Assess / Change / Verify` todos; skip Task 0 / standard-profile envelopes; if just authored in-session, proceed to scoped edits without a confirmation ask. **Standard coordination:** Complete **Task 0** in **`## SOP execution envelope`** before any implementation task.
3. Review critically and fix any self-resolvable artifact gap inline, then re-run the applicable gate.
4. Ask the human only when a residual issue is a material decision/authority item or requested checkpoint; do not turn ordinary plan concerns into general review.
5. When the gate passes, proceed to Task 1 (**or** the compact **Execution** section for compact coordination).

### Step 2: Execute Tasks

For each task:
1. Mark as in_progress (TodoWrite)
2. For each plan step: do work → update `plan.md` checkbox → **one `[plan]` line**
3. Follow the plan’s test strategy: `test-first` loads `sangfor-test-driven-development` and records failure-first evidence; `test-required` adds/runs automated tests; `verification-only` runs its exact deterministic evidence. Do not load TDD merely to reclassify a supplied strategy.
4. Pass gate satisfied before next task
5. Run verifications as specified — **focused/task-scoped** while iterating and at ordinary task Pass gates; **full** normally once at envelope N+2 / Verify (or at a task Pass gate only when the plan explicitly requires full). Create the state-bound receipt there; finishing reuses it while valid (`sangfor-verification-before-completion`).
6. **Commit** scoped changes after the task Pass gate (default after plan authorization; see **`sangfor-finishing-a-development-branch`**) unless the human forbade commits
7. Mark TodoWrite complete; **one `[plan]` line** with next task id
8. Continue immediately to the next unlocked task; do not wait for a human `continue` unless the human explicitly requested per-task checkpoints

### Step 3: Complete Development

After all **implementation** tasks complete and verified, execute closing tasks **N+1…N+3** from the plan envelope (code review → verification → finish branch + memory) — do not skip because “implementation is done”:

- **Task N+1:** classify whether the optional whole-scope review is warranted. If no residual cross-task risk or interacting high-risk slices remain, record `not warranted` and continue immediately. If warranted, use **sangfor-requesting-code-review** with **`REPORT_MODE: minimal`**; do not ask permission merely to start the review.
- **Task N+2:** **sangfor-verification-before-completion** — run plan **`## Verification (pre-merge)`** when present, else full project commands; enforce the entire-set/subset ban and record the state-bound full-verify receipt
- **Task N+3:** For a first closeout choice or invalid closeout receipt, load `sangfor-finishing-a-development-branch`; an unchanged authorized push retry uses its recorded fast path without reloading it.
- Follow the closeout contract to validate/reuse the N+2 receipt (rerun full only if invalid). **In this same turn, enter `sangfor-finishing-a-development-branch` and present its exact three-option closeout menu when no structured current-cycle choice exists.** This is an active next-step reminder, not a request for the user to send another “continue” message. Execute an already-authorized **structured current-cycle closeout choice** only when one exists; plan execution authorization and deployment-handoff requirements do not authorize a closeout action or suppress the menu.
- **Final reconcile:** After N+3 and memory capture/skip, re-read `plan.md`, update platform todos to reflect L-Artifacts + N+2/N+3, then emit the final `[sop] L-Artifacts` / completion response.

**Fail-closed final-response gate:** Do not emit a final completion response merely because implementation or verification passed. Before any final response, prove all of the following in the current cycle: N+1 review decision recorded, N+2 state-bound full-verify receipt valid, N+3 finishing entered, the exact three-option closeout menu presented or a structured current-cycle choice recorded, and the memory gate plus final artifact/Todo reconcile recorded. If any item is missing, continue the lifecycle or report the specific blocking gate; never silently stop at “implemented” or “verified”.

**Visible deployment receipt:** When the cycle produces a commit, push, PR/MR, service change, or deployment decision, the final user-facing delivery response MUST contain a top-level `部署清单` with branch, services, and scripts. Repeat it even if the same inventory was shown before a shell command; commentary can be collapsed. If none apply, state `无需部署变更` in that section.

## When to Stop and Ask for Help

**STOP executing immediately when:**
- Hit an unrecoverable blocker after bounded self-repair (for example, a missing dependency or repeatedly failing verification)
- Plan has critical gaps preventing starting
- Verification fails repeatedly
- Integration scope requires runtime evidence but only compile/unit signals are available
- A material scope/design choice has multiple valid outcomes and the confirmed artifacts do not select one
- A credential, permission, destructive action, or external side effect needs authority not already granted

First resolve ordinary context gaps from the confirmed plan/design, repository, and existing user instructions. “Instruction unclear” is a stop condition only when this evidence cannot resolve it **and** the missing answer would materially change the outcome or requires new authority; do not turn routine progress, task transitions, review entry, or verification entry into questions.

## When to Revisit Earlier Steps

**Return to Review (Step 1) when:**
- Partner updates the plan based on your feedback
- Fundamental approach needs rethinking

**Don't force through blockers** - stop and ask.

## Remember
- **Progress:** one `[plan]` line per step end — `plan-execution-progress.md`; `[plan↻]` after side chat
- **First:** load skill from header **`Execute with:`**; complete envelope **Task 0** before code
- **Per task:** implementation steps first, then **Pass gate** — do not advance with open gate items
- Follow plan steps exactly — including closing tasks N+1…N+3
- Don't skip verifications
- Reference skills when plan says to
- Stop when blocked; add logs/evidence before guessing (`../references/evidence-and-verification-tiers.md` §1)
- Don't run full project verification after every micro-edit — focused checks first, full at gates
- **Terminal hygiene:** no default background/long-running shells — stop jobs you started (`../references/terminal-background-hygiene.md`)
- Never start implementation on main/master branch without explicit user consent
- Do not mark integration tasks complete without runtime evidence (health, logs, persistence/result)

## Optional V0 Coding Loop (Non-Gating)

This lane uses an add-on package, not inline templates.

- **Dynamic load trigger:** when user requests v0 migration style, or execution progress is noisy and needs a stricter per-step evidence loop.
- **Load skill:** `sangfor-v0-supplemental-kit`
- **Scope:** coding supplement (`Intent`, `Signal`, `Change`, `Evidence`, `Sync`)
- **Contract:** when loaded, satisfy the add-on Output Contract.
- **Hard rule:** this add-on is non-gating and cannot override blockers, stop conditions, TDD, or required skills.

## Integration

**Conditional workflow skills:**
- **sangfor-using-git-worktrees** — load only for user-requested isolation, dirty unrelated state, or documented isolation risk
- **sangfor-writing-plans** — source of the plan this skill executes; do not reload merely because execution continues
- **sangfor-finishing-a-development-branch** — load for first closeout or an invalid closeout receipt, not an unchanged push retry
