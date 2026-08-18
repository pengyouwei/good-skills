# Memory Palace Cross-Tool Activation Implementation Plan

> **For agentic workers:** Do **not** implement from this file without loading the execution skill on the **`Execute with:`** line below. Checkbox (`- [ ]`) syntax tracks progress in this file.

**Execute with (REQUIRED):** `sangfor-executing-plans`

**Design:** `sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/design.md`
**SDD gate:** satisfied — REQ/AC + self-review per `sangfor-brainstorming/references/sdd-design-checklist.md` on 2026-06-15
**Approved:** yes — thread goal confirmed continued execution on 2026-06-15; design commit `e9b7770`
**Document language:** `zh-CN`
**Work type:** `feature`

**Goal:** 在保持默认 hook 集精简和跨平台兼容的前提下，让 Memory Palace L0 在 Cursor、Claude、Codex、Gemini、Copilot 这些已适配工具下真正进入会话入口。

**Architecture:** 默认复用现有 `sangfor-sop-session-start` bash/PowerShell SessionStart 脚本，在上下文拼装阶段插入 bounded Memory L0 markdown 块。Copilot 不依赖 hook stdout，改为 instructions 明确要求等效 L0 recall。若实现中证明 inline 方案明显降低可靠性，可新增小型 helper，但必须记录收益证据并保持默认 hook 事件不增加。

**Tech Stack:** bash + POSIX text tools, PowerShell 5.1, JSON hook manifest, Markdown docs.

**TDD:** **Mandatory** for implementation work — see **`sangfor-test-driven-development`** and SOP **step 4** in **`use-sangfor-sop`**. This line is for visibility in review; the TDD skill is authoritative for waivers and red → green → refactor.

**Test coverage:** **100%** on production files this plan **creates or modifies** only — this plan modifies hook scripts and docs. For hook scripts, coverage is scenario-scoped: each plan-delta script row in **`## Verification (pre-merge)`** §A must pass every listed scenario branch because no shell line-coverage tool is configured in this repo.

**Test integrity (business logic):** Do **not** change existing SOP semantics only to make checks pass. Allowed production edits are approved by `design.md` REQ/AC, or behavior-neutral refactors that keep the slim hook model.

**Code comments:** Necessary, not noisy — comments may explain why L0 is bounded and why Copilot uses instructions instead of hook stdout.

**Integration Tests:** Hook command smoke tests are required and are listed in **`## Verification (pre-merge)`** §A/§B. No network, credentials, external services, or local user memory mutation are required.

## Multi-perspective checklist (mandatory)

- [x] **CEO posture — HOLD SCOPE.** Scope is intentionally held to Memory L0 activation for already adapted tools. The plan does not restore heavy gate hooks or introduce a new memory backend; it permits a helper script only if direct verification shows the inline path harms effect or maintainability.
- [x] **Eng minimum.** Reuse existing `hooks/sangfor-sop-session-start` and `.ps1` rather than building a parallel hook system. The smallest complete change is one L0 builder per existing runtime path plus Copilot instructions/docs. Planned touch count is under 8 files and introduces no new default hook events; if a helper script is added, Task 1/2 must record why the inline implementation was insufficient.
- [x] **Design.** This is not a user-visible UI change. Scope-bound confirmation: `design.md` Scope lists hook/session context injection and explicitly excludes UI. Residual indirect risk is context verbosity causing poor model behavior; bounded L0 and no L2 default entry loading address it. Tasks 1, 2, and 4 could affect the visible prompt context shape.
- [x] **DevEx.** This changes developer-facing SOP hook behavior and installation docs. First successful use path remains `scripts/bash/sangfor-sop.sh install <tool>` or Windows `scripts\cmd\sangfor-sop.cmd install <tool>`, followed by a session start that includes Memory L0. Actionable debuggability comes from missing-store messages and documented smoke commands. Tasks 3 and 4 cover discoverable docs.
- [x] **Error & rescue / observability.** Named failure modes: missing memory store, empty index, malformed/non-active index rows, missing skill install path, unavailable PowerShell runtime. Visible signals: hook stdout contains `Memory Palace L0` or an explicit scaffold/missing-store hint; verification uses temporary HOME stores and manifest invariant checks.

## SOP lifecycle envelope (mandatory)

