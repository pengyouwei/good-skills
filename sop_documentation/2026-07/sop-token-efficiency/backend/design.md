# SOP Token 效率优化设计

**Work type:** `other`  
**Document language:** `zh-CN`  
**Date:** 2026-07-22  
**Path context:** `sop_documentation/2026-07/sop-token-efficiency/backend`  
**Dialogue:** `collapsed`  
**Rationale:** 用户先要求审计近期会话中的 SOP token 浪费，随后明确要求“优化”。上一轮已经给出按优先级排序的改进方向，足以锁定本轮交付范围，无需重复询问。  
**Residual assumptions / open questions:** 无。  
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

### 问题与目标

近期 5 个新版 SOP 会话包含 34 条用户消息。按当前 hook 实际输出估算，`SessionStart` 与 `UserPromptSubmit` 合计注入约 202k tokens，约为助手可见输出的 10 倍。主要原因是首次会话注入完整 `use-sangfor-sop`、每次用户消息重复注入 auto-entry、Todo gate 和 Memory L0，以及每条 commentary 重复 Status/Path。

本轮目标是在不削弱 TDD 分类、验证凭据、危险操作和推送门禁的前提下，显著降低固定上下文与过程性回复开销。

### Product approaches

1. **仅瘦身 hooks：** 风险最低，但仍保留每条回复 Status 和只读任务虚拟路径，用户侧噪音未解决。
2. **平衡优化（采用）：** 同时瘦身 hooks、Status/Path 规则和进度同步语义，保留关键安全门禁。收益高，改动边界仍可通过契约测试覆盖。
3. **运行时状态引擎：** 让 hooks 根据会话状态动态拼装上下文。潜在收益更高，但需要新增持久状态和跨平台协议，复杂度不符合本轮目标。

### 成功标准

- `SessionStart` 不再携带完整 Skill、引用文件正文或 Memory L0 数据。
- `UserPromptSubmit` 只保留消息分类、产物先行、Todo 重锚和 push handoff 的短指针。
- Bash 与 PowerShell hook 输出有明确字节预算和一致契约。
- Status 每个用户回合最多出现一次；纯 Q&A/只读任务不再强制构造 design/plan 路径。
- 平台 Todo 表达阶段状态，`plan.md` 表达任务细节，避免每个细粒度步骤双写。

### Non-goals

- 不改变具体 Task 的 TDD-required / verification-only 分类规则。
- 不放宽 full verification、state-bound receipt、危险操作确认和部署清单要求。
- 不引入新的运行时状态文件、守护进程或第三方依赖。
- 不重构整个 Memory Palace；本轮只停止 hooks 主动灌入 L0 正文。

## Specification (SDD)

### Scope

**In scope:**

- Bash/PowerShell `SessionStart` 与 `UserPromptSubmit` 上下文生成。
- Cursor/Copilot 入口文案与核心 `use-sangfor-sop` Status/Path、Todo 同步规则。
- hook 文档、安装说明和契约测试。

**Out of scope:**

- TDD、验证、代码评审和部署安全规则本身。
- Memory LTM 数据结构、CodeGraph 实现及平台原生 token 计费。
- 已有历史会话的回溯改写。

### Requirements

- **REQ-001:** Session hooks **MUST NOT** 内嵌完整 `use-sangfor-sop/SKILL.md`、auto-entry 正文、Todo gate 正文或 Memory Palace map/index 行。
- **REQ-002:** Bash 与 PowerShell 的 `SessionStart` 额外上下文 **MUST** 不超过 4,000 UTF-8 bytes；`UserPromptSubmit` 额外上下文 **MUST** 不超过 2,000 UTF-8 bytes。
- **REQ-003:** 精简上下文 **MUST** 保留按需加载 `use-sangfor-sop`、工程包络、compact/standard 编排、五类消息重入、产物先于生产修改和 push handoff 的指针。
- **REQ-004:** Memory L0 **MUST NOT** 随 SessionStart/UserPromptSubmit 自动注入；上下文 **SHOULD** 仅在记忆可能影响任务时提示调用 `sangfor-memory` 做渐进检索。
- **REQ-005:** SOP Status **MUST** 限制为每个用户回合首次有意义回复一次，只有 Path/Mode 实际变化时才可在同一回合再次出现；纯 Q&A、只读报告和工具进度 **MAY** 省略 Status。
- **REQ-006:** 不产生或更新 `design.md` / `plan.md` 的 Q&A、只读审计和状态查询 **MUST** 允许 `Path: context-only`，且不得要求虚构 canonical artifact path。
- **REQ-007:** 平台 Todo **MUST** 作为实时阶段轨道，`plan.md` **MUST** 作为详细任务与验证证据的单一持久记录；仅在阶段变化、范围变化和最终 reconcile 时要求双边同步。
- **REQ-008:** Unix 与 Windows hook **MUST** 保持语义等价，并由自动测试校验必备 token、禁止内容、输出预算与 JSON 结构。
- **REQ-009:** TDD 分类、full verification、state-bound receipt、危险操作和部署 handoff 规则 **MUST** 保持有效。

### Acceptance criteria

