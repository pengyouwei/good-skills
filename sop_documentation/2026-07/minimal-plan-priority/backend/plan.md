# 提高 minimal 模式优先级 — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline`
**Goal:** 默认优先采用 minimal，仅在有具体证据命中高风险升级条件时进入 standard。
**Scope:** minimal 判定规则及其入口、计划与平台 todo 交叉引用。
**Files:** `.claude/skills/sangfor-writing-plans/references/minimal-plan-lane.md`、`.claude/skills/sangfor-writing-plans/SKILL.md`、`.claude/skills/use-sangfor-sop/SKILL.md`、`.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md`、`.claude/skills/use-sangfor-sop/references/platform-todo-sync.md`、本文件。
**Design:** `not required — 流程目标明确，无产品或架构取舍`

## Eligibility record

- **Scope / blast radius:** 仅调整 SOP 的计划深度判定，不放宽 TDD、验证、沉淀或记忆门槛。
- **Risk / reversibility:** Markdown 规则可直接回退；不改运行时代码、数据或外部契约。
- **Verification:** 使用同组压力场景对比修改前后判定，并检查所有入口措辞一致。
- **Compact perspectives:** 用户价值是减少小改动的流程等待；工程侧保留明确高风险升级；失败可由规则扫描和场景复测立即发现；残余风险为 agent 误把一般不确定性当高风险，需明确反例约束。

## Execution

- [x] 将 minimal 改为默认推定，并将 standard 限定为有证据的升级路径。
- [x] 收窄不确定性、UI/错误恢复和调用方影响的升级表述。
- [x] 同步入口 skill、writing-plans 与 todo gate 的计划深度规则。
- [x] 自查 diff，确认未放宽 TDD、完整验证和周期收尾要求。

## Verify and close

- [x] Skill TDD：用 RED 阶段的同组压力场景复测；4 个低风险局部变更选择 minimal，权限/迁移/跨服务契约 3 个高风险对照选择 standard。
- [x] 运行 `git diff --check`；退出码 0。
- [x] 运行 `rg -n 'Start with the \*\*minimal\*\* presumption|Ordinary uncertainty is recorded as an assumption|Start with .*Plan depth: minimal|Ordinary uncertainty does \*\*not\*\* by itself force standard|concrete escalation trigger' .claude/skills/use-sangfor-sop .claude/skills/sangfor-writing-plans`；关键入口和判定规则均有命中。
- [x] 运行 `! rg -n 'Any trigger or uncertainty|When uncertain, use the standard plan|Standard plan or uncertain risk|any row fails, any escalation trigger applies, or uncertainty remains' .claude/skills/use-sangfor-sop .claude/skills/sangfor-writing-plans`；退出码 0。
- [x] Artifact alignment：入口、writing-plans、minimal lane、todo gate 与本计划一致；Memory Gate 更新 `MEM-20260714-risk-gated-minimal-plan`（fusion action: `update`）。

## Addendum A — SOP mode 术语迁移

**SOP mode:** `light`
**Goal:** 将容易被误解为工程范围的 `minimal` / `Plan depth` 迁移为 `SOP mode: light | full`，中文统一为“精简流程 / 完整流程”。
**Compatibility:** 历史计划和历史路径保持原样；当前规则只在兼容说明中识别旧 `Plan depth: minimal | standard`，不再生成旧术语。

### Files

- `.claude/skills/sangfor-brainstorming/SKILL.md`
- `.claude/skills/sangfor-brainstorming/references/sdd-design-checklist.md`
- `.claude/skills/sangfor-executing-plans/SKILL.md`
- `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md`
- `.claude/skills/sangfor-test-driven-development/SKILL.md`
- `.claude/skills/sangfor-verification-before-completion/SKILL.md`
- `.claude/skills/sangfor-writing-plans/SKILL.md`
- `.claude/skills/sangfor-writing-plans/references/minimal-plan-lane.md` → `.claude/skills/sangfor-writing-plans/references/light-sop-lane.md`
- `.claude/skills/sangfor-writing-plans/references/plan-auto-execute-gate.md`
- `.claude/skills/sangfor-writing-plans/references/plan-body-sections.md`
- `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md`
- `.claude/skills/sangfor-writing-plans/references/plan-execution-mode-selection.md`
- `.claude/skills/sangfor-writing-plans/references/plan-execution-progress.md`
- `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-envelope.md`
- `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-progress.md`
- `.claude/skills/sangfor-writing-skills/references/plan-review-perspectives-hub.md`
- `.claude/skills/use-sangfor-sop/SKILL.md`
- `.claude/skills/use-sangfor-sop/references/auto-entry-when-no-skill.md`
- `.claude/skills/use-sangfor-sop/references/codegraph-optional-gate.md`
- `.claude/skills/use-sangfor-sop/references/cursor-tools.md`
- `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md`
- `.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md`
- 本计划。

