---
name: sangfor-finishing-a-development-branch
description: Use when verified implementation first needs a branch closeout choice or its closeout receipt is invalid; not for an unchanged authorized push retry after a network or remote failure
---

# Finishing a Development Branch

## Overview

Guide completion of development work by verifying, committing by default, then presenting push options.

**Core principle:** Validate or create one state-bound full-verify receipt → Auto-commit (default) → Present push options → Execute choice → Clean up.

**Announce at start:** "I'm using the finishing-a-development-branch skill to complete this work."

## Multi-perspective plan review

**Mandatory at `plan.md`:** thresholds by **`Work type`** — **`sangfor-writing-skills/references/plan-review-perspectives-hub.md`**. Cues: **`references/plan-review-perspectives.md`**.

## Default: local commit after plan authorization

Once plan execution authorization is recorded — including compact-coordination **Auto-execute after write**, standard-profile **`auto — plan-write gate passed`**, or a resolved manual authorization — **local `git commit` is the default**. Do not ask whether to commit as the primary closeout question.

**Apply during the cycle, not only at finish:**

- After each Task / batch that passes its verification gate, commit scoped changes (phased commits) unless the human explicitly forbade commits for this thread.
- At finish: if the worktree still has uncommitted changes for this cycle, commit them **before** presenting the push menu.

**Exceptions (do not auto-commit):**

- Human said 先别提交 / 不要 commit / keep without committing (or Option 3 follow-up that keeps uncommitted)
- Nothing to commit (clean worktree)
- Commit would include secrets / disallowed files — stop and ask
- Hooks fail — fix or report; do not `--no-verify` unless explicitly requested

**Never default:** auto-push, auto-PR, force-push.

## The Process

### Step 1: Validate or create the full-verify receipt

**Doc–implementation gate:** If this cycle changed behavior, confirm `design.md` / `plan.md` on the locked path match what shipped (including plan Addendum after code-first work). Ingest/sync: see **`../references/ingest-sync-operational-metrics.md`** §5.

**Before committing or presenting options**, satisfy **`sangfor-verification-before-completion`**:

- If Task N+2 / Verify already produced a full-verify receipt, validate its delivery state, `impact-scope`, and verification context. Reuse it when valid; do **not** rerun full merely because finishing starts or the conversation turn changed.
- If the receipt is absent, incomplete, or invalid, run the **entire** plan/project full command set once and record a new receipt. Do **not** substitute a subset.
- Treat the receipt as invalid when its diff baseline, changed-file fingerprint, ownership/dependency/build graph, affected services/global gates, or fallback reason no longer matches the candidate delivery state.
- An overall tree difference is reusable only through the canonical `evidence-only artifact reconciliation` supplement in `sangfor-verification-before-completion`; validate every condition and artifact fingerprint there instead of treating “docs only” as sufficient.

```bash
# Prefer exact commands from plan ## Verification (pre-merge) / compact-coordination ## Verify → Full ship/pre-merge command set.
# Examples only — use what the plan/repo lists:
#   <test suite> && <package or module build>
#   go test ./... && go build ./...
```

**If receipt validation fails and the required full rerun fails:**
```
Full verification failing. Must fix before completing:

[Show failures]

Cannot proceed with closeout menu, finish commit, or push until full-tier commands exit 0.
```

Stop. Don't proceed to Step 2.

**If the receipt is valid or the full rerun passes:** Continue to Step 2. Record `full-verify-receipt: valid — <verified-state> — <commands>`.

### Step 2: Resolve current branch

**Before auto-commit or presenting the menu**, run in the repo root and use the **stdout of this command only** as `<current-branch>`:

```bash
git branch --show-current
```

**Forbidden:** guessing `main` / `master` / any default base name; copying the integration-base branch into the menu; using chat memory or a prior session branch without re-running the command in this turn.

Optional (Option 3 follow-ups only — **not** the menu label):

```bash
git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null
```

Do not switch branches before the human chooses a push/other action that requires it (or specifies another branch).

### Step 3: Auto-commit (default)

Unless an **Exceptions** bullet above applies:

1. Ensure you are on `<current-branch>` (or the branch the human already named for this closeout).
2. Stage and create the commit per the repo’s committing rules (never skip hooks unless explicitly requested).
3. Bind the receipt to the resulting `HEAD` when its delivery projection equals the verified candidate and the worktree is clean; an overall tree difference additionally requires the valid artifact supplement from Step 1. If hooks or other actions changed delivery content, invalidate the receipt and return to Step 1.
4. Do **not** push in this step.
5. If already clean after phased commits, skip creating an empty commit and keep the existing valid receipt binding.

