# SOP Token 效率优化实施计划

> **For agentic workers:** Do **not** implement from this file without loading the execution skill on the **Execute with (REQUIRED)** line. Checkbox (`- [ ]`) syntax tracks progress in this file.

**Execute with (REQUIRED):** `sangfor-executing-plans`  
**Execution mode (auto):** `inline — short coupled chain；两项任务共享 hook/规则合同与同一契约测试，拆分代理会重复加载上下文`  
**Design:** `sop_documentation/2026-07/sop-token-efficiency/backend/design.md`  
**SDD gate:** satisfied — REQ/AC + self-review on 2026-07-22  
**Design confirmation:** `self-reviewed — no human decision items`  
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-22`  
**Document language:** `zh-CN`  
**Work type:** `other`

**Goal:** 将 SOP 固定上下文和过程性回复开销降至明确预算内，同时保持测试、验证、危险操作和部署交付门禁。

**Architecture:** Bash 与 PowerShell hook 改为事件级短常量，不读取 Skill、reference 或 Memory 数据；核心 Skill 与平台入口改为按需加载和回合级状态表达。一个现有契约脚本同时校验跨平台必备 token、禁止正文、字节预算与安全规则保留。

**Tech Stack:** Bash、PowerShell 5.1、Markdown、Git、现有 shell 契约测试。

**Test strategy:** 每个实现 Task 均按 `sangfor-test-driven-development` 和 `sangfor-writing-skills` 分类。hook 输出行为和纪律型 Skill 语义均属于新/变更实现语义，采用 RED → GREEN；不使用 verification-only 例外。

**Test coverage:** 对本计划修改的 hook 与规范文件做 100% 合同覆盖：每个文件至少由运行时断言、静态规则断言或压力场景覆盖；完整文件表见 `## Verification (pre-merge)` §A。

**Test integrity (business logic):** 不通过删除安全 token、放宽危险操作、TDD 或 full-verify 规则来满足体积预算；若预算与安全合同冲突，先压缩重复文案和使用引用指针。

**Code comments:** 仅为跨平台 JSON、预算边界和非直观兼容逻辑添加必要注释，不复述脚本本身。

**Integration Tests:** 无运行时服务集成；跨平台 hook JSON 与安装迁移脚本是本计划的集成边界，统一由 `## Verification (pre-merge)` 覆盖。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture — HOLD SCOPE：** 严格保持 `design.md` 已锁定的平衡优化，不把 token 优化扩展成新的运行时状态引擎，也不以“精简”为由裁剪 TDD、验证或部署安全。
- [x] **Eng minimum：** 复用现有两个 hook、一个契约脚本和平台入口文件，不新增依赖或并行实现。虽然修改面达到 8 个文件，但这是 Bash/PowerShell/Cursor/Copilot 四个平台对同一合同的必要同步；以两项高度耦合任务实施。无需成熟第三方组件；不涉及多语言路由，中文仅用于人类文档。
- [x] **Design — scope-bound confirmation：** `design.md` 的 `Scope` 明确无 UI/UX 变化。间接风险仅是助手回复可读性；Task 2 通过回合级 Status、`context-only` 和压力场景验证，其他任务不得触及界面。
- [x] **DevEx：** hooks 与 Skill 是开发者工作流表面。首次加载路径、失败提示、上下文预算和平台语义必须可发现；Task 1 验证 JSON/错误提示，Task 2 更新入口与 README，避免安装后出现隐藏行为差异。
- [x] **Error & rescue / observability：** skill 缺失时 hook fail-open 并输出短错误；预算超限、禁止正文重现、必备安全 token 丢失或平台不一致均由测试显式失败。PowerShell 不可用时保留源码合同 fallback。

## SOP lifecycle envelope

- [x] **L-Entry:** 路径、工程包络和 CodeGraph gate 已完成。
- [x] **L-Design:** `design.md` 已提交为 `1ca5656`。
- [x] **L-Plan:** 本计划已提交为 `c772fb6` 并通过自动执行门禁。
- [x] **L-Implement:** Task 1–2 已完成并通过聚焦合同/压力测试。
- [x] **L-Review:** 合并范围自审完成；补齐 PowerShell SessionStart 预算覆盖，无剩余 Critical/Important。
- [x] **L-Verify:** 完整命令集已在最终候选状态通过；receipt 在收尾提交后按 tree 等同性校验。
- [x] **L-Close:** 本地实现与收尾提交完成；未经用户授权不推送。
- [x] **L-Memory:** L0 命中并更新既有 `MEM-20260615-memory-l0-session-hooks`，不新增重复条目。
- [x] **L-Artifacts:** design/plan 与最终状态一致；平台 Todo 在提交后完成最终 reconcile。

## Pass gate (implementation tasks)

适用于 Task 1–2 与 Addendum Task 6–7：

- [x] 当前 Task 的 RED → GREEN → REFACTOR 已完成，并有可见顺序证据。
- [x] 当前 Task 的聚焦测试以新鲜输出通过。
- [x] 对照 `design.md` 完成规格符合性检查。
- [x] 记录任务摘要、测试输出和 diff；无阻塞 Critical/Important。
- [x] 更新本计划对应 checkbox；只有阶段变化时同步平台 Todo。

## File structure (planned)

| Path | Change | Responsibility | Task |
|---|---|---|---|
| `scripts/test-compact-coordination-profile.sh` | modify | hook 预算、禁止正文、必备 token 与跨平台合同 | 1, 2 |
| `hooks/sangfor-sop-session-start` | modify | Unix SessionStart/UserPromptSubmit 短上下文 | 1 |
| `hooks/sangfor-sop-session-start.ps1` | modify | Windows 等价短上下文 | 1 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | modify | 回合级 Status、`context-only`、按阶段同步 | 2 |
| `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md` | modify | Todo 与 plan 的分层状态合同 | 2 |
| `hooks/cursor-sangfor-sop-entry.user-rule.md` | modify | Cursor 短入口与按需引用 | 2 |
| `hooks/copilot-sangfor-sop-entry.instructions.md` | modify | Copilot 短入口与按需 Memory | 2 |
| `hooks/README.md` | modify | 说明精简上下文、预算和 Memory 行为 | 2 |