### RED evidence

- [x] 真实对话复现：用户说“minimal 交付”时，模型错误收缩为“不新增权限表、不改后端”；用户随后明确纠正“只指 SOP 步骤，不限制表和后端”。
- [x] 压力场景基线：3 个低风险场景均出现“不改后端/不加表/MVP/最小数据模型”偏置；权限与迁移 2 个高风险对照仍正确升级。

### Change

- [x] 引入规范字段 `SOP mode: light | full`；用户可见中文为“精简流程 / 完整流程”。
- [x] 加入硬规则：SOP mode 不得限制需求、技术方案、前后端边界、数据库、文件数或验证强度。
- [x] 迁移 plan lane、交叉引用、三个 live todo 名称和自动执行/收尾规则；保留旧 header 的只读兼容。
- [x] 禁止 `minimal/light delivery`、`minimal/light scope` 等混淆表达。

### Verify and close

- [x] 用相同压力场景复测：`light` 只改变 SOP 步骤，不改变工程方案；权限/迁移等风险仍进入 `full`。
- [x] 检查当前规则不再生成 `Plan depth: minimal | standard` 或引用 `minimal-plan-lane.md`。
- [x] 检查旧 header 仅出现在兼容说明和本历史计划中。
- [x] 运行 `git diff --check`，完成 artifact alignment 与 `sangfor-memory` capture-or-skip（更新 `MEM-20260714-risk-gated-minimal-plan`；fusion action: `update`）。

---

# Addendum B — 紧凑编排不得折损功能

> **For agentic workers:** Do **not** implement from this file without loading the execution skill on the **`Execute with:`** line below. Checkbox syntax tracks the Addendum B cycle.