- **AC-001 (REQ-001, REQ-004):** 运行两类 Bash hook 后，输出不包含 Skill 正文标志、`Palace map excerpt`、active memory row 或引用文件整段内容。
- **AC-002 (REQ-002):** 契约测试直接测量 Bash 运行时输出字节数；PowerShell 可用时测量运行时输出，否则对等校验源码中的预算合同。
- **AC-003 (REQ-003):** SessionStart 与 re-entry 输出按场景包含精简后的必备安全 token，并保持工程包络字段顺序。
- **AC-004 (REQ-005, REQ-006):** 规则扫描确认不再存在 “Status is mandatory on every reply”“Path n/a forbidden且只能 pending/locked”等旧硬约束，并存在 `context-only` 合同。
- **AC-005 (REQ-007):** Todo 同步文档明确只在阶段/范围/最终 reconcile 同步，取消每个细粒度步骤同回合双写要求。
- **AC-006 (REQ-008):** Bash 语法、PowerShell 合同、compact coordination、安装迁移与 `git diff --check` 全部通过。
- **AC-007 (REQ-009):** 关键安全规则扫描仍能命中 TDD route、full verify receipt、push 前部署清单和 destructive-action 边界。

### Non-functional requirements

- hook 不新增 Python、Node、jq 或网络依赖。
- hook 缺失 skill 安装时继续 fail-open，输出可操作的短提示。
- 文本预算以 UTF-8 bytes 为可移植判据；token 降幅作为观测指标，不作为跨模型精确合同。

### Edge cases, constraints, assumptions

- Windows PowerShell 运行时可能不可用；测试必须保留源码级对等 fallback。
- 首个用户提示可能同时触发 SessionStart 与 UserPromptSubmit，因此两个输出叠加后仍需保持小体积。
- 平台原生 skill 发现机制不同；hook 只给加载指针，不假定某一种工具名。
- `context-only` 不能被实现任务用来绕过应有的设计、计划或 Todo。

## Phase 2 — Technical approach

### Technical approaches

1. **内联短常量（采用）：** Bash 与 PowerShell 各自维护两个短上下文常量，契约测试保证语义和预算一致。实现直接、无新依赖。
2. **共享 Markdown 模板：** hooks 读取一个公共短模板。可减少文案重复，但跨安装路径和事件差异仍需分支，失败面更大。
3. **动态上下文构建器：** 根据 repo、Memory、Todo 状态动态拼装。需要新状态协议，超出本轮范围。

### 结构与数据流

```mermaid
flowchart LR
    E["SessionStart / UserPromptSubmit"] --> H["短 hook 指针"]
    H --> S["按需加载 use-sangfor-sop"]
    S --> C{"任务类型"}
    C -->|"Q&A / read-only"| O["context-only，无产物轨道"]
    C -->|"修改行为或交付"| P["工程包络 + compact/standard"]
    P --> T["阶段 Todo"]
    P --> D["plan.md 详细任务与证据"]
    S --> M["仅相关时渐进 Memory recall"]
```

### Components

- `hooks/sangfor-sop-session-start`：删除 Skill/引用/Memory 正文读取，输出两类短常量。
- `hooks/sangfor-sop-session-start.ps1`：与 Bash 保持相同合同。
- `.claude/skills/use-sangfor-sop/SKILL.md`：调整 Status、Path 和同步规则。
- `references/platform-todo-sync.md`、`mid-session-addition-gates.md`、平台入口文案：消除相互矛盾的旧硬句。
- `scripts/test-compact-coordination-profile.sh` 及必要的新合同断言：加入字节预算、禁止内容和安全保留项。

### Interfaces and contracts

- hook JSON 外形保持不变：Claude/Codex 使用 `hookSpecificOutput.additionalContext`，Cursor 使用 `additional_context`，Gemini 保持 `SessionStart` 事件名。
- manifest 事件集合不变，不要求用户重新配置 hook 类型。
- 无外部 API、数据格式或部署服务变更。

### Failure handling and rollback

- skill 未安装时输出一条短错误提示并正常退出，不灌入文件读取错误全文。
- 任一平台超过预算、缺少安全 token 或重新出现禁止正文时，契约测试失败。
- 回滚只需恢复 hook 与规则提交；不涉及用户数据迁移。

## Decisions

- 采用平衡优化，不做运行时状态引擎。
- 预算以 hook 完整 JSON 输出的 UTF-8 bytes 测量，避免依赖模型 tokenizer。
- 保留安全门禁，优先删除重复正文和过程性状态，而不是缩减工程验证。
- 本轮不改变 Memory capture-or-skip 的完成语义，只停止每条消息自动注入 L0。

## Open questions

无。

## Addendum — 第二批运行时 token 效率优化（2026-07-22）

**Dialogue:** `collapsed`
**Rationale:** 用户基于第二轮 6 个近期会话、44 条用户消息的量化审计明确要求继续优化；审计已经给出优先级和可执行边界，无额外人类决策项。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis supplement

第一批已将 re-entry hook 降至约 899 字符，但完整入口 Skill、冲突 reference、无条件 Memory 闭环、代理等待和大工具输出仍形成放大成本。6 个样本中 Skill 相关读取输出约 214 万字符；非工程文案任务仍读取约 3 万字符入口 Skill；ES 审计产生 87 次 `wait_agent`。本增量优先消除这些固定或重复成本。

采用“短入口 + 按任务路由”的方案：非工程对话不进入工程 SOP；工程入口只保留决策与硬安全边界，细节按阶段读取；Q&A/只读不重读 plan、不同步 Todo、不触发 Memory 收尾；代理和工具输出采用成本门。暂不合并全部 Skill 或引入运行时状态引擎。

### Specification (SDD) supplement

#### Scope

