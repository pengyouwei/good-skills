# Design / Plan 自审自动推进 — Implementation Plan

> **For agentic workers:** Do **not** implement from this file without loading the execution skill on the **`Execute with:`** line below. Checkbox (`- [ ]`) syntax tracks progress in this file.

**SOP mode:** `full`
**Execute with (REQUIRED):** `sangfor-executing-plans`
**Execution mode (auto):** `inline — two tightly coupled documentation-contract tasks under the same skill tree`
**Design:** `sop_documentation/2026-07/design-plan-self-review-auto-advance/backend/design.md` (commit `9218dae`)
**SDD gate:** satisfied — REQ/AC + self-review on 2026-07-22
**Design confirmation:** `self-reviewed — no human decision items`
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-22`
**Document language:** `zh-CN`
**Work type:** `other`

**Goal:** 让 design 与 plan 在自审通过且没有真实人类决策项时自动推进，仅在确需人类判断或授权时暂停。

**Architecture:** 以 `sangfor-brainstorming` 和 `sangfor-writing-plans` 为权威规则源，原位扩展现有 design skip / plan auto-execute 分支；入口、checklist、生命周期和 light lane 只同步摘要与审计字段，避免建立平行规则。

**Tech Stack:** Markdown skills、shell 结构断言、subagent 压力场景。

**TDD:** 本变更按 `sangfor-writing-skills` 的文档 TDD 执行：修改前已运行 RED 压力场景并捕获 full-SOP design 强制等待；修改后复用同一 agent/scenario 验证 GREEN。常规代码 TDD 不适用，因为无运行时生产代码。

**Test coverage:** 本 plan 不创建或修改运行时生产文件；§A 明确列出全部 skill/docs 变更，使用结构断言与压力场景覆盖 REQ/AC。

**Test integrity (business logic):** 不通过弱化 open-question、authority、destructive/external-action 判定来让场景通过；有真实人类决策项的对照场景必须继续暂停。

**Code comments:** 不涉及代码注释；skill prose 保持简洁，并让稳定 token 使用英文。

**Integration Tests:** 无运行时或跨服务集成；以跨技能一致性扫描和 agent 行为压力测试作为集成验证。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture — HOLD SCOPE:** 严格保持 `design.md` 的单一目标：消除无决策价值的文档审核停顿，不取消规格、自审、TDD、验证、外部副作用授权或 closeout 选择。
- [x] **Eng minimum:** 复用现有 `Light SOP — skip design confirmation` 和 `plan-auto-execute-gate`，不新建审批框架；虽涉及多个 Markdown 文件，但它们是同一契约的必要交叉引用。无新组件、依赖、运行时、i18n 或发布物。
- [x] **Design — scope-bound confirmation:** `design.md` 的 Out of scope 明确无 UI/UX 变更；间接风险是用户看到错误的确认提示，Task 1/2 的结构断言和压力测试负责防回归。
- [x] **DevEx — scope-bound confirmation:** 没有 API/CLI/SDK 变更，但 agent 操作体验直接受影响；Task 1 保证 design 不再无条件停顿，Task 2 保证 plan 自动执行和审计字段一致。
- [x] **Error & rescue / observability:** 失败模式包括误自动推进真实决策、残留 full-only 人工门、plan gate 失败后把可自修问题抛给用户；通过负向场景、`rg` 扫描、diff 审查和 subagent 回放可见化。

## SOP lifecycle envelope (mandatory)

- [x] **L-Entry** — `use-sangfor-sop` loaded; Path locked; CodeGraph `configured-indexed`
- [x] **L-Design** — `design.md` committed; SDD self-review passed; no human decision items
- [x] **L-Plan** — this `plan.md` committed; checklist/envelopes/self-review complete
- [x] **L-Implement** — Task 0 + Tasks 1–2 complete under skill-document TDD
- [x] **L-Review** — whole-scope minimal review + precise re-review complete; no open Critical/Important
- [x] **L-Verify** — full command set passed; final receipt rebound after evidence commit
- [x] **L-Close** — verified commits pushed to `origin/zwd2`
- [x] **L-Memory** — updated `MEM-20260715-standing-execution-authorization`
- [x] **L-Artifacts** — design/plan match delivered rules and lifecycle state

## Pass gate (implementation tasks)

Applies to Tasks 1–2.

- [x] Skill-document RED → GREEN scenario complete for the affected rule
- [x] Structural assertions pass with fresh output
- [x] Task summary, diff evidence, and plan checkboxes updated
- [x] No unresolved human decision item or scope drift

## Verification (pre-merge)

### A. Planned file set (finalized)

| Change | File | Evidence |
|--------|------|----------|
| modify | `.claude/skills/sangfor-brainstorming/SKILL.md` | design auto-advance authority + process flow |
| modify | `.claude/skills/sangfor-brainstorming/references/sdd-design-checklist.md` | self-review/human-decision branch |
| modify | `.claude/skills/sangfor-brainstorming/references/artifact-model.md` | confirmation metadata semantics |
| modify | `.claude/skills/sangfor-brainstorming/references/artifact-locale.md` | stable header key list |
| modify | `.claude/skills/sangfor-writing-plans/SKILL.md` | prerequisites/header/manual path consistency |
| modify | `.claude/skills/sangfor-writing-plans/references/plan-auto-execute-gate.md` | self-fix vs real human decision split |
| modify | `.claude/skills/sangfor-writing-plans/references/light-sop-lane.md` | mode-agnostic design confirmation summary |
| modify | `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-envelope.md` | L-Design completion semantics |
| modify | `.claude/skills/sangfor-writing-plans/references/plan-execution-mode-selection.md` | no execution-method checkpoint for self-fixable gaps |
| modify | `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md` | standing authorization wording |
| modify | `.claude/skills/sangfor-executing-plans/SKILL.md` | confirmed plan/design consumer wording |
| modify | `.claude/skills/sangfor-subagent-driven-development/SKILL.md` | confirmed design prerequisite wording |
| modify | `.claude/skills/use-sangfor-sop/SKILL.md` | entry-level design/plan authorization summary |
| modify | `.claude/skills/use-sangfor-sop/references/cursor-tools.md` | platform lifecycle label consistency |
| modify | `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md` | full-SOP auto-authorization consumer wording |
| modify | `sop_documentation/2026-07/design-plan-self-review-auto-advance/backend/design.md` | delivered-spec alignment |
| modify | `sop_documentation/2026-07/design-plan-self-review-auto-advance/backend/plan.md` | execution evidence and lifecycle state |

No runtime production files exist in §A, so executable-code coverage is vacuously complete; skill behavior is covered by the pressure scenarios and structural assertions below.

### A′. Integrity and traceability

| Requirement | Owner / proof |
|-------------|---------------|
| REQ-001, REQ-002 | Task 1 + full-SOP design GREEN scenario |
| REQ-003 | Task 2 + passing plan-gate scenario |
| REQ-004 | Task 1/2 + negative human-decision scenario |
| REQ-005 | Task 2 + cross-skill `rg` scan |
| REQ-006 | Task 1/2 + retained self-review/checklist assertions |

### Full command set

1. `git diff --check`
2. `rg -n "self-reviewed — no human decision items|human decision items|Plan execution authorization" .claude/skills/use-sangfor-sop .claude/skills/sangfor-brainstorming .claude/skills/sangfor-writing-plans`
3. Negative residue scan for unconditional full-SOP human review gates, manually classifying historical examples and explicit review-stop branches.
4. Re-run the RED scenarios with the modified skills and require: design scenario auto-advances; plan scenario remains auto-executing; material-decision control scenario pauses.
5. `git status --short` and focused `git diff` review against §A.

## SOP execution envelope

### Task 0: Execution setup

- [x] Load `sangfor-executing-plans` and re-read design/plan from disk.
- [x] Reconcile lifecycle + Task todos; retain current clean shared workspace rather than create a worktree.
- [x] Confirm RED baseline evidence and exact §A file set before editing skills.

### Task N+1: Whole-implementation review

- [x] Independent review warranted for cross-skill contract risk; whole diff reviewed, three Important findings fixed, precise re-review returned Ready to merge: Yes.

### Task N+2: Verification

- [x] Run the entire Full command set and record a state-bound receipt for final HEAD/worktree state.
- [x] Reconcile `design.md`, `plan.md`, platform todos, and delivered rule text.

### Task N+3: Close cycle

- [x] Invoke `sangfor-memory` and complete capture-or-skip.
- [x] Commit verified local changes and push under resolved closeout option 1.

## Task 1: Make design review decision-based

**Agent group:** `G1`
**Continuation:** `Task 2`
**Continuation rationale:** same approval vocabulary and cross-references
**Stop boundary:** any newly discovered material choice that changes what counts as human authority
**Group limit:** `2`
**Review risk:** `default`

**Files:** brainstorming skill, SDD checklist, artifact model/locale, entry summary.

- [x] Confirm RED baseline: full SOP design currently stops despite no decision items.
- [x] Replace light-only confirmation skip with a mode-agnostic self-review auto-advance rule.
- [x] Preserve and sharpen the explicit human-decision / authority / requested-review stop conditions.
- [x] Update process flow, checklist, completion metadata, and entry summary without duplicating the detailed rule.
- [x] Run focused residue/assertion scans and inspect the diff.
- [x] Commit Task 1.

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

## Task 2: Align plan authorization and lifecycle semantics

**Agent group:** `G1`
**Continuation:** `none`
**Continuation rationale:** completes the same approval vocabulary across plan consumers
**Stop boundary:** any change to execution-mode selection or external-action authorization
**Group limit:** `2`
**Review risk:** `default`

**Files:** writing-plans skill, plan auto-execute gate, light lane, lifecycle envelope, remaining metadata references.

- [x] Accept committed self-reviewed design as a planning prerequisite when no human decision items exist.
- [x] Replace `Approved:`-only header semantics with explicit `Design confirmation:` values.
- [x] Ensure failed plan-gate rows are self-fixed when possible and surface only genuine human decisions/authority gaps.
- [x] Preserve the passing-gate prohibition on plan approval / continue / execution-method prompts.
- [x] Run focused residue/assertion scans and inspect the diff.
- [x] Re-run the same pressure scenarios with modified skills (GREEN), then commit Task 2.

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.