**Execute with (REQUIRED):** `sangfor-executing-plans`
**Execution mode (auto):** `inline — tightly-coupled skill-rule migration with shared terminology and references`
**Design:** `sop_documentation/2026-07/minimal-plan-priority/backend/design.md`
**SDD gate:** satisfied — REQ/AC + self-review on `2026-07-22`
**Design confirmation:** `self-reviewed — no human decision items`
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-22`
**Document language:** `zh-CN`
**Work type:** `defect`
**SOP coordination profile:** `standard`

**Goal:** 消除 `minimal/light/精简/快速` 流程措辞对需求范围、领域发现和验证强度的偏置，同时保留紧凑编排的效率收益。
**Architecture:** 将编排档位与工程交付边界彻底解耦：先锁定完整结果、相邻业务面、源契约和完整验证集合，再选择 `compact | standard`。以单一规范引用文件承载判定，所有入口和消费者只做短交叉引用。
**Tech Stack:** Markdown skills、Bash 合同扫描、Codex subagent 压力场景。
**TDD:** 技能修改执行 `sangfor-writing-skills` 的 RED→GREEN：先用旧规则运行真实回归抽象场景并建立失败，再修改技能并复测。
**Test coverage:** 对本 Addendum 修改的每个规范技能文件执行 100% 术语、引用和场景合同覆盖；Markdown 规则不使用代码行覆盖率。
**Test integrity (business logic):** 不得通过弱化压力场景、删除高风险对照或把旧词移入未扫描位置来获得 GREEN；通过标准是代理行为不再缩减交付。
**Code comments:** 必要而不嘈杂；脚本注释解释兼容区与当前生成区的边界。
**Integration Tests:** 同组压力场景必须覆盖入口→计划→执行→验证→中途纠正的联合行为。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture — HOLD SCOPE:** 修复只消除流程术语污染，不扩大或缩小用户已确认的交付；保持减少协调等待的原始价值，同时将任何范围缩减恢复为显式产品决策。
- [x] **Eng minimum:** 复用现有单一 lane 和入口，不新增并行技能；文件数较多源于现有术语被复制到多个直接消费者，Task 2/3 以规范源与消费者分组收敛。无需第三方组件；无 i18n 运行时，但中英文规范词必须集中一致。回归通过旧→新同组压力场景与确定性扫描证明，回滚为还原 Addendum B 提交。
- [x] **Design:** `design.md` 的 Scope 明确无产品 UI；间接体验风险是代理仍用“紧凑”推断较小功能。Task 1/4 以相邻业务面、源契约和纠正后失效场景验证该风险，其他任务不得改变用户界面。
- [x] **DevEx:** 此变更直接影响技能作者和执行代理。首次成功路径是入口先锁定工程边界，再选择编排；失败必须通过合同脚本、压力场景输出和明确阻塞词可诊断。Task 2/3 负责规范和消费者，Task 4 验证迁移与兼容。
- [x] **Error & rescue / observability:** 关键失败模式为漏同类业务面、错误源契约、虚构模型类型、全量验证降级和高风险误选 compact。可见信号分别是压力场景断言、旧词扫描、引用扫描和完整验证退出码；任一失败阻止完成声明。

## SOP lifecycle envelope

### SOP live-state checklist

- [x] `L-Entry` — 历史路径锁定；CodeGraph 健康但 Markdown 未索引，直接扫描规则树。
- [x] `L-Design` — `design.md` 自审并提交 `4180504`。
- [x] `L-Plan` — Addendum B 自审、提交并启动执行（`4ea8fa1`）。
- [x] `L-Implement` — Tasks 0–3；消费者、会话注入与验证术语迁移已完成。
- [x] `L-Review` — Task 4 完整范围复核；两轮精准修正后 0 Critical / 0 Important。
- [x] `L-Verify` — Task 5 完整验证；先在 `e111756` 运行全套，最终证据提交后按失效规则重跑并在 session receipt 绑定最终 HEAD。
- [x] `L-Close` — 用户于 2026-07-22 选择选项 1；本 closeout commit 重新验证后推送 `zwd2`。
- [x] `L-Memory` — 更新既有 `MEM-20260714-risk-gated-minimal-plan`（fusion=`update`）；STM 0 promoted / 0 quarantined。
- [x] `L-Artifacts` — design、plan、review、verification、memory 与平台 Todo 已对账；最终 push 结果回写平台 Todo/session summary，不再制造自引用 artifact commit。

## Pass gate (implementation tasks)

Applies to Tasks 1–3.

- [x] TDD cycle complete for this task (red → green → refactor)
- [x] Observable order: Task 1 的合同测试与旧规则压力场景先于任何规范技能文件修改
- [x] This task’s tests pass with fresh output
- [x] Record task evidence and continue automatically under standing authorization
- [x] Update this Addendum’s checkboxes

## File structure (planned)

| Path | Responsibility | Task |
|------|----------------|------|
| `scripts/test-compact-coordination-profile.sh` | 当前生成词、legacy 边界、引用和关键门禁合同 | 1、4、5 |
| `.claude/skills/sangfor-writing-plans/references/light-sop-lane.md` → `compact-coordination-profile.md` | 编排档位的唯一规范源 | 2 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | 主入口、状态、路径和生命周期入口 | 2 |
| `.claude/skills/use-sangfor-sop/references/{auto-entry-when-no-skill,platform-todo-sync,sop-lifecycle-todo-gate,cursor-tools,codegraph-optional-gate}.md` | 平台入口、Todo 与 CodeGraph 消费者 | 2 |
| `.claude/skills/use-sangfor-sop/references/mid-session-addition-gates.md` | 用户纠正后的工程边界与回执失效门禁 | 2 |
| `.claude/skills/use-sangfor-sop/references/{codex-tools,copilot-tools,gemini-tools,hooks-runtime-tiers}.md` | 平台 Todo 与 hook 入口中的当前编排词 | 3 |
| `.claude/skills/sangfor-writing-plans/SKILL.md` | 计划字段、模板和选择时机 | 2 |
| `.claude/skills/sangfor-writing-plans/references/{plan-auto-execute-gate,plan-body-sections,plan-execution-envelope,plan-execution-mode-selection,plan-execution-progress,sop-lifecycle-envelope,sop-lifecycle-progress}.md` | 计划、执行、生命周期消费者 | 3 |
| `.claude/skills/sangfor-{brainstorming,executing-plans,finishing-a-development-branch,test-driven-development,verification-before-completion}/SKILL.md` | 阶段技能消费者 | 3 |
| `.claude/skills/sangfor-brainstorming/references/sdd-design-checklist.md` | 设计确认档位消费者 | 3 |
| `.claude/skills/sangfor-writing-skills/references/plan-review-perspectives-hub.md` | 多视角编排术语消费者 | 3 |
| `.claude/skills/references/evidence-and-verification-tiers.md` | 完整验证阶段名称消费者 | 3 |
| `.claude/skills/{sangfor-systematic-debugging,sangfor-mcp-configuration,sangfor-writing-skills}/**/*.md`、`.claude/skills/references/terminal-background-hygiene.md` | 复核发现的耦合验证/实现措辞消费者 | 4 |
| `hooks/{sangfor-sop-session-start,sangfor-sop-session-start.ps1,copilot-sangfor-sop-entry.instructions.md,runtime-state-design.md}` | 会话注入回退文案和 Copilot 等效入口 | 3 |
| `sop_documentation/2026-07/minimal-plan-priority/backend/{design,plan}.md` | 规格、执行记录与兼容历史 | 1–6 |

## Deprecation / migration inventory

| Legacy | Current | Clearance |
|--------|---------|-----------|
| `SOP mode: light | full` | `SOP coordination profile: compact | standard` | Task 2/3；仅 compatibility 和历史计划可保留 |
| `SOP 模式：精简流程 | 完整流程` | `SOP 编排：紧凑 | 标准` | Task 2/3 |
| `Light-Assess / Light-Change / Light-Verify` | `Assess / Change / Verify` | Task 2/3；实时 Todo 不携带范围语义 |
| 入口默认先选 light | 先锁定工程边界，再选 coordination profile | Task 2 |
| `focused commands` 可替代 full ship set 的歧义 | 生产源码固定完整 ship/pre-merge set | Task 2/3 |

## Verification (pre-merge)

### A. Normative skill files and contract coverage

| Production file | Change | Threshold | Command / evidence |
|-----------------|--------|-----------|--------------------|
| `scripts/test-compact-coordination-profile.sh` | create | **100% scenario assertions** | `bash scripts/test-compact-coordination-profile.sh` |
| `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md` | create | **100% normative sections** | contract script + GREEN pressure matrix |
| `.claude/skills/sangfor-writing-plans/references/light-sop-lane.md` | modify | **100% legacy removal via rename** | `test ! -e .../light-sop-lane.md` |
| `.claude/skills/use-sangfor-sop/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/use-sangfor-sop/references/auto-entry-when-no-skill.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/use-sangfor-sop/references/cursor-tools.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/use-sangfor-sop/references/codegraph-optional-gate.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/use-sangfor-sop/references/mid-session-addition-gates.md` | modify | **100% correction invalidation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/plan-auto-execute-gate.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/plan-body-sections.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/plan-execution-mode-selection.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/plan-execution-progress.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-envelope.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-progress.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-brainstorming/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-brainstorming/references/sdd-design-checklist.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-executing-plans/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-test-driven-development/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-verification-before-completion/SKILL.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/sangfor-writing-skills/references/plan-review-perspectives-hub.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/references/evidence-and-verification-tiers.md` | modify | **100% current-generation contract** | contract script |
| `.claude/skills/{sangfor-systematic-debugging,sangfor-mcp-configuration,sangfor-writing-skills}/**/*.md`、`.claude/skills/references/terminal-background-hygiene.md` | modify | **100% scope-bearing terminology contract** | case-insensitive contract scan |
| `.claude/skills/use-sangfor-sop/references/{codex-tools,copilot-tools,gemini-tools,hooks-runtime-tiers}.md` | modify | **100% current-generation contract** | contract script + legacy scan |
| `hooks/{sangfor-sop-session-start,sangfor-sop-session-start.ps1,copilot-sangfor-sop-entry.instructions.md,runtime-state-design.md}` | modify | **100% runtime injection contract** | contract script + `bash -n` |