Then continue to Step 4.

### Step 4: Present push options

If the human already supplied a **structured closeout choice in the current cycle** (`1`, `2`, or `3`, with any named branch/action attached), do not present the options again; execute that authorized choice after verification (and after Step 3 when commit still applies). A plan execution authorization, `Auto-execute after write`, a generic “push” mention, or a deployment-handoff requirement is **not** a closeout choice. If the choice is not structured and current-cycle, treat it as unresolved and **present the menu in this same turn as the active next-step reminder**; do not wait for a later user message merely to display it.

**Compact and standard coordination:** When the closeout choice is unresolved, present the same three options below — including for **`SOP coordination profile: compact`**. Do **not** silently default to push or to keep an uncommitted worktree when commits are allowed.

Present **exactly these 3 options** (substitute the real branch name for `<current-branch>`):

```
实现完成（本地已提交）。接下来怎么处理？

1. 推送并输出部署清单（当前分支 <current-branch>，需要指定分支请说明）
2. 不推送（仅本地，当前分支 <current-branch>）
3. 其他

请选序号（或直接说明分支名 / 具体动作）。
```

**Don't add long explanation** — keep the menu concise. If the human names a different branch with 1, push that branch only when they explicitly asked for it (commit there first if needed).

**Option 1 is a bundled action:** choosing `1` /「推送」/「推送并输出部署清单」means **both** simplified deployment handoff **and** push — never push alone.

**Reminder boundary:** Automatically presenting this menu is required after a valid verify/closeout state. It only asks the human to choose the next action; it never selects an option, authorizes push/PR, or replaces the closeout-choice gate.

**Closeout state order:** `full-verify-receipt: valid` → `branch resolved` → `local commit complete` → `closeout menu presented or structured choice recorded` → `closeout choice resolved` → `closeout-receipt recorded` → (Option 1 only) `handoff shown` → `push executed`. If a handoff is produced while the choice is unresolved, stop and return to this menu; the handoff does not authorize push or replace the menu.

Before executing the choice, record one `closeout-receipt` bound in this order: branch, HEAD/tree, worktree clean, push target, full-verify receipt, deployment handoff, and `memory-gate` status. It is reusable only while every field remains unchanged.

### Step 5: Execute Choice

#### Option 1: 推送并输出部署清单 (push + handoff)

Target: `<current-branch>` unless the human named another branch.

1. Confirm Step 3 completed (or worktree already clean for this cycle).
2. Revalidate the full-verify receipt against the current delivery projection, any artifact supplement, clean worktree, command/config/lockfile context, and environment target. A later user reply selecting Option 1 does not itself require another full run. Invalid receipt → return to Step 1 before push.
3. **Mandatory first:** In this same turn, output concise deployment handoff (**分支 + 服务清单 + 脚本清单**) per **`../references/deployment-handoff-checklist.md`** (explicit 无需变更 when none). Choosing closeout「1」**is** choosing this bundled step — **forbidden** to treat it as bare `git push`.
4. **Only after** the checklist is in the reply: push the target branch (`git push -u` when upstream is missing). Repository pre-push hooks and CI remain independent and are not bypassed by the receipt.
5. Do **not** open a PR/MR unless the human also asked for one (that request is handled under Option 3 or an explicit prior instruction).
6. Report: handoff shown + pushed `<branch>` → `<remote>/<branch>`; worktree kept unless the human asked to remove it.

**Unchanged push retry:** If this authorized push fails only because of a network/remote error, first compare branch, HEAD/tree, clean worktree, push target, full-verify, deployment handoff, and `memory-gate` with the `closeout-receipt`. When all match, repeat the bound handoff before the next push and do not reload `use-sangfor-sop`, verification, finishing, or Memory. A mismatch invalidates the receipt and returns to Step 1.

#### Option 2: 不推送 (local only)

1. Do **not** push.
2. Report: local commits kept on `<branch>` at `<short-sha>` (or HEAD); worktree kept.

#### Option 3: 其他 (other)

Do **not** invent merge/PR/discard without confirmation.

1. Ask **one** short clarifying question for the concrete action (examples: keep without further commit, undo last auto-commit if still appropriate, local merge to base, open PR/MR, discard work, something else).
2. Execute only after the human’s answer supplies authority.
3. **Discard** still requires typed confirmation:

```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>
- Worktree at <path>

Type 'discard' to confirm.
```

Wait for exact `discard`, then delete the branch (and cleanup worktree in Step 6 if applicable).

**Implied keep (human said “先不动 / keep” under Option 3 or prior instruction):** report that the branch/worktree stays as-is; no push; do **not** cleanup worktree. If they also forbade commits and Step 3 was skipped, leave uncommitted changes.

