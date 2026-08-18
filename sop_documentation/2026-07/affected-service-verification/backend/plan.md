# 受影响服务范围验证 — Implementation Plan

**SOP coordination profile:** `standard`
**Work type:** `feature`
**Document language:** `zh-CN`
**Date:** 2026-07-23
**Design:** `sop_documentation/2026-07/affected-service-verification/backend/design.md`
**Design confirmation:** `self-reviewed — no human decision items`
**SDD gate:** `passed — REQ-001…REQ-007 / AC-001…AC-005 mapped`
**Goal:** full verify 先解析待交付改动的完整影响闭包，仅验证受影响模块/服务，并在证据不足或全局触发时回退全量。
**Architecture:** `sangfor-verification-before-completion` 为范围解析与 receipt 单一权威；计划/entry/tiers/finishing 为消费者；Shell 静态契约测试锁定关键语义。
**Code comments:** 仅在规则判断不自解释时添加，避免叙述性注释。
**Test coverage:** 技能/Markdown 契约变更使用静态内容契约测试，不适用生产代码行/分支覆盖率。
**Test integrity (business logic):** 不通过弱化 subset ban 获得 GREEN；测试必须同时约束影响闭包与 fail-safe 全量回退。
**Execute with (REQUIRED):** `sangfor-executing-plans`
**Execution mode (auto):** `inline — 文件均为紧密耦合的同一规则链，低风险且无独立并行收益`
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-23`
**codegraph-skip:** `standard-coordination — Markdown/Shell 流程契约，无结构化源码调用链`

## Multi-perspective checklist (mandatory)

- [x] **CEO posture:** 直接减少无关服务构建成本，同时不放宽不确定场景的安全边界。
- [x] **Eng minimum:** 单一权威、传递影响闭包、全局门禁、fail-closed 回退和 receipt 失效条件完整。
- [x] **Design minimum:** 非 UI 范围；确认操作者可从日志理解选择、跳过和回退原因。
- [x] **DevEx minimum:** 计划提供统一 `impact-scope` 字段，避免每次临时解释“为什么构建这些服务”。
- [x] **Scope-bound confirmation:** 无产品 UI/可访问性表面；本次仅改变 SOP 工程验证流程契约。

## SOP lifecycle envelope

- [x] **L-Entry:** 路径、工程边界、权威契约、技术面与完整验证命令已锁定。
- [x] **L-Design:** `design.md` 已自审，无人类决策项。
- [x] **L-Plan:** 本计划覆盖 REQ/AC、文件、测试路线与完整验证。
- [x] **L-Implement:** Task 1–2 已执行；静态契约完成 RED → GREEN。
- [x] **L-Review:** 整体 diff 自审通过；`review: not warranted — 无高风险触发或跨任务残余问题`。
- [x] **L-Verify:** 候选状态完整命令集 exit 0；最终 artifacts 状态将再次执行同一命令集并生成 receipt。
- [x] **L-Close:** 本地文件交付；用户未要求 commit/push/PR，不执行外部集成动作。
- [x] **L-Memory:** `memory-skip: 新规则已成为仓库 canonical SOP 契约，重复写入 LTM 会制造双重权威`。
- [x] **L-Artifacts:** design/plan 需求、RED/GREEN、复核、验证与 Memory 证据已同步；平台 Todo 最终对账。

## Pass gate (implementation tasks)

- 任务声明的验证路线与步骤一致。
- 修改前先运行新增契约断言并观察预期 RED。
- 修改后相关静态契约测试 GREEN。
- 自审确认没有把“影响范围”退化为直接引用，也没有绕过项目权威全仓入口。
- 不改应用运行时、CI 或外部状态。

## File structure (planned)

| Path | Responsibility |
|------|----------------|
| `scripts/test-compact-coordination-profile.sh` | affected-scope 静态契约 RED/GREEN |
| `.claude/skills/sangfor-verification-before-completion/SKILL.md` | 范围解析、fallback、receipt 单一权威 |
| `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md` | compact 计划的 impact-scope 字段 |
| `.claude/skills/sangfor-writing-plans/references/plan-body-sections.md` | standard 计划的影响范围记录 |
| `.claude/skills/sangfor-writing-plans/SKILL.md` | 计划编写硬门与自审要求 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | entry/closeout 的影响范围语义 |
| `.claude/skills/use-sangfor-sop/references/{auto-entry-when-no-skill,platform-todo-sync,sop-lifecycle-todo-gate,cursor-tools}.md` | 生命周期入口顺序同步 |
| `.claude/skills/references/evidence-and-verification-tiers.md` | focused/full 的范围边界 |
| `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md` | receipt 范围依据校验 |
| `hooks/sangfor-sop-session-start{,.ps1}` | Claude/Codex/Gemini bounded entry |
| `hooks/{cursor-sangfor-sop-entry.user-rule.md,copilot-sangfor-sop-entry.instructions.md}` | Cursor/Copilot bounded entry |
| `sop_documentation/2026-07/affected-service-verification/backend/design.md` | 需求与技术决策 |
| `sop_documentation/2026-07/affected-service-verification/backend/plan.md` | 任务与证据 |

## Verification (pre-merge)

### A. Skill-policy contract tests

`tdd-skip: skill-policy-static-contract — sangfor-writing-skills owns RED/GREEN; verify: bash scripts/test-compact-coordination-profile.sh`

| File | Change | Evidence |
|------|--------|----------|
| `scripts/test-compact-coordination-profile.sh` | modify | 新断言在规则修改前 RED，规则同步后 GREEN |
| `.claude/skills/sangfor-verification-before-completion/SKILL.md` | modify | 静态契约 + 定向内容审计 |
| `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md` | modify | 静态契约 + 模板字段审计 |
| `.claude/skills/sangfor-writing-plans/references/plan-body-sections.md` | modify | 静态契约 + standard 模板审计 |
| `.claude/skills/sangfor-writing-plans/SKILL.md` | modify | 计划门禁与自审命中 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | modify | entry 与 receipt 规则命中 |
| `.claude/skills/use-sangfor-sop/references/auto-entry-when-no-skill.md` | modify | entry 顺序命中 |
| `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md` | modify | Todo 前 impact-scope 命中 |
| `.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md` | modify | 生命周期 gate 命中 |
| `.claude/skills/use-sangfor-sop/references/cursor-tools.md` | modify | Cursor 新 scope 顺序命中 |
| `.claude/skills/references/evidence-and-verification-tiers.md` | modify | full tier 定义命中 |
| `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md` | modify | closeout 校验范围依据 |
| `hooks/sangfor-sop-session-start` | modify | bounded entry 输出测试 |
| `hooks/sangfor-sop-session-start.ps1` | modify | PowerShell bounded entry/source fallback 测试 |
| `hooks/cursor-sangfor-sop-entry.user-rule.md` | modify | bounded entry 内容契约 |
| `hooks/copilot-sangfor-sop-entry.instructions.md` | modify | bounded entry 内容契约 |

### AC / REQ traceability

| ID | Disposition |
|----|-------------|
| REQ-001, REQ-002 / AC-001 | Task 2 — 权威范围解析契约 |
| REQ-003, REQ-007 / AC-002 | Task 2 — 计划模板与可审计输出 |
| REQ-004, REQ-005 / AC-003 | Task 1–2 — fallback/权威入口静态契约 |
| REQ-006 / AC-004 | Task 2 — receipt 字段与失效条件 |
| AC-005 | Task 1 + Task 3 — RED/GREEN 与完整验证 |

### Full ship/pre-merge command set

```bash
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
```

## SOP execution envelope

### Task 0: 执行前重锚

- [x] 读取本计划、确认工作区起始无用户冲突改动，并记录 `skill-policy-static-contract` 路线。

### Task 3 (N+1): 整体复核

- [x] 自审完整 diff 与 REQ/AC 映射；REQ-001…REQ-007 均落在权威/模板/entry/receipt/test 面。
- [x] `review: not warranted — Markdown/Shell 流程契约，无认证、数据、公共 API、运行时或独立高风险切片`。

### Task 4 (N+2): Full verify

- [x] 候选状态已运行 `bash scripts/test-compact-coordination-profile.sh`、`bash scripts/test-migrate-zwd-to-zwd2.sh`、`git diff --check`，全部 exit 0；artifacts 收尾后对最终状态重跑并记录 receipt。

### Task 5 (N+3): Closeout、Memory 与 artifacts

- [x] 本地收尾范围已确认；用户未要求 commit/push/PR，未执行外部集成动作。
- [x] Memory L0 命中 `MEM-20260722-state-bound-verification-receipt`；STM 无候选；`memory-skip: canonical SOP 已承载本次规则`；artifacts 与平台 Todo 已对账。

## Task 1: 建立 affected-scope 失败契约

**Agent group:** `G1`
**Continuation:** `Task 2`
**Continuation rationale:** 测试与规则正文共享同一术语和文件上下文。
**Stop boundary:** 新断言未按预期失败或命中既有非预期语义。
**Review risk:** `default`
**Test route:** `verification-only — skill-policy-static-contract; gates: baseline assertion absent, deterministic Shell failure, no runtime semantics`

- [x] **Step 1:** Shell 契约测试已加入反向依赖传递闭包、affected services、fail-closed 全量回退、权威全仓入口、receipt 范围依据断言。
- [x] **Step 2:** 已运行 `bash scripts/test-compact-coordination-profile.sh`。
- [x] **Expected:** RED 命中：`FAIL: missing pattern 'impact-scope' in .claude/skills/sangfor-verification-before-completion/SKILL.md`。
- [x] **Step 3:** RED 发生在任何技能正文修改之前。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

## Task 2: 更新权威规则与兄弟面

**Agent group:** `G1`
**Continuation:** `Task 3 (N+1)`
**Continuation rationale:** 延续 Task 1 术语，完成单一规则链 GREEN。
**Stop boundary:** 发现仓库已有冲突的 affected 权威或需要引入具体构建工具。
**Review risk:** `default`
**Test route:** `verification-only — skill-policy-static-contract; gates: RED pinned by Task 1, bounded Markdown policy edit, exact GREEN command`

- [x] **Step 1:** verification 权威已加入 `impact-scope` 解析、反向传递闭包、全局门禁和 fail-safe fallback。
- [x] **Step 2:** compact/standard 模板、writing-plans、生命周期引用、四平台 bounded entry、tiers 与 finishing receipt 已同步。
- [x] **Step 3:** 已运行 `bash scripts/test-compact-coordination-profile.sh`。
- [x] **Expected:** GREEN：`PASS: compact coordination profile contract`；既有 subset ban/receipt 复用契约继续通过。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

## Deferred (explicit)

- 为具体 monorepo 实现 dependency graph/affected 命令生成器：由各项目仓库提供，不属于通用 SOP 文本契约。
- 修改项目 CI 或 pre-push hook：本次无代码变更。