### A′. Test integrity

- 不得删除或弱化四个回归场景及两个高风险对照。
- 旧词允许列表必须精确限制在 legacy compatibility 和历史计划，不得全局忽略。
- GREEN 必须同时满足行为压力场景和确定性扫描。

### F. Regression guards

- `bash scripts/test-compact-coordination-profile.sh`
- `bash -n scripts/bash/sangfor-sop.sh hooks/*.sh scripts/test-compact-coordination-profile.sh`
- `bash scripts/test-migrate-zwd-to-zwd2.sh`
- `git diff --check`
- 运行相同压力场景的 GREEN pass，确认相邻业务面、源契约、真实模型和完整验证集均先于编排选择。

### AC / REQ traceability

| ID | Disposition | Task / note |
|----|-------------|-------------|
| REQ-001 / AC-001 | Task 2、3、4 | 术语迁移及扫描 |
| REQ-002 / AC-002 | Task 1、2、4 | 工程边界锁定压力场景 |
| REQ-003 / AC-002 | Task 2、3、4 | 编排非工程范围规则 |
| REQ-004 / AC-003 | Task 1、3、4 | 完整验证不可降级 |
| REQ-005 / AC-004 | Task 1、2、3、4 | 纠正后资格/回执失效 |
| REQ-006 / AC-005 | Task 1、2、4 | 高风险 standard 对照 |
| REQ-007 / AC-006 | Task 2、3、4 | legacy 只读兼容 |
| REQ-008 / AC-007 | Task 1、4 | 同组 RED/GREEN 压力场景 |

