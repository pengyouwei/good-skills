---
name: sangfor-verification-before-completion
description: Use when completion or closeout lacks a valid state-bound full-verify receipt, or current delivery state invalidated one; not merely because an unchanged authorized push is retried
---

# Verification Before Completion

## Overview

Claiming work is complete without verification is dishonesty, not efficiency.

**Core principle:** Evidence before claims, always.

**Verification tiers:** During fix/debug iteration use **focused** checks; **full** verification is required before completion/merge claims — **`../references/evidence-and-verification-tiers.md`** §2.

**Violating the letter of this rule is violating the spirit of this rule.**

## Multi-perspective plan review

**Mandatory at `plan.md`:** thresholds by **`Work type`** — **`sangfor-writing-skills/references/plan-review-perspectives-hub.md`**. Cues: **`references/plan-review-perspectives.md`**.

## The Iron Law

```
NO COMPLETION CLAIMS WITHOUT VALID VERIFICATION EVIDENCE FOR THE CURRENT DELIVERY STATE
```

If you have neither run the verification command for the current delivery state nor validated a complete receipt bound to that state, you cannot claim it passes.

## Observable full-verify gate (closeout / done)

**Problem this fixes:** Agents claim done / mark Verify or N+2 complete / present closeout / push after **focused-only** evidence, or after a **subset** of the plan’s full commands, or after checking a Todo that *names* a command without running it. Speech, checkboxes, and “run the rest later” are **not** full-tier evidence.

**Hard rule (before any of: completion/AC-met/done wording, Verify or Task N+2 complete, closeout menu, finish commit, `git push`, PR/MR):**

```
NO FULL-TIER CLAIM OR CLOSEOUT WITHOUT A VALID FULL-VERIFY RECEIPT FOR THE CURRENT DELIVERY STATE
```

**Full command set (authority order):**

1. Plan **`## Verification (pre-merge)`** when present  
2. Else compact coordination plan **`## Verify` → `Full ship/pre-merge command set`** listed commands
3. Else that repo’s normal pre-merge / ship suite  

**Impact-scope resolution (before commands are finalized):**

1. Resolve the authoritative diff baseline and include added, modified, deleted, renamed, tracked, and relevant untracked delivery files.
2. Use repository/CI ownership and dependency/build metadata to map changed files to direct modules, then compute the **reverse dependency transitive closure** through dependent modules to deployable service roots.
3. Record one auditable `impact-scope`: `baseline`, changed-file fingerprint, `direct-modules`, `transitive-modules`, `affected-services`, applicable shared/global gates, excluded services with proof, fallback state, and exact commands.
4. Run the complete ship/pre-merge gates for that resolved closure. A service proven outside the closure SHOULD be skipped; no affected deployable service never means “no verification” when module or global gates apply.
5. **Fail closed to `full-repo`** when a file is unmapped or ambiguously owned; the dependency/build graph is missing, stale, or cannot represent dynamic/generated coupling; the baseline is unavailable; or a repository global-trigger rule applies. If the **authoritative whole-repo** ship command has no supported affected mode, run it unchanged rather than inventing a subset.

Prefer a repository/CI-owned affected command when available. File-name guesses, direct-import-only scans, extension allowlists, and an agent-invented service list are not impact evidence.

Run **every** command in that full ship/pre-merge set against the candidate delivery state; read exit codes. Do **not** substitute a narrower check for a wider one listed in the set. A successful run creates a **full-verify receipt**. Later closeout steps reuse that receipt only while it still identifies the current delivery state and verification context.

Run the full set **once per candidate delivery state**. Turn changes, progress messages, task handoffs, and receipt validation do not justify another run. Prefer aligning design/plan evidence before this run so closeout needs no artifact edit.

**Correction invalidation:** Invalidate the receipt immediately when a user correction or new fact exposes an omitted sibling surface, mistaken source-of-truth contract, invented model/API/permission concept, narrowed technical surface, or reduced verification set. Update the engineering envelope and rerun the full set on the corrected delivery state; targeted checks from the mistaken contract cannot be reused.

| Step | Required |
|------|----------|
| 1 | Identify the full command set (authority order above) |
| 2 | Run the **whole** set against one identified candidate state; confirm each exit 0 |
| 3 | Record the receipt fields below and bind them to that state |
| 4 | At each later closeout action, validate the receipt; rerun full only when it is missing or invalid |
| 5 | Only then mark verify todos complete, claim done, commit-for-finish, or push |