### Step 6: Cleanup Worktree

Cleanup a worktree **only** when the human’s Option 3 action (or prior instruction) explicitly requires it (e.g. after confirmed discard or after a requested local merge that includes worktree removal).

**For Options 1 and 2:** Keep the worktree by default.

**For Option 3 keep / unspecified keep:** Keep the worktree.

If cleanup applies:
```bash
git worktree list | grep $(git branch --show-current)
# then, when authorized:
git worktree remove <worktree-path>
```

### Step 7: Mandatory memory gate (capture-or-skip, once per cycle)

Before final "completed" language, invoke **`sangfor-memory`** for this SOP cycle and complete **capture-or-skip**: either one **Tier A** entry that passes `sangfor-memory` **Reusability Gate**, or a documented **`memory-skip: <reason>`** line in the session summary (`memory-policy.md`).

If `sangfor-memory` was not invoked or neither outcome is documented, completion is blocked.

After capture-or-skip, set `memory-gate: satisfied` on the `closeout-receipt`. A failed or retried push does not start another cycle and must not reload Memory while that receipt remains valid.

## Quick Reference

| Option | Commit (default already done) | Handoff | Push | Default worktree |
|--------|-------------------------------|---------|------|------------------|
| 1. 推送并输出部署清单 | ✓ (Step 3) | ✓ (required) | ✓ | keep |
| 2. 不推送 | ✓ (Step 3) | - | - | keep |
| 3. 其他 | per human follow-up | per follow-up | per follow-up | keep unless follow-up says otherwise |

## Common Mistakes

**Missing or stale verification receipt**
- **Problem:** Commit or push after a subset, unbound logs, or a receipt for a different delivery state
- **Fix:** Reuse a valid receipt; otherwise run the entire set once and bind a new receipt before auto-commit/options

**Asking commit vs push as the main menu**
- **Problem:** Re-asks whether to land work after plan authorization
- **Fix:** Auto-commit by default; menu is 推送并输出部署清单 / 不推送 / other

**Treating Option 1 as bare push**
- **Problem:** Closeout「1」→ `git push` with no 部署清单
- **Fix:** Option 1 is bundled — handoff in reply, then push

**Open-ended questions instead of the menu**
- **Problem:** "What should I do next?" → ambiguous
- **Fix:** Present exactly the 3 structured options above

**Pushing on Option 2 or opening PR on Option 1 by default**
- **Problem:** Extra side effects the human did not pick
- **Fix:** Option 2 never pushes; Option 1 pushes (after handoff) but does not create PR unless asked

**No confirmation for discard**
- **Problem:** Accidentally delete work
- **Fix:** Under Option 3, require typed `discard` confirmation

## Red Flags

**Never:**
- Proceed with failing tests, any failing full command, or an invalid receipt
- Rerun the full set solely because finishing/push occurs in a later conversation turn
- Mark verify Todos complete when their named command is absent from the successful receipt
- Tell the user to run remaining full-verify commands after claiming done / pushing
- Push or open a PR without Option 1 / explicit authority
- Auto-push because "commit is default"
- Delete work without typed `discard`
- Force-push without explicit request
- Switch to a different branch for Options 1–2 unless the human named it
- Put `main`/`master` (or any guessed name) in the menu without `git branch --show-current` matching that name
- Re-introduce bare「推送」as Option 1 without bundling 部署清单
- Re-introduce "仅提交 / 提交推送" as the primary closeout menu after plan authorization

**Always:**
- Reuse a valid state-bound receipt; otherwise full-verify the **entire** plan/project command set once before auto-commit and options
- Revalidate the receipt before push; rerun full only when state/context invalidates it
- Auto-commit when authorized and exceptions do not apply (phased + finish)
- Present exactly 3 push-oriented options (unless already authorized in-thread) for both compact and standard coordination plans
- Run `git branch --show-current` in the same turn and paste that exact name into options 1 and 2
- Show deployment handoff **in the reply before** any `git push` Shell (Option 1 **推送并输出部署清单**) — even when the human already chose「1」/「直接推」
- Invoke `sangfor-memory` before final completion wording (**capture-or-skip**)

## Integration

**Called by:**
- **sangfor-subagent-driven-development** (Step 7) - After all tasks complete
- **sangfor-executing-plans** (Step 5) - After all batches complete

**Pairs with:**
- **using-git-worktrees** - Cleans up worktree only when the chosen action authorizes removal
- **sangfor-subagent-driven-development** — per-task implement → test → commit aligns with this default