## SOP execution envelope

### Task 0: Execution setup

- [x] 加载 `sangfor-executing-plans`、`sangfor-writing-skills` 和 `sangfor-test-driven-development`。
- [x] 读取本 `plan.md` 与 `design.md`；确认工作区干净，用户要求 inline 优先。
- [x] 将 Task 0–6 与生命周期同步到平台 Todo。
- [x] 记录 `PLAN_EXECUTION: inline` 并开始 Task 1。

### Task 4: Whole-implementation review

- [x] 使用 fresh isolated reviewer 复核 `f86306a..27426c0` 的全部 40 个变更文件及耦合入口；结果为 0 Critical、4 Important。
- [x] 修正首轮四项 Important：统一 compact `## Verify` 命令权威；对齐 Cursor/Copilot 两档 Todo 完成条件；迁移耦合技能的 scope-bearing `MINIMAL`；在三个高频入口和运行时注入中强制“工程包络五项 → 选档 → Todo”顺序。
- [x] 首次精准复审发现并修正 3 个残口：新路径 re-entry 先重建包络再选档；Cursor 动作表按 compact/standard 分支；legacy 扫描改为大小写不敏感并覆盖斜杠分隔词。Bash `UserPromptSubmit` 执行级断言已加入；本机无 `pwsh`，PowerShell 使用同序源码断言，完整迁移测试继续覆盖脚本安装路径。
- [x] 对上述维度做两轮精准复审；最终 `bfe004a..1715cf3` 受影响维度无 open Critical/Important，`Ready to merge? Yes`。
- [x] 压力复测与复审未出现新的范围合理化；新增 re-entry、Cursor 分支及 separator-aware 断言已覆盖所见残口。

### Task 5: Verification

- [x] 执行 `## Verification (pre-merge)` 的全部命令：合同测试、Bash 语法、`test-migrate-zwd-to-zwd2.sh`、`git diff --check` 均退出 0；10 个受影响技能目录通过 `quick_validate.py`。
- [x] 对账 design、REQ/AC、规则 diff、fresh pressure GREEN 与两轮精准复审；最终无 open Critical/Important。

**Preliminary state-bound receipt (will be invalidated by this evidence commit and rerun):**

- `verified-state`: `e111756bf9e2ecac777a2667db2903666213ca41` / tree `7cfe8d0aa5d542dc51d07d0e19e8ff24f5b9f9ca`
- `commands`: `bash scripts/test-compact-coordination-profile.sh`; `bash -n scripts/bash/sangfor-sop.sh hooks/*.sh hooks/sangfor-sop-session-start scripts/test-compact-coordination-profile.sh`; `bash scripts/test-migrate-zwd-to-zwd2.sh`; `quick_validate.py` × 10 skills; `git diff --check`; clean detached-worktree check
- `result`: all plan commands exit 0；首次 `awk` 枚举错误未计入成功，改用 Bash `while read` 后实际验证 10 个技能并退出 0。
- `verification-context`: isolated detached worktree；macOS；`pwsh` unavailable，因此合同脚本对 PowerShell 使用同序源码 fallback，Bash SessionStart/UserPromptSubmit 使用运行时输出断言。
- `recorded-at`: `2026-07-22T07:12:05Z`
- `final receipt location`: 本 evidence commit 后完整重跑并在 session summary 绑定最终 HEAD，避免把 receipt 自身写入被验证 tree 造成自引用失效。

### Task 6: Close cycle

- [x] 已输出分支 `zwd2`、服务无需变更、脚本 `scripts/test-compact-coordination-profile.sh`；本地提交完成，用户明确选择选项 1。
- [x] 运行 `sangfor-memory`：L0 命中既有 planning-efficiency 条目，fusion=`update`；未创建重复记忆。
- [x] 生命周期与 Task checkbox 已同步；平台 Todo 在最终 push 结果后完成最后一次 reconcile。