**Subset ban (normative):** Impact resolution may remove services proven outside the closure; after resolution, a command that covers only part of the resolved ship path does **not** satisfy full when its set still requires additional steps. Examples of illegal substitution: unit/contract tests alone; browser/E2E alone; linter/IDE diagnostics alone; typecheck alone when the set also requires package/bundler build; one affected package’s tests when the resolved plan lists additional affected modules/services or global gates.

### Full-verify receipt — canonical contract

Record all of:

```text
full-verify-receipt: valid
impact-scope: <complete resolution record above, or full-repo fallback plus reason>
commands: <entire authoritative full command set>
result: <each command exit 0>
verified-state: <commit/tree id, or deterministic candidate-state fingerprint>
verification-context: <environment target plus relevant command/config/lockfile identity>
recorded-at: <timestamp>
```

The receipt includes `impact-scope`; it is incomplete without the range decision or fallback reason. For Git work, prefer a commit/tree identity. When verification runs before the finish commit, identify the exact candidate tree; after committing, the receipt may bind to `HEAD` only when the committed tree equals that candidate and the worktree is clean. If a commit hook rewrites delivery content, the pre-commit receipt does not bind and full verification must run again.

**Evidence-only artifact reconciliation:** A later artifact edit may supplement—never replace—the receipt only when every condition holds:

1. The delta changes only plan status, verification evidence, or audit metadata in paths already classified as non-shipping artifacts.
2. `requirements/AC`, `impact-scope`, production source, tests, configuration, lockfiles, generated artifacts, the authoritative command set, and deployment target are unchanged.
3. The delta does not alter implementation instructions, test strategy, thresholds, exclusions, acceptance meaning, or a previously reported result.
4. Exact artifact lint/link/content checks pass.
5. Append `artifact-supplement: valid`, the artifact paths, delta fingerprint, checks/results, and timestamp to the receipt.

This path is fail closed: if any condition is false or cannot be proven, the receipt is invalid and the full set runs against the new state. A label such as “docs only” is not evidence.

**Receipt validation before closeout / push / PR:**

1. Confirm the current delivery projection equals `verified-state` (or the committed delivery projection equals the recorded candidate fingerprint). An overall tree difference is allowed only when an evidence-only artifact reconciliation supplement above is valid.
2. Confirm the delivery worktree has no new tracked or untracked delivery changes; any artifact-only delta exactly matches its recorded artifact fingerprint.
3. Confirm the diff baseline, changed-file fingerprint, ownership/dependency/build graph, authoritative command set, relevant test/build configuration, and dependency lockfiles are unchanged.
4. Confirm the environment target is unchanged and no plan-declared volatile-environment revalidation condition has fired.
5. Confirm no amend, rebase, conflict resolution, checkout, generated-file rewrite, or hook mutation changed the verified state.

If every check passes, the receipt remains fresh even in a later conversation turn: run only these inexpensive validation checks and **do not rerun the full command set merely because the user selected push later**. If any check is false or cannot be established, mark the receipt invalid and run the entire full command set once against the new state.

Project CI and repository-owned pre-push hooks remain independent gates. A SOP receipt neither disables nor bypasses them.

**What counts as full evidence**

- Shell output for the **entire** full command set, each **exit 0**, plus the complete receipt bound to the current state
- Or a previously recorded receipt that passes every validation check above
- Optional Status line: `full-verify-receipt: valid — <verified-state> — <commands>`

**What does NOT count**

- Any proper **subset** of the full set (see subset ban)
- Asking the user to run remaining full commands after claiming done / pushing
- Prior-turn or other-session greens with no valid state-bound receipt; plan checkbox / Todo complete without matching evidence
- Marking a Todo or plan line **completed** when its named command is absent from the receipt's successful full command set

**Todo / checkbox name binding:** if a Todo or plan line names a command, that **exact or equivalent** command MUST appear with exit 0 in the receipt's full command set before the item may be marked completed. Creating the receipt requires observable Shell output; later receipt validation does not rerun the named command unless the receipt is invalid.

**Examples (illustrative only — not the rule):** FE ship path lists `npm run build:<env>` → typecheck-only is a subset fail; Todo text says `go build ./...` → must run it, not only `go test` for that package; deferring “please re-run CI build” after done = fail.

**Per-slice test strategy:** `test-first` supplies failure-first evidence; `test-required` supplies automated test output; `verification-only` supplies its deterministic command/readback/visual/static evidence. No strategy waives the project’s applicable full ship checks.