**In scope:** `use-sangfor-sop` 入口体积与触发边界；Q&A/只读 re-entry；Todo gate；Memory cycle-close 适用范围；subagent 调度/等待规则；工具输出预算；compact artifact 体积指导及对应契约测试。

**Out of scope:** 删除或合并整个 Skill 目录；平台生成的系统 prompt；模型缓存/计费实现；业务代码 TDD、full verification、危险操作和部署授权规则。

#### Requirements

- **REQ-010:** `use-sangfor-sop/SKILL.md` **MUST** 不超过 8,000 UTF-8 bytes，并作为按阶段加载的路由入口；正文不得复制各阶段完整规则。
- **REQ-011:** 纯文案、翻译、摘要、一般知识问答和不改变仓库/外部状态的只读报告 **MUST NOT** 启动工程 artifact、Todo、CodeGraph 或 Memory 闭环；已有工程周期中的纯 Q&A **MUST NOT** 重读 plan 或同步 Todo，除非该消息恢复执行或改变状态。
- **REQ-012:** `auto-entry-when-no-skill.md`、`mid-session-addition-gates.md`、`sop-lifecycle-todo-gate.md` 与 `platform-todo-sync.md` **MUST** 对 Q&A/只读保持一致：无 Status、无 plan re-anchor、无 Todo 调用。
- **REQ-013:** `sangfor-memory` 的强制 cycle-close **MUST** 限于 artifact-backed、行为/契约/交付变化或产生已验证可复用经验的工程周期；纯 Q&A/只读审计 **MUST** 隐式 skip，且不得为 skip 加载完整 Memory policy。
- **REQ-014:** subagent **MUST** 仅用于可独立并行且预期收益超过上下文/协调成本的任务；文件查找、符号定位和低风险短任务 **MUST** 默认 inline；同一代理连续两次等待无新进展后 **MUST** regroup、转 inline 或中止，不得无限轮询。
- **REQ-015:** 常规 shell/读取工具输出预算 **SHOULD** 不超过 8,000 tokens；超过 12,000 **MUST** 有明确必要性。不得在一个调用中批量输出多个完整 Skill、plan 或大日志；应先定位再定向读取。
- **REQ-016:** compact artifact **SHOULD** 只保存任务特有事实，避免重复全局门禁；推荐 `design.md` ≤120 行、`plan.md` ≤100 行，超限时应说明标准升级或不可压缩原因。
- **REQ-017:** TDD 路由、full-verify receipt、危险操作保护、artifact-before-production 和 push handoff **MUST** 保持有效。

#### Acceptance criteria

- **AC-008 (REQ-010):** 契约测试测量入口 Skill 字节数 ≤8,000，并确认仍包含工程触发、五类 re-entry、artifact/Todo、TDD、full verify、Memory 条件门和 push handoff 指针。
- **AC-009 (REQ-011–013):** 静态/场景合同确认非工程任务及纯 Q&A 不加载工程链、不读 plan、不调用 Todo、不加载 Memory；恢复执行仍需 re-anchor。
- **AC-010 (REQ-014):** 代理 Skill 明确 inline 默认、禁止 lookup delegation 以及“两次无进展等待”退出条件。
- **AC-011 (REQ-015):** 入口规则明确 8K/12K 输出预算和先定位后读取，压力场景不会批量读取完整 Skill。
- **AC-012 (REQ-016):** compact profile 包含 artifact 行数指导及引用优先规则。
- **AC-013 (REQ-017):** 既有安全扫描与完整命令集继续通过。

### Phase 2 — Technical approach supplement

- 将 `use-sangfor-sop/SKILL.md` 重写为短路由器：触发边界、re-entry、工程包络、阶段 Skill 表、Status、资源预算和收尾硬门禁；细节保留在现有 references/phase skills 中按需读取。
- 同步修正 `auto-entry-when-no-skill.md`、`mid-session-addition-gates.md`、`sop-lifecycle-todo-gate.md`、`platform-todo-sync.md` 的 Q&A 分支，消除互相覆盖。
- 在 `sangfor-memory` 主 Skill 与 policy 中增加非工程隐式 skip；工程 closeout 行为不变。
- 在 parallel/subagent Skill 中加入收益门、lookup 禁止项和无进展等待上限；在 compact profile 中加入 artifact 预算。
- 先扩展现有 shell 契约形成 RED，再实施规则改动；不使用额外 subagent，避免为验证优化再制造协调成本。

### Decisions supplement

- 优先解决 P0/P1 固定成本；Skill catalog 合并和所有 phase Skill 全量瘦身留待有独立测量后处理。
- 入口 8,000 bytes 是兼顾可发现性与硬门禁的上限，不等同于每个阶段 reference 的总预算。
- 资源预算是默认行为；确有必要的大日志或完整文件读取允许带理由突破，不影响正确性优先级。

## Addendum — subagent 上下文隔离与任务包预算（2026-07-22）

**Dialogue:** `collapsed`
**Rationale:** 用户在量化审计后明确要求优化 subagent 完整上下文浪费；目标、默认策略和例外边界均已由本轮分析确定。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis supplement

最近 10 次 subagent 启动中，9 次使用 `fork_turns="none"`，唯一一次 `all` 将父会话消息体从隔离样本均值约 23,395 chars 放大至 199,703 chars；首轮未缓存输入由均值约 5,820 增至 11,728 tokens。该任务随后 8 次工具调用中有 7 次读取 Skill，Skill 输出占工具输出约 94.4%。因此完整父历史既不是实现/审查的必要输入，也会携带过期指令、图片和重复 SOP，损害独立性。