Full-workflow checklist — derived from `use-sangfor-sop` § Single workflow.  
**Progress:** one `[sop]` line on phase change — `references/sop-lifecycle-progress.md`.  
**Inner plan:** Tasks 1…N below remain the archived implementation checklist.

- [x] **L-Entry** — `use-sangfor-sop`: Path locked; CodeGraph available in session
- [x] **L-Design** — `design.md` committed + approved (`Design:` line)
- [x] **L-Plan** — this `plan.md` committed (multi-perspective + envelopes + Tasks 1…N)
- [x] **L-Implement** — Task 0 + Tasks 1…N; TDD per `sangfor-test-driven-development`
- [x] **L-Review** — Task N+1 (`sangfor-requesting-code-review`)
- [x] **L-Verify** — Task N+2 (`sangfor-verification-before-completion`)
- [x] **L-Close** — Task N+3 branch finish (`sangfor-finishing-a-development-branch`)
- [x] **L-Memory** — `sangfor-memory` capture-or-skip (Task N+3)
- [x] **L-Artifacts** — `design.md` / `plan.md` aligned with delivery; artifact gate satisfied

## SOP live-state checklist

- [x] Platform todos created
- [x] Platform todos reconciled with `plan.md`
- [x] Review gate done
- [x] Verification gate done
- [x] Memory gate done or skipped
- [x] Artifact gate done

## Pass gate (implementation tasks)

Applies to **every** implementation task (Tasks 1…N) unless a task declares **Pass gate: task-specific** below.

Do **not** start the next task until **all** items for the current task pass (procedures per header **Execute with:**).

- [ ] TDD cycle complete for this task (red → green → refactor)
- [ ] This task’s tests pass (fresh command + output in session)
- [ ] Checkpoint: summarize completed steps and evidence; continue only after human “continue” (unless pre-authorized full run)
- [ ] This task’s implementation-step checkboxes in `plan.md` updated

## File structure (planned)

| Path | Responsibility |
|------|----------------|
| `hooks/sangfor-sop-session-start` | POSIX SessionStart/UserPromptSubmit context builder; add bounded Memory L0 block. |
| `hooks/sangfor-sop-session-start.ps1` | Windows-native SessionStart/UserPromptSubmit context builder; mirror Memory L0 behavior. |
| `hooks/copilot-sangfor-sop-entry.instructions.md` | Copilot equivalent Memory L0 instructions because command hook stdout is not processed. |
| `hooks/README.md` | Operator documentation for slim hooks + Memory L0 behavior and validation. |
| `hooks/manifest.json` | Should remain structurally unchanged for default events and hook script list; verify invariant. |
| `sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md` | Execution archive and verification evidence checklist. |

## Verification (pre-merge)

### SOP compliance record

- Design commit: `e9b7770`
- Plan commit: `5f617b7`; executable smoke setup correction `aae2507`.
- Review evidence: local minimal review over `5f617b7..HEAD`; no Critical/Important findings. Residual: PowerShell executable unavailable locally, so `.ps1` parity was reviewed by inspection.
- Verification evidence: Task N+2 fresh run passed bash store-present, bash missing-store, bash Codex UserPromptSubmit, JSON parsing via `python3 -m json.tool`, docs greps, active manifest invariant, `bash -n`, `git diff --check`, and clean `git status --short`. PowerShell runtime unavailable locally; `.ps1` executable parser/smoke skipped with recorded residual.
- Deployment evidence: `bash scripts/bash/sangfor-sop.sh install all` installed/merged Cursor, Claude, Codex, Gemini, and Copilot adapters. User-level Cursor/Claude/Codex/Gemini hooks emitted valid JSON containing `Memory Palace L0` and `MEM-20260615-memory-l0-session-hooks`; Copilot instructions matched the repository template.
- Memory outcome: captured `MEM-20260615-memory-l0-session-hooks` in local Memory Palace; index, palace map, room brief, and entry verified by `rg`.

### A. Unit tests & coverage (plan delta only)

**Scope rule:** 100% applies to production source files this plan creates or materially modifies. For shell/PowerShell hooks, use scenario coverage because this repo has no configured line-coverage harness for scripts.