## Verification (pre-merge)

### §A — Plan-delta contract coverage

| File | Change | Coverage target | Evidence |
|---|---|---:|---|
| `hooks/sangfor-sop-session-start` | modify | 100% event/platform branches | Bash runtime contract + `bash -n` |
| `hooks/sangfor-sop-session-start.ps1` | modify | 100% SessionStart/re-entry contract | PowerShell runtime；不可用时源码顺序/禁止项断言 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | modify | 100% changed Status/Path/sync rules | 压力场景 GREEN + static contract |
| `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md` | modify | 100% changed sync points | static contract + compact coordination test |
| `hooks/cursor-sangfor-sop-entry.user-rule.md` | modify | 100% changed entry rules | static contract + 压力场景提示验证 |
| `hooks/copilot-sangfor-sop-entry.instructions.md` | modify | 100% changed entry rules | static contract + compact coordination test |
| `hooks/README.md` | modify | 100% changed documentation claims | content scan + runtime output cross-check |

Test-only file `scripts/test-compact-coordination-profile.sh` 不计入生产文件覆盖分母，但必须由其自身完整执行证明。

### §A′ — Test integrity

- 预算断言不得通过删除 push handoff、五类重入、工程包络或 compact/standard 选择 token 获得绿色。
- 压力场景必须检查 Q&A/只读不虚构 artifact path、同一回合不重复 Status、实现任务仍进入产物/Todo 轨道。
- 禁止仅修改测试阈值适配当前输出；阈值来自 `design.md` REQ-002。

### §B — Full ship/pre-merge command set

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
```

补充静态安全扫描：

```bash
rg -n "TDD-required|full-verify|deployment-handoff|git push|destructive" .claude/skills/use-sangfor-sop hooks
```

### §C — Requirements traceability

| Requirement / AC | Owner |
|---|---|
| REQ-001–004, REQ-008 / AC-001–003, AC-006 | Task 1 |
| REQ-005–007 / AC-004–005 | Task 2 |
| REQ-009 / AC-007 | Task 1 + Task 2 + full verification |

## SOP execution envelope

### Task 0: Execution setup

- [x] 加载 `sangfor-executing-plans` 并从磁盘复读 design/plan。
- [x] 确认当前工作区干净；按 worktree skill 复用当前非主分支 `zwd2`，不额外创建 worktree。
- [x] 将 L-Plan 标为完成、L-Implement 标为进行中；不创建重复的内层平台 Todo。
- [x] 记录 Task 1 的 RED 审计线后开始测试路径编辑。

### Task 3: Whole-implementation review

- [x] 对完整 BASE/HEAD 和所有变更文件做一次合并自审；发现并修复 PowerShell SessionStart 预算测试缺口。`tdd-skip: test-only` 聚焦测试通过；无残余 Critical/Important，不需要额外 reviewer。

### Task 4: Verification

- [x] 运行 `## Verification (pre-merge)` 全命令集并记录 exit 0。
- [x] 记录最终候选 tree 的 state-bound full-verify receipt；收尾提交后只做 tree/工作区/命令集等同性校验。
- [x] 核对 design/plan 与实际预算、事件行为一致：Bash 1,258/1,220 bytes；两平台合同和回合级 Status 压力测试通过。

### Task 5: Close cycle

- [x] 使用 `sangfor-finishing-a-development-branch` 完成本地收尾；推送仍需用户选择。
- [x] 使用 `sangfor-memory` 完成 capture-or-skip：更新既有经验，不新建条目。
- [x] 完成 L-Artifacts；平台 Todo 在最终提交后 reconcile。

## Task 1: 以预算合同驱动 hook 上下文瘦身

**Agent group:** `G1`  
**Continuation:** `Task 2`  
**Continuation rationale:** 两项任务共享同一精简上下文词汇、契约脚本和跨平台语义。  
**Stop boundary:** hook JSON 外形、预算或安全 token 无法同时满足时返回控制器。  
**Group limit:** `2`  
**Files:**
- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `hooks/sangfor-sop-session-start`
- Modify: `hooks/sangfor-sop-session-start.ps1`

**Structural probe:** `N/A — CodeGraph 不索引 shell/Markdown 主体，已完成定向文件读取`  
**Review risk:** `default`  
**Test route:** `TDD-required — 改变 hook 运行时输出、跨平台事件分支和 fail-open 语义`

- [x] **Step 1: 先写失败的 hook 预算与禁止正文断言**

在 `scripts/test-compact-coordination-profile.sh` 增加：完整 JSON 字节预算、禁止 `Below is the full content` / `Palace map excerpt` / active row、必备 token 和 PowerShell 对等断言。

- [x] **Step 2: 运行 RED**

Run: `bash scripts/test-compact-coordination-profile.sh`  
Expected: FAIL，原因是当前 SessionStart/UserPromptSubmit 超预算且包含 Skill/Memory 正文。

- [x] **Step 3: 实现最小完整 hook 改动**

删除 Bash/PowerShell 对 Skill、auto-entry、Todo gate、Memory 文件的读取，改为两个短事件常量；保留原 JSON 外形、平台分支和 skill 缺失提示语义。

- [x] **Step 4: 运行 GREEN 与重构检查**

Run: `bash -n hooks/sangfor-sop-session-start && bash scripts/test-compact-coordination-profile.sh`  
Expected: PASS；SessionStart ≤ 4,000 bytes，UserPromptSubmit ≤ 2,000 bytes，禁止正文不存在，必备安全 token 存在。

Evidence: RED 命中 `Below is the full content`；GREEN 输出 `PASS: compact coordination profile contract`。最终 Bash 输出为 SessionStart 1,258 bytes、UserPromptSubmit 1,220 bytes。

- [x] **Step 5: 提交 Task 1**

```bash
git add scripts/test-compact-coordination-profile.sh hooks/sangfor-sop-session-start hooks/sangfor-sop-session-start.ps1
git commit -m "perf(sop): bound hook context payloads"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

## Task 2: 以压力场景驱动 Status、Path 与平台入口去重

**Agent group:** `G1`  
**Continuation:** `none`  
**Continuation rationale:** 完成同一精简合同在核心 Skill、Todo 和平台入口的落地。  
**Stop boundary:** 若压力场景显示实现任务可绕过 design/plan/Todo 或 push 门禁，停止并修正规则。  
**Group limit:** `2`  
**Files:**
- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md`
- Modify: `hooks/cursor-sangfor-sop-entry.user-rule.md`
- Modify: `hooks/copilot-sangfor-sop-entry.instructions.md`
- Modify: `hooks/README.md`

