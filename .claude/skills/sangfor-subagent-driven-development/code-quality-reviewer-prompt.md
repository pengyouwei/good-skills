# High-Risk Combined Reviewer Prompt Template

Use this template only when a task records a high-risk trigger or for the single whole-scope Task N+1/final review.

**Purpose:** Independently verify both spec compliance and code quality in one pass.

**Do not dispatch for default-risk tasks.** Their implementer combined self-review is the gate.

**Ownership:** During delegated implementation, the implementer dispatches this reviewer in its own task tree, fixes Critical/Important findings, rechecks affected dimensions, and includes the closed review in its terminal receipt. The controller dispatches only the later optional whole-scope review.

**Context isolation:** Dispatch a fresh reviewer with no inherited implementation conversation: Codex `fork_turns="none"`, or `fork_context=false` where supported. Provide the review package plus repository access, requirements, diff range, and test evidence. Named files are entry points; the reviewer follows requirement and dependency impact closure. Do not reuse the implementer subagent.

```
Task tool (sangfor-code-reviewer):
  Use template at sangfor-requesting-code-review/code-reviewer.md

  REPORT_MODE: minimal
  WHAT_WAS_IMPLEMENTED: [from implementer's report]
  PLAN_OR_REQUIREMENTS: Task N from [plan-file]
  BASE_SHA: [commit before task]
  HEAD_SHA: [current commit]
  DESCRIPTION: [task summary]
  REVIEW_SCOPE: combined | precise-recheck
  FINDINGS_TO_RECHECK: [required only for precise-recheck]
```

**The combined reviewer checks:**
- Does the implementation satisfy every in-scope requirement without extra behavior?
- Do tests and diff evidence support the implementer's claims?
- Does each file have one clear responsibility with a well-defined interface?
- Are units decomposed so they can be understood and tested independently?
- Is the implementation following the file structure from the plan?
- Did this implementation create new files that are already large, or significantly grow existing files? (Don't flag pre-existing file sizes — focus on what this change contributed.)

For `precise-recheck`, inspect only the named findings and affected dimensions unless the fix crosses boundaries; then state why a full combined review is necessary.

**Report mode:** `minimal` (**in-SOP only** — high-risk task or the single Task N+1/final gate). **Standalone** `sangfor-requesting-code-review` uses **`full`**; do not route through this prompt.

**Code reviewer returns (minimal):** optional Strengths, Issues (**Critical/Important/Minor**), Assessment (**Ready to merge?** + Reasoning). **Pass gate:** no open **Critical** or **Important** (per `plan-execution-envelope`).
