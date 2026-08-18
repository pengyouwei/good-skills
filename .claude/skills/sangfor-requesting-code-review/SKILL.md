---
name: sangfor-requesting-code-review
description: Use for risk-triggered independent review, interacting high-risk whole-scope review, or an explicit GitLab/GitHub MR walkthrough; not for every completed task
---

# Requesting Code Review

Dispatch a sangfor-code-reviewer subagent for high-risk SOP work, the single optional whole-scope final gate, or an explicit standalone review. Default SOP tasks rely on the implementer's combined self-review and do not dispatch an independent reviewer.

**Core principle:** Self-review by default; independent combined review when risk warrants it; whole-scope final review at most once.

**Review isolation gate:** When an independent review is triggered, use a fresh reviewer with only the artifacts needed to judge the work: requirements/spec or plan excerpt, BASE/HEAD, diff/stat, relevant files, test evidence, and explicit scope. This isolation requirement does not turn independent review into the default task gate.

**Delegated ownership:** A delegated worker owns its high-risk reviewer in its own task tree, fixes Critical/Important findings, and returns the closed result in its terminal receipt. The controller does not interrupt that ownership to dispatch or adjudicate the local review; it owns only the optional later whole-scope review.

## Multi-perspective plan review

**Mandatory at `plan.md`:** thresholds by **`Work type`** — **`sangfor-writing-skills/references/plan-review-perspectives-hub.md`**. Cues: **`references/plan-review-perspectives.md`**.

## Scope and boundaries

- **You need a clear review scope** — at least a commit range (BASE/HEAD) or an explicit file list. If the human has not given that, get it before "reviewing." Do not output a full review verdict on undefined scope.
- **Merge / release / "are we done?"** questions are **readiness and verification** work, not a substitute for code review: use **sangfor-verification-before-completion** and **sangfor-finishing-a-development-branch** (or your platform’s merge checklist) in addition to or instead of a diff review, as appropriate.
- **Review structure:** follow **`code-reviewer.md`**. Set **`REPORT_MODE`** when dispatching (see table below). Gate tiers **`Critical` / `Important` / `Minor`** are unchanged in both modes.
- **Gate compatibility:** Pass gates key off **Critical** and **Important** only. Extended sections (risk register, evidence, coverage) appear only in **`full`** mode.
- **Context boundary:** Reviewer context may include review artifacts, but not implementation chat, private chain-of-thought, prior failed attempts, or the implementer's self-justification beyond a short claims summary that the reviewer is instructed not to trust.

| `REPORT_MODE` | When | Output |
|---------------|------|--------|
| **minimal** | **In-SOP** — high-risk combined review or the single Task N+1/final whole-scope review | Issues + `Ready to merge?` |
| **full** | **Standalone** — before merge/push, branch vs main, PR/MR walkthrough (human) | Risk register + risk list + Coupled scope + coverage |

**Term — Standalone:** Load **`sangfor-requesting-code-review`** directly without the `plan.md` SOP execution envelope (Task 0…N+3). Same meaning as *ad-hoc* in older notes.

**In-SOP does not use `full`.** SOP merge readiness = minimal review(s) + **sangfor-verification-before-completion** + **sangfor-finishing-a-development-branch**.

**No duplicate pre-merge review:** When Task N+1 already recorded `not warranted` or completed the whole-scope review, N+3 merge/push readiness MUST NOT trigger a new standalone `full` review unless the human explicitly asks for a walkthrough. Continue to verification/finishing without pausing for review permission.

## When to Request Review

**In-SOP (always `minimal`):**
- One combined review for a task with a recorded high-risk trigger
- At most one whole-scope review: plan-envelope Task N+1 and "final pass" are the same gate
- Precise re-review of affected findings/dimensions after a fix

**Standalone (always `full` — default when using this skill directly):**
- **Before merge** (branch vs main / target branch)
- **Before push** (walkthrough of commits about to be pushed)
- PR / branch walkthrough, incident retrospective, explicit "code walkthrough" request
- **GitLab MR URL** (open or merged) — **`references/gitlab-mr-walkthrough.md`** (temp worktree + `git diff` + saved report + closeout)

**Optional (not in-SOP, gate-only quick scan — `minimal`):**
- Stuck and need a second opinion, pre-refactor baseline, post-bugfix quick scan

## How to Request

**1. Get git SHAs:**

```bash
# In-SOP Task N+1 — whole implementation on branch
BASE_SHA=$(git merge-base HEAD origin/main)   # or task-0 base from envelope
HEAD_SHA=$(git rev-parse HEAD)

# In-SOP high-risk task slice (subagent-driven — via code-quality-reviewer-prompt.md)
# BASE_SHA=<commit before task>  HEAD_SHA=$(git rev-parse HEAD)

# Standalone — before merge / push (full)
BASE_SHA=$(git merge-base HEAD origin/main)
HEAD_SHA=$(git rev-parse HEAD)
# Before push: HEAD_SHA still HEAD; BASE may be origin/current branch or last pushed commit
# REPORT_MODE: full
```

**2. Dispatch code-reviewer subagent:**

Use Task tool with sangfor-code-reviewer type, fill template at `code-reviewer.md`.

Dispatch a fresh isolated reviewer. Codex uses `fork_turns="none"`; platforms with a `fork_context` option set `fork_context=false` unless the tool itself guarantees clean context. No parent conversation is inherited. If no isolated reviewer mechanism exists, state that limitation and treat any same-context review as a self-check, not as the required review gate.