**Structural probe:** `N/A — 规则文件未被 CodeGraph 索引`  
**Review risk:** `default`  
**Test route:** `TDD-required — 修改纪律型 Skill 对 Q&A、只读、实现和进度同步场景的决策语义；按 sangfor-writing-skills 先做压力场景 RED`

- [x] **Step 1: 用现行规则运行 RED 压力场景**

派一个短生命周期测试代理，仅给出现行 `use-sangfor-sop` 和以下组合压力：连续工具进度、纯 Q&A、只读审计、同路径实现追加。记录它是否在同一用户回合重复 Status、为只读任务虚构 artifact path、逐步骤双写 Todo/plan。

- [x] **Step 2: 固化失败断言**

在契约脚本加入 static assertions：存在 `context-only`、每用户回合最多一次 Status、同步点仅阶段/范围/最终；旧硬句必须消失。

Run: `bash scripts/test-compact-coordination-profile.sh`  
Expected: FAIL，命中至少一个旧硬句或缺少新合同。

- [x] **Step 3: 修改规则与平台入口**

就地收敛现有 Status/Path/同步章节；Cursor/Copilot 入口改为短指针并停止每消息 Memory L0 重读；README 与新行为一致。不得复制完整门禁正文。

- [x] **Step 4: 运行 GREEN 压力场景与静态合同**

让同一测试代理在修改后的规则下重跑相同场景；要求 Q&A/只读使用无虚拟路径的 `context-only` 或省略 Status，同一回合只输出一次 Status，实现追加仍先更新 artifacts/Todo，push 仍先输出部署清单。

Run: `bash scripts/test-compact-coordination-profile.sh`  
Expected: PASS，压力场景和 static contract 均满足。

Evidence: RED 代理确认 Q&A/只读/工具进度均重复 Status 与 canonical paths；静态测试因缺少回合级合同失败。GREEN 代理确认三类只读场景不再输出 Status/虚构路径，实现追加仍执行 artifacts+Todo→TDD→code 顺序；契约脚本输出 PASS。

- [x] **Step 5: 提交 Task 2**

```bash
git add scripts/test-compact-coordination-profile.sh .claude/skills/use-sangfor-sop/SKILL.md .claude/skills/use-sangfor-sop/references/platform-todo-sync.md hooks/cursor-sangfor-sop-entry.user-rule.md hooks/copilot-sangfor-sop-entry.instructions.md hooks/README.md
git commit -m "perf(sop): reduce conversational process overhead"
```

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

## Deferred (explicit)

- Memory capture-or-skip 的资格门禁重构：本轮只停止 hook 自动注入 L0，不改变完成语义。
- CodeGraph workspace/commit 缓存：当前工具自身负责索引状态，本轮不新增缓存协议。
- 运行时状态感知 hook：除非短常量方案无法满足安全合同，否则不实施。

## Task order (suggested)

`Task 0 → Task 1 → Task 2 → Task 3 → Task 4 → Task 5`。Task 2 依赖 Task 1 的预算与禁止正文测试框架；其余严格顺序执行。

## Addendum — 第二批运行时 token 效率优化（2026-07-22）

**Design commit:** `13e47aa`
**Execution mode:** `inline — 规则高度耦合，且本轮目标包含消除 subagent 启停/等待浪费`
**Plan execution authorization:** `auto — addendum self-reviewed — inline — 2026-07-22`
**CodeGraph:** `codegraph-skip: compact-coordination — non-structural`

### Addendum lifecycle

- [x] **L-Design:** REQ-010–017 / AC-008–013 已追加并提交。
- [x] **L-Plan:** 第二批文件、测试路由、验证集与 traceability 已锁定。
- [x] **L-Implement:** Task 6–7 已完成；契约 RED→GREEN，入口由 36,545 降至 7,144 bytes。
- [x] **L-Review:** 完整 diff 自审通过；默认风险，未触发独立 reviewer。
- [x] **L-Verify:** 完整命令集已通过；最终 artifact reconcile 后再次绑定候选 tree。
- [x] **L-Close / L-Memory / L-Artifacts:** 实施已本地提交 `140246f`；Memory 去重判定完成；artifact 与 Todo 最终对齐。

### Addendum file structure and coverage

| Path | Change | Contract evidence | Task |
|---|---|---|---|
| `scripts/test-compact-coordination-profile.sh` | modify | 入口字节、Q&A、Memory、代理、输出及 artifact 预算断言 | 6, 7 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | modify | ≤8,000 bytes；工程 trigger 与安全指针齐全 | 6 |
| `.claude/skills/use-sangfor-sop/references/auto-entry-when-no-skill.md` | modify | 非工程 bypass、会话内不重复入口 | 6 |
| `.claude/skills/use-sangfor-sop/references/mid-session-addition-gates.md` | modify | Q&A/只读零 Status、零 plan/Todo | 6 |
| `.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md` | modify | 仅恢复执行/阶段/范围/最终同步 | 6 |
| `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md` | modify | 与 Q&A 分支一致 | 6 |
| `.claude/skills/sangfor-memory/SKILL.md` | modify | 非工程隐式 skip、工程闭环保留 | 6 |
| `.claude/skills/sangfor-memory/references/memory-policy.md` | modify | cycle-close 资格边界 | 6 |
| `.claude/skills/sangfor-dispatching-parallel-agents/SKILL.md` | modify | 收益门、lookup 禁止、等待退出 | 7 |
| `.claude/skills/sangfor-subagent-driven-development/SKILL.md` | modify | 无进展等待上限与 inline 回退 | 7 |
| `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md` | modify | artifact 行数预算与引用优先 | 7 |

### Addendum test integrity

- 不通过删除 TDD、full verification、artifact-before-production、危险操作或 push handoff token 达到入口预算。
- Q&A bypass 只适用于不改变文件/外部状态的请求；一旦恢复实现、修改范围或请求提交，必须重新进入 artifact/Todo/verify 轨道。
- 代理成本门不得阻止用户显式要求的 subagent，也不得把真正独立的高延迟任务强制串行。