采用“隔离启动 + controller 组装任务包 + 文件按需读取”的方案。相关任务优先复用同一 agent 摊薄平台固定启动上下文；缺失信息通过 `NEEDS_CONTEXT` 精确补充，不用 `all` 兜底。暂不修改平台固定 system/tool catalog，也不引入自动会话摘要服务。

### Specification (SDD) supplement

#### Scope

**In scope:** parallel/subagent 调度规则；implementer/reviewer prompt；计划执行模式选择；Codex `fork_turns` 与等价平台隔离参数；任务包字段；子代理 Skill/SOP 加载边界；契约测试。

**Out of scope:** 平台固定 system/developer/tool catalog；模型缓存计费；自动压缩父会话；改变 TDD、验证、安全或用户显式 delegation 权限。

#### Requirements

- **REQ-018:** 新 implementer、investigator 和 reviewer **MUST** 默认不继承父会话历史；Codex **MUST** 使用 `fork_turns="none"`，具有等价能力的平台 **MUST** 使用 `fork_context=false` 或隔离模式。
- **REQ-019:** 仅当最近用户纠偏的原文不可安全压缩时 **MAY** 使用有界 `fork_turns="1"`–`"3"`；`fork_turns="all"` **MUST NOT** 用于代码实现、文件检索或独立审查，只有“完整对话本身是唯一 source of truth”且记录理由时才允许。
- **REQ-020:** controller **MUST** 发送自包含但最小的任务包：目标/当前 Task、指定路径或 git range、约束与 source contract、已分类 test route、精确验证命令、停止边界、期望回报。不得粘贴完整 plan/design、diff、日志或对话历史。
- **REQ-021:** subagent **MUST NOT** 重新进入通用 `use-sangfor-sop`、Path/Status、platform Todo、planning 或 Memory 流程；父任务包是该 worker 的编排合同。仅当任务包明确指定角色 Skill，或遇到未覆盖的专业决策时，才按需加载一个相关 Skill/reference。
- **REQ-022:** controller 已完成 test-route 分类时，任务包 **MUST** 直接提供 `TDD-required` 或完整 `tdd-skip` 合同；worker 执行该合同，不得为重新分类而加载完整 planning/TDD Skill。遇到语义变化或合同不适用时返回 `NEEDS_CONTEXT`。
- **REQ-023:** 需要完整系统/会话理解、共享状态或大范围探索的工作 **MUST** 留在 controller inline，不能以继承完整历史代替合理的任务边界。
- **REQ-024:** 同组相邻任务满足既有 continuation gate 时 **SHOULD** 复用同一 agent；不得为每个小 Task 重付固定启动上下文。
- **REQ-025:** 用户显式要求 subagent 仍然有效；上下文隔离不得削弱 TDD order、独立审查、full verification、危险操作和 push 授权门禁。

#### Acceptance criteria

- **AC-014 (REQ-018–019):** 契约测试确认调度与 review 规则包含 `fork_turns="none"`/`fork_context=false` 默认、`1`–`3` 有界例外，并禁止实现/review 使用 `all`。
- **AC-015 (REQ-020):** implementer prompt 定义紧凑任务包必备字段，并禁止完整 plan/design/diff/log/chat 粘贴。
- **AC-016 (REQ-021–022):** worker 合同明确跳过通用 SOP/Status/Todo/Memory 与重复 test-route 分类，只按任务包执行，缺口返回 `NEEDS_CONTEXT`。
- **AC-017 (REQ-023–024):** parallel/subagent 与 execution-mode 规则将“需要完整上下文”路由 inline，并保留同组 agent continuation。
- **AC-018 (REQ-025):** 既有 compact contract、迁移测试和安全 token 扫描继续通过。

### Phase 2 — Technical approach supplement

- 在 `sangfor-dispatching-parallel-agents` 和 `sangfor-subagent-driven-development` 的 dispatch 边界加入统一 context policy，避免每个示例自行决定继承模式。
- 压缩 implementer prompt：controller 传当前 Task 的 task packet，不传整份 artifact；worker 不重跑父级 SOP/plan/Todo/Memory/test-route 选择。
- 在 code review 调度与模板中写明 Codex `fork_turns="none"`，保持 reviewer fresh-context 合同。
- 在 plan execution mode 规则中把“需要完整系统上下文”设为 inline 信号，并将 isolated task packet 作为 subagent 模式的前置自检。
- 扩展现有 shell 契约先形成 RED，再就地修改 Skill/prompt；不使用 subagent 做本轮压力测试，因为历史会话已提供可复现失败证据。

### Decisions supplement

- 隔离是默认，缺上下文时精确补充；不以完整继承预防未知问题。
- reviewer 的独立性优先于“方便理解历史”，因此 review 永不使用 `all`。
- 平台约 17K 首轮固定上下文当前不可由仓库规则消除，必须通过少 spawn、复用相关 agent 和足够大的任务粒度摊薄。

## Addendum — Skill 误触发与收尾重试去重（2026-07-22）

**Dialogue:** `collapsed`
**Rationale:** 用户提供了失败推送后的实际截图，并明确要求优化无意义 Skill 加载，同时指定使用 SOP 安装脚本刷新运行时 Skill 目录；范围和执行方式均已确定。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis supplement