**Model cost gate:** same as `sangfor-dispatching-parallel-agents` — reviewer defaults to parent/`inherit`; any different model needs explicit user authorization; one authorization covers the rest of the parent session.

| Context | `REPORT_MODE` | Who dispatches |
|---------|---------------|----------------|
| In-SOP · delegated high-risk task | `minimal` | owning worker via `code-quality-reviewer-prompt.md` |
| In-SOP · inline high-risk task | `minimal` | controller via `code-quality-reviewer-prompt.md` |
| In-SOP · Task N+1 / final (same gate, at most once) | `minimal` | envelope Task N+1 |
| **Standalone** (before merge / push / PR) | **`full`** (default) | **this skill** `sangfor-requesting-code-review` |

**Paste `git diff --stat` and relevant `git diff` hunks** when the subagent cannot read the repo; for large diffs, inject core business files first plus `--stat`.

**Placeholders:**
- `{REPORT_MODE}` — `minimal` in-SOP; **`full` by default when standalone**
- `{WHAT_WAS_IMPLEMENTED}` - What you just built
- `{PLAN_OR_REQUIREMENTS}` - What it should do
- `{BASE_SHA}` - Starting commit
- `{HEAD_SHA}` - Ending commit
- `{DESCRIPTION}` - Brief summary

**3. Act on feedback:**
- Fix Critical issues immediately
- Fix Important issues before proceeding
- Note Minor issues for later
- Re-review only affected findings and dimensions; expand to a full combined re-review only when the fix crosses dimensions
- Push back if reviewer is wrong (with reasoning)

## Language (skill vs user-facing)

- **This skill tree (SKILL.md, references, `code-reviewer.md` contract):** **English** — same as **`use-sangfor-sop`** skill-file rule.
- **Walkthrough chat summary, saved report (headings, tiers, assessment), AskQuestion `title` / `prompt` / option `label`s:** **`references/review-locale.md`** — resolve from user rules → thread language → session locale → `en`. **`full`** reports localize gate tiers and section titles; **`minimal`** keeps English tiers for SOP gate.
- **Report shapes:** **`code-reviewer.md`** — **full** = risk register + risk list + Coupled scope (**`references/coupled-code-walkthrough.md`**); localized strings only in **`references/review-locale.md`**. **minimal** = in-SOP subagent only.

## GitLab MR walkthrough (mandatory when user gives MR link)

**Do not** complete an MR/PR walkthrough from web diff alone. Follow **`references/gitlab-mr-walkthrough.md`** end-to-end (**Accurate MR scope**: **A1** `diff_refs` → **A2** git `merge-request/merge` ref → **C** user SHAs/branch if needed — then **B** materialize; no branch stat guessing; **`glab` optional**):

1. Resolve **`review_language`** per **`references/review-locale.md`**.
2. Clone or worktree under `~/.config/sangfor-sop/worktrees/<project>/mr-<iid>/` (HTTP + Keychain if SSH key expired on itgitlab).
3. Resolve **`BASE_SHA` / `HEAD_SHA` / `target_branch`** per **Accurate MR scope** (**A1→A2→C**); then **B** — `git log` / `git diff` and read **full files** on the change set.
4. **Coupled-code walkthrough** per **`references/coupled-code-walkthrough.md`** (unchanged callers, shards, config consumers).
5. Write **`REPORT_MODE: full`** per **`code-reviewer.md`**; labels from **`review-locale.md`** for resolved `review_language` (include Coupled scope table).
6. **Save report** to `~/.config/sangfor-sop/code-review-reports/<host>/<group>/<project>/MR-<iid>-<slug>.md` (`review_language` in front matter) **before** the chat summary.
7. **AskQuestion** — localized labels; fixed ids `fix_now` | `finish` | `keep_worktree` per **`review-locale.md`**.

## Example

```
[Just completed Task 2: Add verification function]

You: Let me request code review before proceeding.

BASE_SHA=$(git log --oneline | grep "Task 1" | head -1 | awk '{print $1}')
HEAD_SHA=$(git rev-parse HEAD)

[Dispatch via code-quality-reviewer-prompt.md — REPORT_MODE: minimal]
  WHAT_WAS_IMPLEMENTED: Verification and repair functions for conversation index
  PLAN_OR_REQUIREMENTS: Task 2 from …/plan.md (path from session; see artifact-model)
  BASE_SHA: a7981ec
  HEAD_SHA: 3df7661
  DESCRIPTION: Added verifyIndex() and repairIndex() with 4 issue types

[Subagent returns]:
  Strengths: Clean architecture, real tests
  Issues:
    Important: Missing progress indicators
    Minor: Magic number (100) for reporting interval
  Assessment: Ready to proceed

You: [Fix progress indicators]
[Continue to Task 3]
```

## Integration with Workflows

**Subagent-Driven Development / Executing Plans (in-SOP):**
- High-risk task review and the single Task N+1/final gate: **`REPORT_MODE: minimal`**

**Standalone `sangfor-requesting-code-review` (outside plan envelope):**
- Before merge, before push, branch vs main, PR walkthrough: **`REPORT_MODE: full`** (default; no extra user phrase required)

## Red Flags

**Never:**
- Skip the default implementer combined self-review, or skip an independent review after a recorded high-risk trigger
- Ignore Critical issues
- Proceed with unfixed Important issues
- Use **`full`** inside the SOP plan envelope (not required for gate)
- Argue with valid technical feedback

**If reviewer wrong:**
- Push back with technical reasoning
- Show code/tests that prove it works
- Request clarification

See template at: sangfor-requesting-code-review/code-reviewer.md