| Production file | Change | Threshold | Command / how to scope report |
|-----------------|--------|-----------|-------------------------------|
| `hooks/sangfor-sop-session-start` | modify | **100% scenario coverage** for store-present, store-missing, and Codex UserPromptSubmit branches | Commands in Task 1 and Task N+2; assert `Memory Palace L0`, active row, missing-store hint, and valid JSON wrapper. |
| `hooks/sangfor-sop-session-start.ps1` | modify | **100% scenario coverage** for store-present and store-missing branches when PowerShell is available | Commands in Task 2 and Task N+2 using `pwsh` or `powershell`; record skip only if no PowerShell executable exists. |
| `hooks/copilot-sangfor-sop-entry.instructions.md` | modify | **100% content coverage** for Copilot L0 recall path and stdout limitation | `rg -n "Memory Palace L0|sessionStart.*stdout|palace-map|memory-index" hooks/copilot-sangfor-sop-entry.instructions.md`. |
| `hooks/README.md` | modify | **100% content coverage** for slim hook behavior and Memory L0 boundary | `rg -n "Memory Palace L0|bounded|L2|Copilot" hooks/README.md`. |

### A′. Test integrity (business logic)

- Forbidden: changing hook event sets, deleting re-entry reminders, or weakening missing-skill errors just to satisfy string checks.
- Allowed: adding bounded Memory L0 output, fail-open missing-store messaging, docs updates, and behavior-neutral extraction if helper scripts prove higher value.
- Closing audit: `git diff HEAD~...HEAD -- hooks/manifest.json hooks/` must show default event model preserved unless explicitly justified by REQ-009 evidence.

### B. Integration / command smoke tests

Use temporary HOME directories so real `~/.sangfor-sop` is not read or changed during deterministic tests.

```bash
tmp_home="$(mktemp -d)"
mkdir -p "$tmp_home/.codex/skills" "$tmp_home/.sangfor-sop/memory"
ln -s "$PWD/.claude/skills" "$tmp_home/.codex/skills/sangfor-sop"
cat > "$tmp_home/.sangfor-sop/memory/palace-map.md" <<'EOF'
# Memory Palace Map
## process-sop
| Room | One-line scope | Active entries |
|------|----------------|----------------|
| memory-palace | L0 test | MEM-20260615-test |
EOF
cat > "$tmp_home/.sangfor-sop/memory/memory-index.md" <<'EOF'
# Memory Index
| ID | Title | Wing | Room | Locus | Layer | Type | Tags | Confidence | Vitality | Sensitivity | Owner | Status | Successor | User-Habit Relevance | Entry Path |
|----|-------|------|------|-------|-------|------|------|------------|----------|-------------|-------|--------|-----------|----------------------|------------|
| MEM-20260615-test | Test active memory | process-sop | memory-palace | l0-test | procedure | procedure | sop,memory | high | high | internal | test | active | | proves L0 | ~/.sangfor-sop/memory/entries/MEM-20260615-test.md |
EOF
HOME="$tmp_home" bash hooks/sangfor-sop-session-start codex | grep -E 'Memory Palace L0|MEM-20260615-test'
```

Missing-store check:

```bash
tmp_home="$(mktemp -d)"
mkdir -p "$tmp_home/.codex/skills"
ln -s "$PWD/.claude/skills" "$tmp_home/.codex/skills/sangfor-sop"
HOME="$tmp_home" bash hooks/sangfor-sop-session-start codex | grep -E 'Memory Palace L0|not found|scaffold'
```

### F. Regression guards

```bash
rg -n "PreToolUse|PostToolUse|Stop|SubagentStart" hooks/manifest.json
rg -n "sangfor-sop-session-start" hooks/manifest.json
rg -n "Memory Palace L0|palace-map|memory-index" hooks/README.md hooks/copilot-sangfor-sop-entry.instructions.md
```

The first command is expected to return no active default event definitions. Legacy marker strings may exist under `legacyConfigMarkers`; if they do, confirm they are not under `platforms.*.events`.

### AC / REQ traceability

| AC | Owning task(s) |
|----|----------------|
| AC-001 | Task 1, Task N+2 |
| AC-002 | Task 2, Task N+2 |
| AC-003 | Task 1, Task 2, Task N+2 |
| AC-004 | Task 4, Task N+2 |
| AC-005 | Task 4, Task N+2 |
| AC-006 | Task 3, Task N+2 |
| AC-007 | Task 3, Task 4, Task N+2 |
| AC-008 | Task 1, Task 2, Task N+2 |
| AC-009 | Task 1, Task 2, Task N+2 |