近期 19 个 Codex 任务日志中，18 个读取过 Skill，11 个在同一任务重复读取同一 Skill。截图任务在已完成验证和部署清单后，因远端连接失败而多次重读 `use-sangfor-sop`、`verification-before-completion`、`finishing-a-development-branch`、Memory Skill 及其 policy/retrieval reference。根因是 push 同时命中两个收尾 Skill、Memory 没有可复用的周期收据、重推没有未变化快速路径，以及若干 description/`REQUIRED` 语句覆盖过宽。

采用“单一收尾入口 + 可复用 closeout receipt + 精确触发描述”的方案。首次收尾仍验证完整命令集、输出部署清单并完成一次 Memory gate；仅当同一任务内 push 因远端/网络失败且 branch、HEAD/tree、worktree、目标远端和收据均未变化时，允许直接重试。运行时目录通过仓库 `scripts/bash/sangfor-sop.sh install codex` 刷新；当前任务已经注入的 Skill catalog 快照不宣称热更新。

### Specification (SDD) supplement

#### Scope

**In scope:** 入口、验证、分支收尾、Memory、Skill authoring、debug/review/worktree/execution 的触发与级联规则；compact 契约测试；Codex 运行时 Skill 安装与读回核验。

**Out of scope:** 删除顶层 Skill、平台系统 prompt、对当前已启动任务强制热刷新 Skill catalog、改变首次 full verification、部署清单、push 授权或危险操作门禁。

#### Requirements

- **REQ-026:** `git push` 首次收尾 **MUST** 由 `sangfor-finishing-a-development-branch` 单一入口拥有；只有 full-verify receipt 缺失或失效时才加载 `sangfor-verification-before-completion`，不得仅因 push 同时预加载两者。
- **REQ-027:** 首次收尾 **MUST** 记录可复用 closeout receipt，至少绑定 branch、HEAD/tree、worktree clean、push target、full-verify、deployment handoff 和 Memory gate 状态。
- **REQ-028:** 同一任务内仅因网络/远端瞬态错误失败的已授权 push，在 closeout receipt 全部字段未变化时 **MUST NOT** 重载入口、验证、收尾或 Memory Skill；**MUST** 先做轻量 Git 状态校验，并在每次实际 push 前重新展示已绑定的部署清单。任一字段变化 **MUST** 回到首次收尾路径。
- **REQ-029:** Memory capture-or-skip **MUST** 每个合格工程周期最多执行一次；已有有效 `memory-gate: satisfied` 时，push 重试和最终结果汇报不得再次加载 Memory policy/retrieval。
- **REQ-030:** Skill descriptions **MUST** 描述精确触发边界并显式排除常见误触发：预期 TDD RED 不是 debugging、普通任务完成不是 code review、只读/流程文档维护不是 behavior brainstorming、已授权未变化重推不是新的 branch finishing。
- **REQ-031:** `writing-skills` **MUST NOT** 通过 `REQUIRED BACKGROUND` 强制全文加载通用 TDD Skill；Skill 文档测试由自身 pressure/static RED→GREEN 合同负责，只有同时修改软件实现语义时才进入通用 TDD Skill。
- **REQ-032:** execution、subagent 和 worktree 集成段 **MUST NOT** 无条件要求 worktree、review 或 finishing；应沿用入口的风险/状态谓词按需加载。
- **REQ-033:** Codex 运行时 Skill 目录 **MUST** 使用仓库安装脚本刷新，并验证安装目标解析到当前仓库 `.claude/skills` 且关键 description 与源文件一致。
- **REQ-034:** 上述去重 **MUST NOT** 削弱首次 full verification、state-bound invalidation、部署 handoff 顺序、push 授权、CI/pre-push hook 或危险操作保护。
- **REQ-035:** 安全扫描范围 **MUST** 从任务的权威变更面与源码边界推导，**MUST NOT** 用 Markdown/Shell/PowerShell 等扩展名白名单代替覆盖范围；仓库中的 Go、TypeScript 或其他业务源码必须按实际范围纳入。
- **REQ-036:** 第三方 vendor/generated/minified 资产只有在能证明其未修改、非权威且不承载本次实现时 **MAY** 按精确路径排除；若资产被修改或本身是权威实现，则 **MUST** 直接扫描，或由对应生成器/构建验证覆盖。

#### Acceptance criteria

- **AC-019 (REQ-026–029):** 契约测试确认首次收尾单入口、缺失/失效 receipt 才加载 verification、closeout receipt 字段完整、未变化重推零 Skill reload、Memory once-per-cycle，且每次 push 前仍展示 handoff。
- **AC-020 (REQ-030–032):** 静态触发矩阵覆盖 expected RED、普通完成、只读流程维护、重推、worktree/review/finish 条件加载，并禁止旧无条件级联语句。
- **AC-021 (REQ-033):** `bash scripts/bash/sangfor-sop.sh --lang zh install codex` 成功，安装路径与源目录解析一致，安装后的入口与收尾 description 读回匹配。
- **AC-022 (REQ-034):** 完整 compact、迁移、语法、diff 与安全 token 验证继续通过。
- **AC-023 (REQ-035–036):** 契约禁止以扩展名白名单收窄安全扫描，要求按权威范围覆盖任意源码类型，并仅允许有证据的精确第三方资产排除。

### Phase 2 — Technical approach supplement