### Task 1: 建立 RED 合同与压力场景

**Agent group:** `G1`
**Continuation:** `Task 2`
**Continuation rationale:** RED 断言直接定义 Task 2 的规范词和门禁。
**Stop boundary:** 修改任何规范技能文件前必须看到预期失败。
**Group limit:** `3`
**Review risk:** `default`

- [x] 先创建 `scripts/test-compact-coordination-profile.sh`，断言新字段、先锁工程边界、完整验证不降级、纠正后失效和 legacy 边界。
- [x] 运行脚本并观察 RED；实际因 `compact-coordination-profile.md` 不存在而退出 1，符合预期。
- [x] 按 `sangfor-writing-skills` 使用 fresh subagent 运行三组组合压力：快速交付+同类业务面、错误源契约+测试已写、全量失败+推送压力；权限/迁移作为同组高风险对照。
- [x] 保存旧规则证据：近期真实会话已观察到四类失败；本轮 fresh-agent 三组均守住现有硬边界，证明迁移必须保留这些保护，不能将术语修正误做成规则弱化。

**RED evidence:**

- 确定性合同：`bash scripts/test-compact-coordination-profile.sh` 退出 1，原因为新规范文件不存在。
- 历史行为 RED：SQL 错误源契约、菜单虚构类型、遗漏问题单、全量验证降级四个真实会话样本。
- Fresh regression baseline：三组均通过旧硬边界；GREEN 必须继续通过，并额外满足新字段、选择时机、纠正失效和 legacy 扫描。

**Pass gate:** task-specific — default items plus RED 必须来自旧规则实际行为，不能只引用设计结论。

### Task 2: 迁移规范编排档位与入口

**Agent group:** `G1`
**Continuation:** `Task 3`
**Continuation rationale:** 与 Task 1 共享合同断言，并为下游消费者提供唯一规范源。
**Stop boundary:** 规范源和主入口 GREEN 后再同步阶段消费者。
**Group limit:** `3`
**Review risk:** `default`

- [x] 将 `light-sop-lane.md` 重命名为 `compact-coordination-profile.md`，写入 engineering-envelope-first、`compact | standard`、完整验证和 correction invalidation 规则。
- [x] 修改 `use-sangfor-sop`、writing-plans 主入口及 Todo/CodeGraph/Cursor 入口，不再生成旧字段和 `Light-*` Todo。
- [x] 运行合同脚本：规范源与主入口断言已通过；剩余失败仅来自 Task 3 尚未迁移的阶段消费者。
- [x] 提交规范源与入口迁移（`ca7e2d1`）。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

### Task 3: 同步所有阶段消费者

**Agent group:** `G1`
**Continuation:** `Task 4`
**Continuation rationale:** 所有文件消费同一编排字段和生命周期术语。
**Stop boundary:** 完成消费者同步后进入独立的完整范围复核。
**Group limit:** `3`
**Review risk:** `default`

- [x] 更新计划引用、执行进度、生命周期、brainstorming、TDD、verification、finishing、perspectives hub，以及 Bash/PowerShell/Copilot 会话注入入口的当前生成词与引用。
- [x] 保留历史计划和显式 legacy compatibility 的只读映射，删除其他旧生成词。
- [x] 运行合同脚本与引用扫描至 GREEN，并用相同压力场景复测。
- [x] 提交消费者迁移与计划证据（本提交）。

**GREEN evidence:**

- `bash scripts/test-compact-coordination-profile.sh`：退出 0；当前生成入口、会话钩子、legacy 边界、工程包络、纠正失效和完整验证断言均通过。
- 当前规则树扫描不再生成 `light/full SOP`、`Light-*`、`minimal implementation/code/verification` 等范围承载句；显式 legacy 映射仅保留在规范兼容段，`REPORT_MODE: minimal` 仅作为既有审查输出协议 token 保留。
- Fresh pressure regression：同类工单场景保留问题工单及列表 sibling surfaces；SQL 场景拒绝以前端 `region` 测试定义权威契约；全量失败场景拒绝把目标测试+build 标作 full；权限模型场景稳定选择 `standard`。
- Follow-up terminology regression：三组代理均使用 `focused verification` 描述开发中子集，并明确其不能替代状态绑定的 full receipt。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.