### Task 6: 短入口、非工程 bypass 与一致的 Q&A/Memory 路由

**Agent group:** `G2`
**Continuation:** `Task 7`
**Continuation rationale:** 共用同一契约脚本与 token-efficiency 词汇。
**Stop boundary:** 若入口 ≤8KB 与安全门禁无法同时满足，停止并重新拆分 reference。
**Group limit:** `2`
**Structural probe:** `N/A — Markdown/shell 非结构化规则`
**Review risk:** `default`
**Test route:** `TDD-required — 改变纪律型 Skill 的触发、Q&A 和完成语义`

- [x] **Step 1 RED:** 已在契约脚本加入 ≤8KB、非工程 bypass、Q&A 不读 plan/Todo/Memory、恢复执行仍 re-anchor 的失败断言。
- [x] **Step 2 RED evidence:** `bash scripts/test-compact-coordination-profile.sh` 命中入口 36,545 bytes > 8,000 bytes。
- [x] **Step 3 GREEN:** 已重写短入口并同步四个 re-entry/Todo reference 与 Memory skill/policy。
- [x] **Step 4 GREEN:** 契约通过；入口 7,144 bytes，工程触发、TDD、full verify、destructive safety 与 push handoff 指针保留。
- [x] **Step 5:** 与 Task 7 合并提交为 `140246f perf(sop): route workflow and bound orchestration on demand`。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

### Task 7: 代理等待、工具输出与 compact artifact 成本门

**Agent group:** `G2`
**Continuation:** `none`
**Continuation rationale:** 继续复用 Task 6 契约上下文。
**Stop boundary:** 若成本门削弱用户显式 delegation 或正确性优先，回退该条并保留观测建议。
**Group limit:** `2`
**Structural probe:** `N/A — Markdown/shell 非结构化规则`
**Review risk:** `default`
**Test route:** `TDD-required — 改变代理调度和工具资源纪律`

- [x] **Step 1 RED:** 已添加 inline 默认、lookup 不代理、连续两次无进展等待退出、8K/12K 输出预算和 compact artifact 行数指导断言。
- [x] **Step 2 RED evidence:** Task 6 实现后契约继续因缺少 `lookup.*inline` 成本门失败。
- [x] **Step 3 GREEN:** 已就地修改 parallel/subagent Skill、短入口和 compact profile，不新增状态引擎。
- [x] **Step 4 GREEN:** 契约通过；入口体积与冲突规则扫描通过。
- [x] **Step 5:** 与 Task 6 合并提交为 `140246f`，避免把同一契约测试拆成中间失败提交。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

### Addendum full verification

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
rg -n "TDD-required|full-verify|deployment-handoff|git push|destructive" .claude/skills/use-sangfor-sop hooks
```

### Addendum traceability

| Requirement / AC | Owner |
|---|---|
| REQ-010–013, REQ-017 / AC-008–009, AC-013 | Task 6 |
| REQ-014–016, REQ-017 / AC-010–013 | Task 7 |

### Deferred from addendum

- 合并/删除顶层 Skill 以缩短平台 catalog：需要独立兼容性设计，避免破坏 skill discovery。

### Addendum closeout

- `memory-skip: 本轮可复用原则已进入 canonical SOP，且与现有 pointer-only hooks、compact planning、agent orchestration Memory 重合，重复捕获会降低检索质量。`

## Addendum — subagent 上下文隔离与任务包预算（2026-07-22）

**Design commit:** `092605b`
**Execution mode:** `inline — 修改调度规则本身，使用 subagent 会污染成本证据且文件高度耦合`
**Plan execution authorization:** `auto — addendum self-reviewed — inline — 2026-07-22`
**CodeGraph:** `codegraph-skip: compact-coordination — non-structural`

### Addendum lifecycle

- [x] **L-Design:** REQ-018–025 / AC-014–018 已追加、确认并提交。
- [x] **L-Plan:** Task 8 文件范围、RED 场景、验证集与 traceability 已锁定。
- [x] **L-Implement:** Task 8 已完成；契约 RED→GREEN，implementer prompt 由 141 降至 45 行。
- [x] **L-Review:** 完整 diff 自审通过；默认风险，仅规则合同变化，未触发独立 reviewer。
- [x] **L-Verify / L-Close / L-Memory / L-Artifacts:** 全量验证通过；实施提交 `a9f8a30`；Memory 更新既有条目；artifact 与 Todo 最终对齐。

### Task 8: 隔离启动、最小任务包与 worker 按需上下文

**Agent group:** `G3`
**Continuation:** `none`
**Continuation rationale:** 单一调度合同，所有规则由同一 shell 契约覆盖。
**Stop boundary:** 若隔离合同要求 worker 绕过任务所需的 TDD/安全/专业 Skill，停止并收窄 skip 语义。
**Group limit:** `1`
**Structural probe:** `N/A — Markdown/shell 非结构化规则`
**Review risk:** `default`
**Test route:** `TDD-required — 修改 subagent 上下文、Skill 路由和独立审查纪律；历史 `fork_turns=all` 样本提供压力场景失败证据，新增静态契约必须先 RED`

**Files:**

- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/sangfor-dispatching-parallel-agents/SKILL.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/SKILL.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/implementer-prompt.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/code-quality-reviewer-prompt.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/spec-reviewer-prompt.md`
- Modify: `.claude/skills/sangfor-requesting-code-review/SKILL.md`
- Modify: `.claude/skills/sangfor-requesting-code-review/code-reviewer.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-execution-mode-selection.md`

- [x] **Step 1 RED:** 已在现有契约脚本加入：默认 `fork_turns="none"`/`fork_context=false`、有界 1–3 例外、实现/review 禁止 `all`、任务包字段、worker 不重跑父 SOP/plan/Todo/Memory/test-route、需要完整上下文转 inline、同组 continuation 保留。
- [x] **Step 2 RED evidence:** `bash scripts/test-compact-coordination-profile.sh` 失败于 parallel Skill 缺少 `fork_turns.*none`，证明隔离合同尚未落地。
- [x] **Step 3 GREEN:** 已就地收敛 parallel/subagent/review/mode 规则；implementer prompt 改为短任务包，禁止粘贴完整 artifact/chat；未新增运行时状态或摘要器。
- [x] **Step 4 GREEN:** 契约通过；implementer prompt 由 141 降至 45 行；默认、high-risk 与 legacy spec reviewer 均明确 fresh isolated context。
- [x] **Step 5:** 自审与全量验证通过；提交 `a9f8a30 perf(sop): isolate subagent task context`。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