## SOP execution envelope

### Task 0: Execution setup (mandatory)

- [x] **Step 1:** Announce and load `sangfor-executing-plans`.
- [x] **Step 2:** Use current workspace; isolated worktree is waived for this local SOP repo update because the user goal is already active in this workspace and git status was clean before artifacts.
- [x] **Step 3:** Read `plan.md` and `design.md` from disk.
- [x] **Step 4:** Confirm `## Multi-perspective checklist (mandatory)` is complete.
- [x] **Step 5:** Update platform todos for lifecycle L-Entry…L-Artifacts + Task 0 through Task N+3.
- [x] **Step 6:** Start L-Implement and emit `[sop]` / `[plan]` progress lines.

### Task N+1: Whole-implementation review

- [x] Review full diff against `design.md` REQ/AC, with special attention to script count, default hook event invariants, JSON escaping, UTF-8, and fail-open behavior.
- [x] Fix Critical/Important findings before Task N+2.

### Task N+2: Verification

- [x] Run `## Verification (pre-merge)` §A/§B/§F with fresh output.
- [x] Run `git diff --check`.
- [x] Run `git status --short` and confirm only intended files changed before closeout.
- [x] Audit any production behavior diff against approved `design.md` / AC.

### Task N+3: Close cycle

- [x] Decide branch finish option with user if a merge/PR is desired; otherwise leave commits local and report SHAs.
- [x] Run `sangfor-memory` capture-or-skip before final completion wording.
- [x] Update this plan’s lifecycle/live-state checkboxes to match completed gates.

## Task order (suggested)

Task 1 → Task 2 → Task 3 → Task 4 → Task N+1 → Task N+2 → Task N+3.

Tasks 1 and 2 share behavior but separate runtimes; Task 3/4 should follow after implementation behavior is known.

### Task 1: POSIX Memory L0 context builder

**Files:**
- Modify: `hooks/sangfor-sop-session-start`
- Update progress: `sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md`

- [x] **Step 1: Write the failing store-present check**

Run the §B store-present bash command before editing `hooks/sangfor-sop-session-start`.

Expected before implementation: command exits non-zero at `grep` because current output lacks `Memory Palace L0` and `MEM-20260615-test`.

- [x] **Step 2: Write the failing missing-store check**

Run the §B missing-store bash command before editing.

Expected before implementation: command exits non-zero at `grep` because current output lacks a Memory Palace missing-store hint.

- [x] **Step 3: Implement bounded L0 builder**

Add bash functions that:
- Resolve memory root as `${HOME}/.sangfor-sop/memory`.
- Emit `## Memory Palace L0` with a short purpose line.
- If map or index is missing, emit a fail-open scaffold hint and return success.
- Include compact map lines and active `memory-index.md` rows only.
- Cap active rows to a small fixed number such as 12.
- Avoid reading `entries/*.md` and avoid STM as default recall.

- [x] **Step 4: Compose Memory L0 into SessionStart and Codex re-entry**

Insert the generated block into full SessionStart context after Todo gate. For `UserPromptSubmit`, include a shorter re-entry note that reminds the agent to use Memory L0 and includes the bounded L0 block only if it remains compact.

- [x] **Step 5: Run green checks**

Run the §B store-present and missing-store commands again.

Expected after implementation: both commands exit 0 and match the expected Memory L0 strings.

- [x] **Step 6: Update plan checkbox and commit if task is clean**

Commit message:

```bash
git add hooks/sangfor-sop-session-start sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md
git commit -m "feat: inject memory palace l0 in bash hook"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task 2: PowerShell Memory L0 context builder

**Files:**
- Modify: `hooks/sangfor-sop-session-start.ps1`
- Update progress: `sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md`

- [x] **Step 1: Detect PowerShell runtime**

Run:

```bash
command -v pwsh || command -v powershell || true
```

Expected: print a runtime path, or empty output. Empty output permits documenting PowerShell execution as unavailable locally, but the script still must be edited by inspection and parity with bash.

- [x] **Step 2: Write the failing store-present check when runtime exists**

Use the same temporary HOME structure from §B, then run:

```bash
PS_BIN="$(command -v pwsh || command -v powershell)"
HOME="$tmp_home" "$PS_BIN" -NoProfile -File hooks/sangfor-sop-session-start.ps1 codex | grep -E 'Memory Palace L0|MEM-20260615-test'
```

Expected before implementation: command exits non-zero at `grep`.

Local evidence: no `pwsh` or `powershell` executable is available in this environment, so executable RED is recorded as unavailable; implementation proceeds by parity with the bash RED/GREEN behavior.

- [x] **Step 3: Implement PowerShell L0 builder**

Add a function that mirrors bash behavior:
- Reads `$HOME/.sangfor-sop/memory/palace-map.md` and `memory-index.md`.
- Emits bounded `## Memory Palace L0`.
- Filters active rows.
- Returns a success markdown block when files are missing instead of throwing.
- Does not read `entries/` or STM by default.

