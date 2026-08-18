# SOP 自主推进与可验证门禁 Implementation Plan

**Execute with (REQUIRED):** `sangfor-executing-plans`
**Execution mode (auto):** `inline — cross-file policy contract requires one coherent change`
**Design:** `sop_documentation/2026-07/sop-autonomy-enforcement/backend/design.md`
**SDD gate:** satisfied — REQ/AC self-review on 2026-07-28
**Design confirmation:** `self-reviewed — no human decision items`
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-28`
**Document language:** `zh-CN`
**Work type:** `other`
**Goal:** 无真实决策时，SOP 自主推进到本地可推送；以 canonical policy、机器 state/receipt 和可安装 Git 门禁保护关键动作，且仅在明确授权边界暂停。
**Architecture:** `tools/sop-policy.json` 作为策略源；render/state/gate shell 工具分别生成入口、持久化并验证 receipt、拒绝无效 Git 动作；规划/执行/收尾/brainstorming 定义自主边界；行为测试在临时 Git 仓库验证。
**Test strategies (plan-time):** Task 1 = `test-first — state/gate rejection has material defect-discovery value`; Task 2 = `test-required — policy and hook contract assertions`; Task 3 = `test-required — full SOP regression suite`.
**Test coverage and evidence:** 每个受改动脚本由临时 Git 行为测试、policy/render 一致性测试与既有 compact/closeout/continuity 套件共同覆盖。
**Test integrity (business logic):** 不改变产品业务逻辑；所有规则只落实已确认的 REQ/AC。
**Code comments:** 必要而不冗余。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture** — 减少用户重复催办与“半途等确认”的交付延迟，同时保留不可逆外部行为的授权。
- [x] **Eng minimum** — 入口、设计、计划、执行、state 与受控 Git 门禁一致；hook 输出仍受 byte 上限约束。
- [x] **Design** — 无 UI；把视觉等待收敛到真正改变范围/验收的决策，避免仪式性中断。
- [x] **DevEx** — 默认 `dev_` 分支使未指定分支不再阻塞，冲突和不安全工作树仍可报告。
- [x] **Error & rescue / observability** — 允许暂停原因有限且可搜索；gate 给出可恢复失败原因，测试覆盖 state/tree/auth 失效。

## SOP lifecycle envelope (mandatory)

- [x] **L-Entry** — `use-sangfor-sop` 已加载；Path 已锁定；`codegraph-fallback` 已记录于设计。
- [x] **L-Design** — `design.md` 已提交（`d9d3ff2`）且确认门禁通过。
- [x] **L-Plan** — 本计划已自审，待提交。
- [x] **L-Implement** — Task 0 + Tasks 1…2。
- [x] **L-Review** — Task 3 全范围审查：无 Critical / Important；本地 Git hooks 的可绕过边界已在设计中明确。
- [x] **L-Verify** — Task 4 全量验证与收据。
- [ ] **L-Close** — Task 5 本地提交、closeout 与 push。
- [ ] **L-Memory** — capture-or-skip。
- [ ] **L-Artifacts** — 计划/Todo/交付对齐。

## SOP live-state checklist

- [x] Platform todos created
- [x] Platform todos reconciled with `plan.md`
- [x] Review gate done
- [x] Verification gate done
- [ ] Memory gate done or skipped
- [ ] Artifact gate done

## Pass gate (implementation tasks)

- [ ] Selected test strategy completed and evidence recorded
- [ ] Fresh tests pass
- [ ] Plan checkboxes updated

## Verification (pre-merge)

| File | Change | Evidence |
|---|---|---|
| `tools/sop-policy.json` | create | `bash scripts/test-sop-autonomy.sh` |
| `tools/render-sop-hooks.sh` | create | `bash scripts/test-sop-autonomy.sh` |
| `tools/sop-state.sh` | create | `bash scripts/test-sop-state-gate.sh` |
| `hooks/sangfor-sop-git-gate` | create | `bash scripts/test-sop-state-gate.sh` |
| `scripts/bash/sangfor-sop.sh` | modify | `bash scripts/test-sop-state-gate.sh` |
| `.claude/skills/sangfor-brainstorming/SKILL.md` | modify | `bash scripts/test-sop-autonomy.sh` |
| `.claude/skills/sangfor-writing-plans/SKILL.md` | modify | `bash scripts/test-sop-autonomy.sh` |
| `.claude/skills/sangfor-executing-plans/SKILL.md` | modify | `bash scripts/test-sop-autonomy.sh` |
| `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md` | modify | `bash scripts/test-sop-autonomy.sh` |
| `hooks/sangfor-sop-session-start{,.ps1}` | modify | `bash scripts/test-sop-autonomy.sh` |
| `scripts/test-sop-autonomy.sh` | create | `bash scripts/test-sop-autonomy.sh` |
| `scripts/test-sop-state-gate.sh` | create | `bash scripts/test-sop-state-gate.sh` |
| `sop_documentation/2026-07/sop-autonomy-enforcement/backend/{design,plan}.md` | create | `git diff --check` |

### AC / REQ traceability

| Requirement | Task / evidence |
|---|---|
| REQ-001, AC-001 | Task 1; autonomy pressure test checks planner/executor/finisher continuity |
| REQ-002, AC-001 | Task 1; test checks narrow stop boundaries |
| REQ-003, AC-002 | Task 1; test checks `dev_` default and main authorization |
| REQ-004, AC-003 | Task 1; test checks non-blocking visual rule and scope-changing exception |
| REQ-005, AC-004 | Task 1; test executes both hook events and checks revision/closeout |
| REQ-006, AC-005 | Task 2; full regression and syntax/diff checks |
| REQ-007, AC-006 | Task 1; state unit + candidate-tree invalidation scenario |
| REQ-008, AC-007 | Task 1; temporary repository pre-commit/pre-push gate scenarios |
| REQ-009, AC-008 | Task 2; render/check policy consistency scenario |
| REQ-010, AC-006/007 | Task 1; behavior-test fixtures |

## SOP execution envelope

### Task 0: Execution setup

- [x] Read committed design and current plan; native CodeGraph unavailable, fallback recorded; platform Todo active.

### Task 1: 建立可验证 state/receipt 与 Git 门禁

**Agent group / logical ownership:** `G1 — SOP policy`
**Owned tasks:** `Task 1`
**Impact closure:** state schema、Git tree、receipt、closeout authorization、pre-commit/pre-push hooks、installer 与临时 Git tests。
**Stop boundary:** 发现门禁会授权 push/PR/部署、无法以 Git tree 绑定 receipt，或需要不可接受的外部依赖。
**Review risk:** `high — changes cross-platform completion and delivery guardrails`
**Test strategy:** `test-first — add failing temporary-Git scenarios for missing state/receipt/auth before implementation`

- [x] Add failing scenarios for missing state, focused-only verification, mismatched Git tree and absent push authorization.
- [x] Implement canonical policy, state commands and a shared Git gate; state binds revision, tree, lifecycle, Todo snapshot, verification and authorization.
- [x] Add optional installer support that installs the shared checker as pre-commit/pre-push without overwriting unrelated hooks.
- [x] Make the scenarios green for a valid receipt plus explicit push authorization.

**Pass gate:** task-specific — default items plus `bash scripts/test-sop-state-gate.sh` exit 0.

### Task 2: 固化自主推进、生成入口与 re-entry 契约

**Agent group / logical ownership:** `G1 — SOP policy`
**Owned tasks:** `Task 2`
**Impact closure:** planning/execution/finishing/brainstorming, bash/PowerShell hook output, policy renderer and contract tests.
**Stop boundary:** any existing regression fails or re-entry output exceeds 1,600 bytes.
**Review risk:** `default`
**Test strategy:** `test-required — execute complete named regression commands`

- [x] Add the compact autonomy contract: default continuous progress to push-ready; only explicit checkpoint/cancel, outcome-changing decision, authority/credential/external-side-effect, bounded unrecoverable environment blocker, and unresolved push choice may pause.
- [x] Make main/master branch handling autonomously create a safe `dev_` branch unless the user forbids it; retain explicit consent for direct main/master edits.
- [x] Restrict Visual Companion waiting to explicit visual requests or visual choices that alter scope/acceptance.
- [x] Generate/check bash and PowerShell re-entry output from policy revision/summary; include revision and closeout boundary while preserving output budgets.
- [x] Create `scripts/test-sop-autonomy.sh` that checks generated policy/hook consistency and every autonomy REQ/AC.

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

### Task 3: 回归、审查与全量验证

- [x] Run focused state-gate and autonomy tests, then compact, continuity and closeout suites; run bash syntax, PowerShell syntax when available, and `git diff --check`.
- [x] Inspect the complete diff for authorization broadening, state bypass, policy drift, platform parity and test evasion; no Critical / Important findings.
- [x] Run `bash scripts/test-sop-state-gate.sh && bash scripts/test-sop-autonomy.sh && bash scripts/test-sop-continuity.sh && bash scripts/test-closeout-auto-reminder.sh && bash scripts/test-compact-coordination-profile.sh && bash -n hooks/sangfor-sop-session-start tools/sop-state.sh tools/render-sop-hooks.sh scripts/test-sop-autonomy.sh scripts/test-sop-state-gate.sh && git diff --check`.
- [ ] Record a state-bound `full-verify-receipt` with the exact candidate tree and all exit results.

### Task 4: 收尾

- [ ] Validate the receipt, commit the implementation, reconcile plan/Todo, complete or skip memory, then present/execute the current-cycle push authorization and deployment handoff.