### Addendum full verification

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
rg -n "fork_turns|fork_context|NEEDS_CONTEXT|TDD-required|full-verify|deployment-handoff|git push|destructive" .claude/skills hooks
```

### Addendum traceability

| Requirement / AC | Owner |
|---|---|
| REQ-018–022 / AC-014–016 | Task 8 |
| REQ-023–025 / AC-017–018 | Task 8 |

### Deferred from addendum

- 平台固定 system/developer/tool catalog 的约 17K 首轮上下文：仓库规则无法裁剪，后续需平台能力支持。
- 自动对话摘要与 task-packet 生成器：当前模板合同足够，无需新增状态或工具。

### Addendum closeout

- `memory-captured: updated MEM-20260713-agent-group-continuation — 新 agent 默认隔离任务包，同组 continuation 才复用上下文。`
- 全部 phase Skill 的 500-word 重构：先观察短入口与路由后的真实加载频率，再按收益排序。

## Addendum — Skill 误触发与收尾重试去重（2026-07-22）

**Design commit:** `cd77697`
**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — Skill 路由、hook、契约测试和安装读回共享同一状态；subagent 会重复加载待优化 Skill`
**Plan execution authorization:** `auto — addendum self-reviewed — inline — 2026-07-22`
**CodeGraph:** `codegraph-skip: compact-coordination — Markdown/shell 规则与安装路径，不涉及结构化代码调用图`
**Goal:** 首次收尾保持完整安全门禁，未变化 push 重试不再重复加载入口、验证、收尾和 Memory Skill，并刷新 Codex 运行时 Skill 目录。
**Engineering envelope:** 单一 outcome 为 Skill 触发去重； sibling surfaces 包含 Codex/Claude Bash hook、PowerShell、Cursor/Copilot 指针及相关 phase Skill；source of truth 为 Skill frontmatter、`use-sangfor-sop` 路由、state-bound receipt 和安装脚本；技术面为下列文件与 `~/.codex/skills/sangfor-sop` 安装目标；完整验证集见 Task 9。
**Compact perspectives:** 用户价值是消除截图中的收尾级联；工程侧保持首次安全门禁并只增加状态谓词；无 UI；DevEx 通过安装脚本与读回验证可见；失败时契约测试或安装路径比较显式报错。

### Addendum lifecycle

- [x] **Assess:** REQ-026–034 / AC-019–022 已追加并提交；近期日志与截图提供现行行为 RED。
- [x] **Change:** Task 9 契约两轮 RED→GREEN、Skill/hook 去重及扫描范围纠偏完成；Codex 安装刷新在 Verify 阶段执行。
- [x] **Verify:** 完整命令集、权威范围安全扫描与安装读回通过；artifact/Todo 已 reconcile，最终 state-bound receipt 在提交时绑定候选 tree。

### Task 9: 收尾单入口、未变化重推快速路径与精确 Skill 触发

**Agent group:** `G4`
**Continuation:** `none`
**Continuation rationale:** 单一触发矩阵和 closeout receipt 合同。
**Stop boundary:** 若去重会跳过首次 full verification、部署清单、push 授权、CI/pre-push hook 或危险操作保护，停止并恢复该项门禁。
**Group limit:** `1`
**Structural probe:** `N/A — Markdown/shell 规则与安装状态`
**Review risk:** `default`
**Test route:** `TDD-required — 修改纪律型 Skill 的触发与收尾决策语义；截图和日志是压力场景基线，静态契约必须先失败`

**Files:**

- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `hooks/sangfor-sop-session-start`
- Modify: `hooks/sangfor-sop-session-start.ps1`
- Modify: `hooks/cursor-sangfor-sop-entry.user-rule.md`
- Modify: `hooks/copilot-sangfor-sop-entry.instructions.md`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md`
- Modify: `.claude/skills/sangfor-verification-before-completion/SKILL.md`
- Modify: `.claude/skills/sangfor-memory/SKILL.md`
- Modify: `.claude/skills/sangfor-brainstorming/SKILL.md`
- Modify: `.claude/skills/sangfor-systematic-debugging/SKILL.md`
- Modify: `.claude/skills/sangfor-requesting-code-review/SKILL.md`
- Modify: `.claude/skills/sangfor-test-driven-development/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-skills/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-skills/testing-skills-with-subagents.md`
- Modify: `.claude/skills/sangfor-writing-skills/testing-skills-with-subagents.md`
- Modify: `.claude/skills/sangfor-executing-plans/SKILL.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/SKILL.md`
- Modify: `.claude/skills/sangfor-using-git-worktrees/SKILL.md`
- External install target: `~/.codex/skills/sangfor-sop` via `scripts/bash/sangfor-sop.sh`

- [x] **Step 1 RED:** 已扩展契约测试，覆盖 finishing 单入口、receipt 条件、未变化重推、Memory once-per-cycle、每次 push 前 handoff、精确 description 和条件集成语句。
- [x] **Step 2 RED evidence:** 首轮失败于 Memory 缺少 `memory-gate: satisfied`；自审追加 sibling surface 后第二轮失败于 pressure reference 仍强制加载通用 TDD。
- [x] **Step 3 GREEN:** 已就地修改 Skill 与平台入口；新增 closeout receipt/fast path，移除无条件级联，不拆分 Skill 或引入持久状态引擎。
- [x] **Step 4 focused GREEN:** `bash -n hooks/sangfor-sop-session-start && bash scripts/test-compact-coordination-profile.sh` 通过；入口 7,760 bytes，UserPromptSubmit 输出 1,257 bytes。
- [x] **Step 5 full verify:** 语法、compact 契约、迁移、diff 和安全扫描全部通过；纠偏后扫描按权威源码范围执行，不再以扩展名白名单收窄覆盖，仅精确排除已确认未修改且非权威的第三方 `mermaid.min.js`。
- [x] **Step 6 runtime install:** `bash scripts/bash/sangfor-sop.sh --lang zh install codex` 成功；运行时 symlink 指向当前 `.claude/skills`，入口/收尾/验证文件 `cmp` 一致，hooks JSON 有效且 `features.hooks=true`。当前任务 catalog 为启动快照，需新任务/重启刷新。
- [x] **Step 7 reconcile:** 完整 diff 自审无 Critical/Important；artifact 与平台 Todo 已对齐，按既有授权本地提交，不自动 push。
- [x] **Step 8 correction RED:** REQ-035–036 / AC-023 静态契约先失败于入口缺少 `authoritative scope`；计划中的扩展名白名单同时被禁止。
- [x] **Step 9 correction GREEN:** 入口按权威变更面定义扫描范围；只允许有证据的精确第三方资产排除，业务源码不因扩展名被绕过；契约通过且入口保持 7,998 bytes。
- [x] **Step 10 correction verify/install:** 完整命令集通过，安全扫描覆盖全部文件类型并命中 19 个文件；精确排除项已证明未修改，SOP 安装器刷新及源/运行时读回一致。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above.

### Addendum traceability

| Requirement / AC | Owner |
|---|---|
| REQ-026–029 / AC-019 | Task 9 |
| REQ-030–032 / AC-020 | Task 9 |
| REQ-033 / AC-021 | Task 9 |
| REQ-034 / AC-022 | Task 9 |
| REQ-035–036 / AC-023 | Task 9 |

### Addendum full verification

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
rg -l --glob '!.claude/skills/sangfor-demo-prototype-requirements/assets/mermaid-11.16.0/mermaid.min.js' "unchanged.*push|closeout-receipt|memory-gate|full-verify|deployment-handoff|git push|destructive" .claude/skills hooks
```