**Coverage policy:** Every changed production file has fresh, file-scoped evidence proving **100%** of the applicable repository/CI coverage metric. This hard final gate is independent of test order: `test-first` requires RED when failure-first adds material assurance; `test-required` may implement an explicit contract before adding/running tests; `verification-only` proves no new product semantics with deterministic evidence. Coverage does not replace runtime, integration, deploy, or cross-service evidence.

**Change-to-evidence mapping:** Before creating a full-verify receipt, the plan MUST map every changed REQ/AC to named evidence. A cross-service, configuration, identity, permission, runtime, or deployment path MUST map to an E2E or integration scenario that exercises the boundary. If an E2E is genuinely inapplicable, record the reason and the deterministic substitute; silence, a generic smoke test, or an unrelated E2E does not close the changed path. E2E/integration evidence complements, never replaces, the full command set and file-scoped evidence.

## The Gate Function

```
BEFORE claiming any status or expressing satisfaction:

1. IDENTIFY: What command proves this claim?
2. TIER: Is this a completion/merge/AC claim?
   - YES → require a valid receipt for the current delivery state; create it with FULL verification when absent/invalid
   - NO (mid-investigation / single hypothesis) → FOCUSED only; do not imply "done"
3. RUN OR VALIDATE: Execute the command for that tier, or validate the current full-verify receipt when the full tier already ran for this exact state
4. READ: Full command output when creating a receipt, or every state/context check when validating one; check exit codes and failures
5. VERIFY: Does output confirm the claim?
   - If NO: State actual status with evidence
   - If YES: State claim WITH evidence
6. SOP TODO RECONCILE: If this is a standard coordination cycle, re-read `plan.md` and call the platform Todo API so live todos match lifecycle + inner checkboxes, including L-Artifacts and N+2/N+3
7. DEPLOYMENT HANDOFF: If about to `git commit`, `git push`, or create PR/MR — output concise **分支 + 服务清单 + 脚本清单** per **`../references/deployment-handoff-checklist.md`** (explicit “无需变更” when none); checklist **in the reply before** any push Shell; for push/PR, 「直接推」does not waive the checklist. Repeat the same inventory under a visible `部署清单` heading in the final delivery response so collapsed commentary cannot hide it.
8. ONLY THEN: Make the claim (completion claims need a valid FULL receipt)

Skip any step = lying, not verifying
```

**Focused vs full:** See **`../references/evidence-and-verification-tiers.md`**. Running full suite after every small edit during debugging is discouraged; skipping full suite before "fixed" / "complete" / PR is forbidden.

## Common Failures

| Claim | Requires | Not Sufficient |
|-------|----------|----------------|
| Tests pass | Test command output: 0 failures | Previous run, "should pass" |
| Plan-delta coverage and evidence | Fresh scoped report shows **100%** for every changed production file, with §A’s selected test strategy recorded independently | Package aggregate alone; stale output; coverage without required runtime/integration evidence |
| Business logic unchanged for green | Diff review: no semantic production change unless defect/spec/refactor row in plan §A′ | Changed product code because test failed but spec unchanged |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Build succeeds | Build command: exit 0 | Linter passing, logs look good |
| Closeout / Verify / push ready | **Observable full-verify gate:** entire full command set exit 0 bound to the current state, or a receipt that passes state/context validation | Proper subset; stale/unbound logs; conversation turn alone as freshness proof |
| Bug fixed | Focused repro/regression green, then **full** tier once; symptom + log evidence cited | Code changed, assumed fixed; only focused run |
| Mid-fix iteration | Focused targeted test/command | Full CI after every edit |
| Regression test works | Red-green cycle verified | Test passes once |
| Agent completed | VCS diff shows changes | Agent reports "success" |
| Requirements met | Line-by-line checklist | Tests passing |
| Integration works | Health + execution logs + persistence/result evidence | Single signal (only health, only logs, or only DB) |
| Ingest / sync “row gap” | Ingest SUM + upsert/delete accounting **and** SQL `COUNT`/`COUNT(DISTINCT key)` per `references/ingest-sync-operational-metrics.md` | Equating upstream row count to `COUNT(*)` without spec |
| Integration tests “skipped” | Command includes build **tags** when required; distinguish **not compiled** vs `t.Skipf` | “CI skips integration” without tag/infra breakdown |
| Spec/docs current | `design.md` REQ/AC + `plan.md` Addendum match code/config | Code merged with obsolete plan numbers or wrong ops guidance |
| SOP platform progress current | Platform Todo API/UI matches `plan.md` lifecycle + inner checkboxes after final reconcile | Checked `plan.md` only; stale live Todo UI |
| Deploy handoff shown | User saw **分支 + 服务清单 + 脚本清单** (or explicit none) before commit/push/PR | Commit/push with no deploy inventory |