- 将 `use-sangfor-sop` 的完成路由改为 finishing 单入口；verification 作为 receipt 缺失/失效时的条件子流程。
- 在 finishing 定义 closeout receipt 和 unchanged retry fast path；Memory gate 结果成为 receipt 字段，失败 push 不重复 cycle close。
- 精确收窄 brainstorming、debugging、review、verification、finishing 的 frontmatter description，并清理 writing-skills、executing-plans、subagent/worktree 中会触发全文加载的无条件措辞。
- 扩展现有 shell 契约，以截图和近期日志作为行为 RED；先观察静态合同失败，再修改 Skill。
- 完整验证后调用 SOP Bash 安装器刷新 Codex；通过 `readlink`、文件比较和 description 读回验证安装，不假设当前任务的 Skill catalog 热刷新。

### Decisions supplement

- 快速路径只适用于同一任务、已授权、远端/网络失败且状态完全未变化；跨任务或状态不明时不复用。
- 每次实际 push 前的部署清单仍需展示，复用的是内容和门禁结果，不是跳过用户可见 handoff。
- 本轮先处理高频触发和级联，不拆分 200–600 行 Skill 正文；正文拆分待运行时频率下降后按收益排序。

## Addendum — 新会话运行时漂移与可执行资源预算（2026-07-23）

**Dialogue:** `collapsed`
**Rationale:** 用户要求基于更新后的 Codex/Cursor 新会话审计继续优化；运行时差异、量化证据和优先级已在上一轮分析中明确。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `self-reviewed — no human decision items`

### Specification (SDD) supplement

- **REQ-037:** 共享 Skill 或平台入口修改后，部署验证 **MUST** 刷新所有当前活跃平台的复制型入口，并比较入口正文；Skill symlink 一致 **MUST NOT** 作为 Cursor/Copilot 指针已更新的证据。
- **REQ-038:** Cursor 的纯 Q&A/read-only 请求和带显式 isolated task packet 的 delegated worker **MUST NOT** 加载全局 `use-sangfor-sop`、mid-session gate、父 plan/Todo/Memory；直接发起的工程任务仍走完整入口，**MUST NOT** 仅凭 worktree 路径绕过。
- **REQ-039:** shell/read 调用默认 **MUST** 显式限制 `max_output_tokens <= 8000`；超过 12000 **MUST** 在调用前记录 correctness need。一次调用 **MUST NOT** 拼接读取多份完整 Skill、plan、diff 或日志。
- **REQ-040:** Codex 与 Cursor 入口 **MUST** 暴露轻量 `entry-revision`；活跃周期只在 revision 改变时重载入口一次，**MUST NOT** 因消息数、等待或普通 re-entry 重载。

### Acceptance criteria supplement

- **AC-024 (REQ-037):** 安装器刷新 Codex 与 Cursor；运行时 Skill symlink、Cursor instruction 正文和两端 revision 均与仓库一致。
- **AC-025 (REQ-038):** 静态契约覆盖 Cursor read-only 与 delegated task-packet 短路，并禁止旧“每条消息运行/定期重读完整 gate”措辞。
- **AC-026 (REQ-039–040):** 契约要求显式输出预算、单次完整文档边界和 revision-change-only reload；SessionStart/UserPromptSubmit 体积预算继续通过。

### Decisions supplement

- 不重复增加 `fork_turns=all` 或连续等待的同义规则；现有合同已充分，旧长会话通过 revision-change-only 一次刷新解决。
- delegated 绕过只认显式 task packet，不根据目录名、worktree 或短任务推断，避免漏掉真正需要完整 SOP 的工程会话。

## Addendum — 委派任务所有权与终态回报（2026-07-23）

**Dialogue:** `collapsed`
**Rationale:** 用户确认将 subagent 从“controller 分步驱动”调整为“worker 端到端拥有任务”，并明确禁止完整历史继承、轮询式等待和成功任务的主线程重复接管。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `resolved — 用户确认四项委派约束，2026-07-23`

### Specification (SDD) supplement

- **REQ-041:** 所有新 subagent **MUST** 使用隔离上下文；Codex `fork_turns="all"` **MUST NOT** 在任何委派场景使用。默认 `fork_turns="none"`；确需保留用户原文时，由任务包摘录必要原文，不得改用完整历史。
- **REQ-042:** controller **MUST** 一次性下发可独立交付的任务包。worker 自主完成调查、实现、测试、任务范围审查、修复、复验和终态回报；需要独立审查时由 worker 在自己的任务树内创建 reviewer 并闭环修复。
- **REQ-043:** controller **MUST NOT** 通过连续 `wait`、commentary 追踪、逐 Task `CONTINUE` 或中间审查来微操 worker；除 `attention_required` 外，仅消费 `completed`、`failed` 或 `blocked` 终态。等待次数应与已委派任务数同阶，而不是与中间进度事件同阶。
- **REQ-044:** 任务包使用逻辑所有权和权威 impact-scope，不得用文件白名单限制 worker。相关内容包含调用/被调用链、反向依赖、同域 sibling、测试、配置、协议/生成物、运行时/部署和文档；只有扩展面与另一活跃任务所有权冲突时才暂停协调。
- **REQ-045:** worker 成功前，controller **MUST NOT** 重做其调查、实现、测试或任务范围审查。仅 worker 返回 `failed`，或 `blocked` 且 controller 解决阻塞后仍无法由原 worker继续时，controller 才可接管；全局完整审查阶段可处理跨任务集成问题。
- **REQ-046:** 委派任务终态收据 **MUST** 包含状态、影响范围、变更、验证、任务范围审查、开放风险/阻塞和必要的提交信息；成功收据必须足以让 controller 直接进入集成与全局验证，不再复读 worker 工作历史。
- **REQ-047:** 上述所有权模型 **MUST NOT** 限制为最初命名文件，也不得削弱完整 impact-scope、TDD 顺序、风险触发审查、full verification 或危险操作/推送授权。