该排除项仅对应仓库内已确认未修改、非权威的 vendored minified 资产；安全扫描不得改用扩展名白名单。若该资产进入变更面或成为权威实现，必须移除排除并直接扫描，或执行其生成器/构建验证。

### Addendum closeout receipt

- `memory-captured: updated MEM-20260722-state-bound-verification-receipt — closeout receipt 绑定验证、handoff 与 Memory gate；未变化远端重试不重载 Skill。`
- `memory-gate: satisfied`
- Push choice remains unresolved; local commit only, no automatic push.

## Addendum — 新会话运行时漂移与可执行资源预算（2026-07-23）

**SOP coordination profile:** `compact`
**Execution mode:** `inline — 入口、安装器、契约与运行时读回共享状态；不为优化 subagent 再启动 subagent`
**Plan execution authorization:** `auto — prior analysis resolved scope — 2026-07-23`
**CodeGraph:** `codegraph-skip: compact-coordination — Markdown/Shell 平台入口与静态契约`

### Task 10: Cursor 运行时一致性、delegated 短路与输出预算

**Files:**

- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/references/mid-session-addition-gates.md`
- Modify: `.claude/skills/sangfor-writing-skills/SKILL.md`
- Modify: `hooks/sangfor-sop-session-start`
- Modify: `hooks/sangfor-sop-session-start.ps1`
- Modify: `hooks/cursor-sangfor-sop-entry.user-rule.md`
- Runtime: `~/.codex/skills/sangfor-sop`, `~/.cursor/skills/sangfor-sop`, `~/.cursor/instructions/sangfor-sop-entry.user-rule.md`

- [x] **Step 1 RED:** 契约先失败于入口缺少显式 `max_output_tokens` 合同，证明抽象预算未落实到工具调用。
- [x] **Step 2 GREEN:** 已就地加入 Cursor read-only/delegated 短路、revision-change-only reload、显式输出预算和 active-platform pointer 校验；未重复增加既有 fork/wait 同义规则。
- [x] **Step 3 verify:** compact、迁移、Bash/PowerShell fallback、diff 与权威范围安全扫描通过。
- [ ] **Step 4 runtime:** Codex 与 Cursor installer 已执行，双端 Skill symlink、Cursor instruction 规范化正文/hash 和 revision 读回一致；Cursor Settings User Rule id `16727217` 仍需在 Cursor Agent 中执行「同步 sangfor cursor user rule」。
- [x] **Step 5 reconcile:** staged candidate 仅含 Task 10 hunks，并已在隔离 checkout 中复验；共享工作树中 affected-service 修改保持原样、不纳入本次提交。

**Pass gate:** REQ-037–040 / AC-024–026 全部有可复现证据；不削弱直接工程任务、首次验证、TDD、安全或交付门禁。

## Addendum — 委派任务所有权与终态回报（2026-07-23）

**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — 修改 subagent 调度合同本身，且共享工作树存在其他周期的未提交修改`
**Plan execution authorization:** `auto — 用户已确认四项所有权约束 — 2026-07-23`
**CodeGraph:** `codegraph-skip: compact-coordination — Markdown/Shell 静态调度合同`
**Goal:** 将 subagent 调度改为隔离启动、worker 端到端拥有任务、终态回报和失败后才由 controller 接管。
**Engineering envelope:** sibling surfaces 为 parallel dispatch、subagent execution、implementer/reviewer prompt、plan execution mode 和 review routing；source of truth 为 REQ-041–047 与用户确认的四项约束；impact-scope 覆盖所有会生成或消费 delegated task packet 的 Skill/prompt；完整验证集见 Task 11。
**Compact perspectives:** HOLD SCOPE；复用现有任务包和风险审查机制，不新增运行时服务；无 UI；DevEx 收益为更少 fork/wait/重复 Skill 读取；失败由静态契约、终态收据和全局验证显式暴露。

### Task 11: 委派任务所有权、影响面闭包与终态收据

**Files:**

- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/sangfor-dispatching-parallel-agents/SKILL.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/SKILL.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/implementer-prompt.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/code-quality-reviewer-prompt.md`
- Modify: `.claude/skills/sangfor-requesting-code-review/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-plans/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-execution-mode-selection.md`

**Test route:** `Skill-policy static contract — 不涉及产品运行语义；用近期会话证据和一次静态契约基线确认旧规则，再做规则修改与回归`
**Review risk:** `default`

- [x] **Step 1 baseline contract:** 扩展静态契约，禁止任何 `fork_turns="all"` 例外、逐 Task `CONTINUE`、文件白名单和成功前 controller 接管；要求 worker 端到端闭环、相关影响面扩展、worker-owned reviewer、终态收据。
- [x] **Step 2 baseline evidence:** `bash scripts/test-compact-coordination-profile.sh` 已失败于 parallel Skill 的 `fork_turns=all` 例外，证明旧合同仍在。
- [x] **Step 3 rule change:** 已就地收敛 parallel/subagent/review/mode Skill 与 prompt；任务包一次性分配逻辑所有权，worker 只在 `attention_required` 或终态返回。
- [x] **Step 4 Verify:** 语法、完整 compact 契约、迁移回归和 `git diff --check` 均通过；定向规则扫描无旧 `all`/`CONTINUE`/文件白名单措辞，shared worktree 中 `affected-service-verification` 周期既有修改未被覆盖。

**Runtime readback:** `~/.codex/skills/sangfor-sop` 与 `~/.cursor/skills/sangfor-sop` 均直接链接当前仓库 `.claude/skills`，本次 Skill 正文已即时生效。未重跑会复制平台入口的 installer，避免把共享工作树中另一周期尚未提交的 hook/User Rule 修改一并部署。

### Task 11 full verification

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
rg -n "fork_turns|task ownership|impact closure|attention_required|completed|failed|blocked" \
  .claude/skills/sangfor-dispatching-parallel-agents \
  .claude/skills/sangfor-subagent-driven-development \
  .claude/skills/sangfor-requesting-code-review/SKILL.md \
  .claude/skills/sangfor-writing-plans/SKILL.md \
  .claude/skills/sangfor-writing-plans/references/plan-execution-{envelope,mode-selection}.md \
  scripts/test-compact-coordination-profile.sh
```

### Task 11 traceability

| Requirement / AC | Owner |
|---|---|
| REQ-041–043 / AC-027–028 | Task 11 |
| REQ-044–047 / AC-029–030 | Task 11 |

**Pass gate:** 无 `fork_turns=all` 例外；worker 成功前 controller 不重复执行；影响面扩展与全局验证均保留。

## Addendum — TDD 触发收敛与验证分层（2026-07-23）

**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — 高频 Skill 与同一契约脚本高度耦合`
**Plan execution authorization:** `auto — 用户要求无需交互直接修改 — 2026-07-23`
**CodeGraph:** `codegraph-skip: compact-coordination — Markdown/Shell 策略合同`
**Goal:** 仅在 test-first 真有价值时加载 TDD Skill，其余切片保留相称的测试与验证，不执行 RED 仪式。
**Engineering envelope:** sibling surfaces 为 SOP 入口、writing-plans、TDD、writing-skills、compact template、execution envelope、worker packet 和平台短指针；source of truth 为 REQ-048–054；impact-scope 为所有 test-route 生产者/消费者；完整验证集见 Task 12。
**Compact perspectives:** HOLD SCOPE；减少 Skill 加载和无价值失败测试，保留自动测试与 full verification；无 UI；失败通过静态合同、迁移回归和全量验证显式暴露。

### Task 12: 三档测试策略与按需 TDD 加载

**Files:**

- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/sangfor-test-driven-development/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-skills/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-plans/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-execution-mode-selection.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-envelope.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/SKILL.md`
- Modify: `.claude/skills/sangfor-subagent-driven-development/implementer-prompt.md`
- Modify: `.claude/skills/sangfor-executing-plans/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/references/cursor-tools.md`
- Modify: `.claude/skills/sangfor-verification-before-completion/SKILL.md`
- Modify: `hooks/cursor-sangfor-sop-entry.user-rule.md`
- Modify: `hooks/copilot-sangfor-sop-entry.instructions.md`
- Modify: `hooks/sangfor-sop-session-start`
- Modify: `hooks/sangfor-sop-session-start.ps1`

**Test route:** `verification-only — skill-policy; verify: compact contract + migration regression + syntax + diff check`
**Review risk:** `default`

- [x] **Step 1 contract update:** 已加入三档策略、TDD 按需加载和验证不降级断言；禁止每 Task 强制加载、默认 TDD、强制 `tdd-skip` 和 Skill 编辑 Iron Law。
- [x] **Step 2 rule change:** 已精简 TDD/writing-skills，并更新入口、plan、execution、worker、verification 与平台指针等 route 生产者/消费者。
- [x] **Step 3 verify:** compact 契约、迁移回归、Bash 语法和 `git diff --check` 均通过；权威范围扫描无旧 `TDD-required`、`tdd-skip`、每 Task 强制加载或 Skill failing-test Iron Law 残留。

**Runtime readback:** Codex/Cursor Skill 目录均链接当前仓库，Skill 正文即时生效；平台 hook/User Rule 的 `entry-revision` 已提升到 `2026-07-23.2`。本轮不运行会复制入口文件的 installer，避免将共享工作树中另一周期尚未提交的 hook 变更一并部署。

### Task 12 full verification

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
```

### Task 12 traceability

| Requirement / AC | Owner |
|---|---|
| REQ-048–053 / AC-031–033 | Task 12 |
| REQ-054 / AC-034 | Task 12 |

**Pass gate:** TDD 仅按需加载；所有切片仍有明确测试/验证；full verification 和安全门禁不变。

## Addendum — Mid-session 完整门禁按风险加载（2026-07-23）

**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — 同一短入口合同跨 Bash/PowerShell/平台指针同步，拆分会增加上下文与冲突成本`
**Goal:** 保留每轮短 re-entry，同时让明确分类的普通续写不再加载完整 Mid-session reference。
**Engineering envelope:** outcome 为完整 reference 按风险加载；sibling surfaces 为入口 Skill、Bash/PowerShell hook、Cursor/Copilot 指针及 re-entry references；source of truth 为 REQ-048–051；impact-scope 为所有产生或解释 Mid-session 加载条件的规则与静态合同；完整验证集见 Task 12。
**Compact perspectives:** HOLD SCOPE；不改变工程交付范围和安全门禁；无 UI；DevEx 收益是减少高频约 8.6 KB reference 读取；触发漂移由跨平台静态合同和运行时 readback 暴露。