## Red Flags - STOP

- Using "should", "probably", "seems to"
- Expressing satisfaction before verification ("Great!", "Perfect!", "Done!", etc.)
- About to commit/push/PR without verification
- About to commit/push/PR without deployment handoff checklist
- Trusting agent success reports
- Relying on focused-only verification **for completion claims** (focused checks are valid only mid-investigation/iteration)
- Completing Verify / N+2 / closeout / push without a valid state-bound **full-verify receipt**
- Claiming integration success from a single signal
- Plan checkboxes are complete but platform Todo UI/API still shows open work
- Thinking "just this once"
- Tired and wanting work over
- **ANY wording implying success without having run verification**

## Rationalization Prevention

| Excuse | Reality |
|--------|---------|
| "Should work now" | RUN the verification |
| "I'm confident" | Confidence ≠ evidence |
| "Just this once" | No exceptions |
| "Linter passed" | Linter ≠ compiler |
| "Focused checks passed — done" | Focused ≠ full. Need a receipt created by the entire plan/project full set |
| "Push is in a new turn, so rerun everything" | Turn boundaries do not invalidate evidence; validate the receipt's state/context and rerun only if invalid |
| "One step of the suite passed — rest optional" | Subset ban: run every command in the full set; do not defer remainder to the user after claiming done |
| "Todo names the command so we're covered" | Checkbox/Todo text ≠ Shell evidence; run the named command |
| "Agent said success" | Verify independently |
| "I'm tired" | Exhaustion ≠ excuse |
| "Partial check is enough" | Focused ≠ enough for **done**; focused checks are enough between hypothesis tries |
| "Full CI every edit is safer" | Slows root-cause work; use focused checks until the fix is proven, then full once |
| "Different words so rule doesn't apply" | Spirit over letter |

## Key Patterns

**Tests:**
```
✅ [Run test command] [See: 34/34 pass] "All tests pass"
❌ "Should pass now" / "Looks correct"
```

**Regression tests (TDD Red-Green):**
```
✅ Write → Run (pass) → Revert fix → Run (MUST FAIL) → Restore → Run (pass)
❌ "I've written a regression test" (without red-green verification)
```

**Build / full suite:**
```
✅ [Run entire full command set] [See: each exit 0] [Record state-bound receipt] "Full verify passes"
✅ [Later push] [Receipt state/context validation passes] "Reuse receipt; no duplicate full run"
❌ "Linter / one unit package passed" (subset of full set)
❌ "Ran step A; user can run step B later" after claiming done
```

**Requirements:**
```
✅ Re-read plan → Create checklist → Verify each → Report gaps or completion
❌ "Tests pass, phase complete"
```

**Agent delegation:**
```
✅ Agent reports success → Check VCS diff → Verify changes → Report actual state
❌ Trust agent report
```

**Runtime integration:**
```
✅ health/entrypoint + execution logs + persistence/result checks all confirm
❌ "service is up so it's done" / "logs show consume so it's done"
```

## Why This Matters

From 24 failure memories:
- your human partner said "I don't believe you" - trust broken
- Undefined functions shipped - would crash
- Missing requirements shipped - incomplete features
- Time wasted on false completion → redirect → rework
- Violates: "Honesty is a core value. If you lie, you'll be replaced."

## When To Apply

**ALWAYS before:**
- ANY variation of success/completion claims
- ANY positive statement about work state
- Committing, PR creation, task completion
- `git push` or version-control handoff to remote (validate an existing receipt first; rerun full only if invalid)
- Final branch-finish messaging without invoking `sangfor-memory` for this SOP cycle (**capture-or-skip** not completed)

**Rule applies to:**
- Exact phrases
- Paraphrases and synonyms
- Implications of success
- ANY communication suggesting completion/correctness

## The Bottom Line

**No shortcuts for completion claims** — those need **full** tier evidence.

During investigation: **evidence first** (logs), **focused** verify per change. Before merge/done: **full** verify once the focused path is green.

Run the command for the right tier. Read the output. **Terminate** any background shell used for that verify — **`../references/terminal-background-hygiene.md`**. THEN claim the result.

For SOP cycles, invoke `sangfor-memory` and complete **capture-or-skip** before final completion language.

This is non-negotiable.