### Acceptance criteria supplement

- **AC-027 (REQ-041):** 契约禁止所有委派 Skill/prompt 中的 `fork_turns="all"` 例外，并要求默认 `fork_turns="none"`。
- **AC-028 (REQ-042–043):** subagent Skill 和 implementer prompt 明确 worker 端到端闭环、可在自身任务树内审查修复、仅终态/attention 回报，并禁止 controller 逐 Task continuation 与重复 polling。
- **AC-029 (REQ-044, REQ-047):** 任务包以逻辑所有权和 impact closure 定义相关范围，禁止“只读命名路径”“不得改其他文件”等文件白名单式约束。
- **AC-030 (REQ-045–046):** controller takeover 仅在失败/无法恢复阻塞或全局审查跨任务问题时发生；成功终态收据字段完整。

### Decisions supplement

- 委派粒度从单个 plan Task 提升为可独立交付的任务单元；多个紧密相邻 Task 可一次性归属同一 worker。
- 主线程保留任务拆分、所有权冲突协调、集成、全局审查与 full verification，不重复执行 worker 已成功闭环的局部工作。
- `attention_required` 只用于缺失权限/凭据、人类决策或所有权冲突；普通发现、局部修复和 reviewer 反馈由 worker 自行闭环。

## Addendum — TDD 触发收敛与验证分层（2026-07-23）

**Dialogue:** `collapsed`
**Rationale:** 用户从当前会话观察到 Skill/流程规则修改仍被标记为 `TDD-required`，并要求无需交互直接降低 TDD 仪式成本，同时明确验证不能减少。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `resolved — 直接修改；TDD 降级不等于取消验证，2026-07-23`

### Specification (SDD) supplement

- **REQ-048:** `sangfor-test-driven-development` **MUST** 仅在已判定为 test-first 的生产行为切片加载；`writing-plans`、worker 和入口 **MUST NOT** 为每个 Task 的常规分类预加载完整 TDD Skill。
- **REQ-049:** 测试策略采用三档：`test-first`（先观察失败）、`test-required`（必须补充/更新自动测试但不强制先失败）和 `verification-only`（无新增产品语义，执行确定性验证）。每个实现切片选择一档，但只有 `test-first` 触发 TDD Skill。
- **REQ-050:** `test-first` 限于失败先行有明显缺陷发现价值的场景：缺陷复现、未固定的新业务分支/算法/验证或错误语义、安全/权限/并发/一致性、迁移/数据变换、公共兼容合同及无法可靠判定的混合高风险变更。
- **REQ-051:** 有明确 source-of-truth 且行为预期已固定的普通实现可用 `test-required`；仍需自动测试和完整验证，但不要求删除已写代码、逐 Task 观察 RED 或记录 `tdd-skip`。
- **REQ-052:** Skill/流程文档、纯文案、无运行时效果的 docs/config、测试专用修改、生成物同步、覆盖充分的机械重构和纯表现层修改可用 `verification-only`；必须在修改前记录具体验证命令/读回，完成前运行并记录结果。
- **REQ-053:** `writing-skills` **MUST NOT** 把所有 Skill 编辑强制映射为完整 TDD、subagent 压力测试或“先失败否则删除重来”；按风险选择静态合同、场景验证或真实工具运行即可。
- **REQ-054:** 无论测试策略为何，full ship/pre-merge verification、测试完整性、禁止削弱断言、危险操作和交付门禁 **MUST** 保持不变；`verification-only` 绝不等于不验证。

### Acceptance criteria supplement

- **AC-031 (REQ-048–049):** 高频入口与计划规则包含三档策略，并禁止“每个 Task 加载 TDD Skill”“不明确一律 TDD”和 verification-only 强制 `tdd-skip` 的旧合同。
- **AC-032 (REQ-050–052):** 精简后的 TDD Skill 明确 test-first 边界；test-required 与 verification-only 均有可审计验证要求且无需 RED 仪式。
- **AC-033 (REQ-053):** `writing-skills` 以 risk-scaled validation 取代 Iron Law、强制 subagent 压力测试和每次编辑 RED/GREEN。
- **AC-034 (REQ-054):** compact 契约、迁移回归、完整验证与安全门禁继续通过。

### Decisions supplement

- 测试是否必须与测试是否必须先失败分开判断；降低的是顺序仪式，不是测试覆盖和验证证据。
- 分类使用短矩阵留在入口/计划 Skill；完整 TDD Skill 只服务 `test-first` 执行，避免为判定“不需要 TDD”先加载几千 token。
- 当前委派 Skill 修改属于 `verification-only — skill-policy`，使用静态合同、全量 SOP 契约和迁移回归验证。

## Addendum — Mid-session 完整门禁按风险加载（2026-07-23）

**Dialogue:** `collapsed`
**Rationale:** 用户先要求审查 Mid-session additions 的高频加载，再明确授权优化；只读审查已定位为短 re-entry 必须保留、完整 reference 触发面过宽。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `resolved — 用户明确要求优化，2026-07-23`

### Specification (SDD) supplement