- [x] **Step 4: Compose into SessionStart and UserPromptSubmit**

Insert the block in the same relative context positions as bash.

- [x] **Step 5: Run green checks when runtime exists**

Run the store-present and missing-store PowerShell checks.

Expected after implementation: both commands exit 0. If no runtime exists, record the skip reason in Task N+2 and rely on code parity review.

Local evidence: executable GREEN is unavailable because no PowerShell runtime is installed; Task N+2 must repeat this check if a runtime becomes available.

- [x] **Step 6: Update plan checkbox and commit if task is clean**

Commit message:

```bash
git add hooks/sangfor-sop-session-start.ps1 sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md
git commit -m "feat: inject memory palace l0 in powershell hook"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task 3: Copilot equivalent activation instructions

**Files:**
- Modify: `hooks/copilot-sangfor-sop-entry.instructions.md`
- Update progress: `sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md`

- [x] **Step 1: Write the failing content check**

Run:

```bash
rg -n "Memory Palace L0|palace-map|memory-index" hooks/copilot-sangfor-sop-entry.instructions.md
```

Expected before implementation: no complete Copilot Memory L0 instruction set.

- [x] **Step 2: Add Copilot L0 recall instructions**

Update the instructions to say:
- Copilot command `sessionStart` hook stdout is not model context.
- On session start / task start, load `use-sangfor-sop`, then read `~/.sangfor-sop/memory/palace-map.md` and active `memory-index.md` rows before L1/L2.
- Do not treat STM as cross-session recall unless promoted.
- Missing store should trigger scaffold guidance, not failure.

- [x] **Step 3: Run green content check**

Run:

```bash
rg -n "Memory Palace L0|palace-map|memory-index|sessionStart.*stdout" hooks/copilot-sangfor-sop-entry.instructions.md
```

Expected after implementation: all core terms appear in relevant instructions.

- [x] **Step 4: Update plan checkbox and commit if task is clean**

Commit message:

```bash
git add hooks/copilot-sangfor-sop-entry.instructions.md sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md
git commit -m "docs: add copilot memory palace l0 path"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task 4: Documentation and invariant guard

**Files:**
- Modify: `hooks/README.md`
- Inspect: `hooks/manifest.json`
- Update progress: `sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md`

- [x] **Step 1: Write failing docs check**

Run:

```bash
rg -n "Memory Palace L0|bounded|L2|Copilot" hooks/README.md
```

Expected before implementation: no complete Memory L0 behavior section.

- [x] **Step 2: Update hook README**

Document:
- Default hook set remains slim.
- SessionStart now injects bounded Memory Palace L0.
- L0 uses map + active index rows only.
- L2 entries and STM are not default context.
- Copilot uses instructions because hook stdout is not consumed.
- Missing store behavior is fail-open with scaffold guidance.

- [x] **Step 3: Run manifest invariant checks**

Run:

```bash
rg -n '"hookScripts"|"sangfor-sop-session-start"|UserPromptSubmit|SessionStart' hooks/manifest.json
```

Expected: default events still match design and no memory-specific hook script is required unless REQ-009 evidence was recorded.

- [x] **Step 4: Run docs green check**

Run:

```bash
rg -n "Memory Palace L0|bounded|L2|Copilot" hooks/README.md
```

Expected after implementation: all core terms appear.

- [x] **Step 5: Update plan checkbox and commit if task is clean**

Commit message:

```bash
git add hooks/README.md sop_documentation/2026-06/memory-palace-cross-tool-activation/backend/plan.md
git commit -m "docs: document memory palace l0 hooks"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.