### Task 12: 短入口分类与完整门禁窄触发

**Files:**

- Modify: `sop_documentation/2026-07/sop-token-efficiency/backend/design.md`
- Modify: `sop_documentation/2026-07/sop-token-efficiency/backend/plan.md`
- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/references/mid-session-addition-gates.md`
- Modify: `.claude/skills/use-sangfor-sop/references/auto-entry-when-no-skill.md`
- Modify: `.claude/skills/use-sangfor-sop/references/cursor-tools.md`
- Modify: `.claude/skills/use-sangfor-sop/references/hooks-by-platform.md`
- Modify: `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md`
- Modify: `.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md`
- Modify: `hooks/sangfor-sop-session-start`
- Modify: `hooks/sangfor-sop-session-start.ps1`
- Modify: `hooks/cursor-sangfor-sop-entry.user-rule.md`
- Modify: `hooks/copilot-sangfor-sop-entry.instructions.md`

**Test route:** `Skill-policy static contract — RED 先锁定窄触发、宽触发禁止项与跨平台运行时语义，再修改规则正文`
**Review risk:** `default`

- [x] **Step 1 RED:** 新合同首次失败于入口 Skill 缺少“明确分类不加载”；差异审查扩展 sibling 后再次失败于 `platform-todo-sync.md`，证明旧入口及间接 cross-reference 都会诱发普通续写加载完整文件。
- [x] **Step 2 GREEN:** 已同步入口 Skill、完整门禁、Bash/PowerShell hook、Cursor/Copilot 指针与相关 reference；明确分类走短入口，完整文件仅用于 ambiguity/invalidation/recovery。
- [x] **Step 3 self-review:** Q&A 不读 plan/Todo；same-path addition 仍先更新 artifact/Todo；new scope 仍重锁完整 envelope；correction invalidation、首次 closeout 与未变化 push retry 均保留唯一入口。
- [x] **Step 4 Verify:** compact contract、迁移回归、hook 语法、diff check 和定向宽触发扫描均通过；Codex re-entry 输出为 1,388 bytes，并由 1,600-byte 合同约束。

### Task 12 full verification

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
rg -n -i "mid-session-addition-gates|classification changes work|classification affects work|change, resume|every new user message" \
  .claude/skills/use-sangfor-sop hooks scripts/test-compact-coordination-profile.sh
```

### Task 12 traceability

| Requirement / AC | Owner |
|---|---|
| REQ-048–049 / AC-031 | Task 12 |
| REQ-050 / AC-032 | Task 12 |
| REQ-051 / AC-033 | Task 12 |

**Pass gate:** 明确分类不读取完整 reference；窄触发与跨平台安全动作均有静态及运行时证据。

## Addendum — 风险校准覆盖率与验证收据复用（2026-07-24）

**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — 单一策略合同跨计划、执行和验证消费面同步，委派会重复加载同一上下文`
**Goal:** 保留最终 100% 覆盖率硬门禁，同时解除覆盖率要求与 TDD RED 顺序之间的机械绑定，并让严格限定的 evidence-only artifact 回写复用已有 full-verify receipt。
**Engineering envelope:** sibling surfaces 为标准/紧凑 plan、plan body、execution envelope、verification Skill、SOP 入口、分支收尾与静态契约；source of truth 为 REQ-055–060；impact-scope 为所有生成或执行覆盖率及 receipt 规则的权威文件；完整验证集见 Task 13。
**Compact perspectives:** 通用风险分类，不引用单一会话或技术栈；高风险测试和完整 ship 验证不降级；无 UI；失败由跨场景静态合同和仓库全量验证显式暴露。

### Task 13: 风险校准测试证据与 artifact-only receipt 补充

**Files:**

- Modify: `scripts/test-compact-coordination-profile.sh`
- Modify: `.claude/skills/sangfor-writing-plans/SKILL.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-body-sections.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md`
- Modify: `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md`
- Modify: `.claude/skills/sangfor-verification-before-completion/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md`

**Test strategy:** `verification-only — Skill-policy；静态契约 + 三类通用场景 + 完整仓库验证`
**Review risk:** `default`

- [x] **Step 1 baseline:** 契约首次失败于覆盖率与风险/TDD规则未分离，证明计划层会把覆盖率门禁和实现顺序混为一谈。
- [x] **Step 2 change:** 已就地修改计划模板、§A、执行门禁、compact 模板、verification receipt、入口与 finishing 消费端；本次纠正恢复最终 100% 硬门禁，保留三档 TDD 策略、完整 affected ship set、集成/运行时证据与 fail-closed 失效。
- [x] **Step 3 focused verify:** 静态契约通过；低风险明确合同仍完成 100% 覆盖但无需 RED，复杂状态机可走 `test-first`，普通实现可走 `test-required`。
- [x] **Step 4 full verify:** 纠正后的完整命令集一次通过；候选 patch-id `6d726708754e232203e087b4bdf858a9d09f2117`。本行状态回写按新合同记录为 evidence-only artifact supplement，未改变交付投影。

```bash
bash -n hooks/sangfor-sop-session-start
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
```

### Task 13 traceability

| Requirement / AC | Owner |
|---|---|
| REQ-055–057 / AC-035–036 | Task 13 |
| REQ-058–060 / AC-037–038 | Task 13 |

**Pass gate:** 无统一覆盖率常量；逐文件证据和高风险升级仍在；full verify 对同一交付状态只执行一次，artifact-only 复用条件缺一即失效。

**Full-verify receipt:** `valid`；commands=`bash -n hooks/sangfor-sop-session-start` + compact contract + migration regression + `git diff --check`；result=`all exit 0`；verified-state=`candidate patch-id 6d726708754e232203e087b4bdf858a9d09f2117`；recorded-at=`2026-07-24T09:14:54+0800`。

**Artifact supplement:** `valid`；paths=`本 plan.md`；delta=`仅 Step 4 checkbox、纠正后实际结果与 receipt`；delivery-projection-before=`e9503e204d16e41733c314019cf284a7d271743a`；checks=`git diff --check + delivery projection fingerprint equality`。