- **REQ-048:** 活跃周期中的五类消息 **MUST** 先使用注入的短 re-entry 或平台 User Rule 就地分类；分类明确时 **MUST NOT** 为分类本身加载完整 `mid-session-addition-gates.md`。
- **REQ-049:** 完整 Mid-session reference **MAY** 仅在分类真正有歧义、correction/新事实可能使 engineering envelope 或 state-bound receipt 失效、或 lifecycle 恢复状态缺失/冲突时加载。不得仅因 Path 已锁定、工作发生变化、执行恢复、普通 addition/cancel、回合数增加或 compaction 而加载。
- **REQ-050:** 明确的 steering、same-path addition、new scope、Q&A/status 与 cancel **MUST** 由短入口直接给出安全动作；首次 closeout 继续路由到 finishing Skill，未变化 push 重试继续使用既有 receipt 快速路径。
- **REQ-051:** Bash/PowerShell hook、Cursor/Copilot 指针、入口 Skill 和相关 reference **MUST** 使用一致触发口径；优化不得削弱 artifact-before-production、Todo、correction invalidation、full verification、deployment handoff 或危险操作保护。

### Acceptance criteria supplement

- **AC-031 (REQ-048–049):** 静态契约要求“明确分类不加载完整 reference”和三类窄触发，并禁止 `change/resume`、`classification changes work`、locked Path/every-message 等宽触发措辞。
- **AC-032 (REQ-050):** 运行时 re-entry 仍包含五类分类、same-path artifact/Todo、new-scope envelope、Q&A/read-only bypass 与 push retry/handoff 指针。
- **AC-033 (REQ-051):** Bash/PowerShell、Cursor/Copilot、Skill/reference 触发语义一致，完整 compact contract、迁移回归与安全扫描继续通过。

### Decisions supplement

- 保留每次用户消息的短 re-entry；优化对象是约 8.6 KB 完整 reference 的读取频率，而不是取消防漂移提醒。
- 不拆分新的 reference；现有短入口足以覆盖明确分类，完整文件保留异常恢复、correction invalidation 与历史事故细节。

## Addendum — 风险校准覆盖率与验证收据复用（2026-07-24）

**Dialogue:** `collapsed`
**Rationale:** 用户要求基于近期会话审计继续优化 SOP，并明确要求“不要过拟合”。现有三档测试策略与 `writing-plans` 的“所有改动生产文件 100% 覆盖”仍互相冲突，且 state-bound receipt 对纯证据回写缺少通用复用边界。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `self-reviewed — no human decision items`

### Specification (SDD) supplement

**Sibling surfaces:** 标准/紧凑 plan 生成器、plan body、execution envelope、verification receipt、SOP 入口和分支收尾消费端，以及对应静态契约。

- **REQ-055:** 最终交付 **MUST** 对每个创建或实质修改的生产文件达到 100% 的适用覆盖指标（行/分支或仓库 CI 定义的等价指标）；计划 **MUST** 逐文件列出范围和新鲜证据。
- **REQ-056:** 覆盖率硬门禁与 TDD 顺序 **MUST** 独立判断：`test-first` 仅用于失败先行有材料缺陷发现价值的切片；明确合同的普通实现可用 `test-required`，先实现后补自动测试；无新增产品语义使用 `verification-only`。
- **REQ-057:** 每个改动生产文件仍 **MUST** 在验证表中映射到测试或确定性证据；三档策略各自保持原合同。100% 覆盖率 **MUST NOT** 替代运行时、集成、部署或跨服务验证。
- **REQ-058:** 完整 ship/pre-merge 命令集 **MUST** 对一个候选交付状态执行一次并形成可复用收据；不得因回合变化、进度播报或未影响交付语义的证据回写而重复执行。
- **REQ-059:** full-verify 后只有同时满足以下条件的 evidence-only artifact reconciliation **MAY** 复用运行时收据：仅修改计划状态、验证证据或审计元数据；不改变需求/AC、impact-scope、源码、测试、配置、锁文件、生成物、命令集或部署目标；artifact 自身校验通过并记录补充指纹。任一条件不成立即失效。
- **REQ-060:** 上述策略 **MUST** 使用跨项目风险类别表达，不得写入某个会话、框架、服务、测试数量、token 数量或覆盖率样本作为通用触发阈值。

### Acceptance criteria supplement

- **AC-035 (REQ-055–057):** 静态契约要求所有改动生产文件最终达到 100% 适用覆盖，同时确认低风险明确合同不强制 RED、复杂状态机可选择 `test-first`、普通实现可选择 `test-required`，并保留集成验证边界。
- **AC-036 (REQ-055–057, REQ-060):** 场景合同覆盖三类通用输入：明确低风险映射仍完成 100% 覆盖但无需先失败；复杂状态机按关键分支选择 TDD；安全/兼容高风险同时满足 100% 和负向/集成证据。
- **AC-037 (REQ-058–059):** verification Skill 明确 full set 对同一候选状态只运行一次，并为 evidence-only artifact reconciliation 定义全部复用条件、补充指纹和 fail-closed 失效规则。
- **AC-038 (REQ-060):** 规则与测试不包含本次资源加载案例的框架、服务、测试行数、token 数或其他样本专属阈值。

### Decisions supplement

- 保留“每个改动生产文件都有证据”和最终 100% 覆盖率硬门禁；删除的是“100% 必须通过 RED→GREEN 才能实现”的隐含绑定。
- 100% 是交付要求；TDD 是实现顺序选择，两者不互相推导。
- 优先在 full verify 前完成 artifact 对齐；收据后的 artifact-only 复用只是严格受限的兜底，不允许把行为、范围或命令变化伪装成文档更新。
