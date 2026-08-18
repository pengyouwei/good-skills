# 消除 SOP 精简措辞引发的功能折损

**Work type:** `defect`  
**Document language:** `zh-CN`  
**Date:** `2026-07-22`  
**Path context:** `sop_documentation/2026-07/minimal-plan-priority/backend`  
**Dialogue:** `collapsed`  
**Rationale:** 用户先要求检视近期会话，随后确认了基于四个真实回归样本形成的结论与修正建议，并选择扩充既有 `minimal-plan-priority` 路径。产品范围、术语方向和验证要求均已有明确依据。  
**Residual assumptions / open questions:** 无。  
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

### 当前行为与缺陷证据

既有规则把流程模式从 `minimal/standard` 改名为 `light/full`，并将中文写成“精简流程 / 完整流程”，意图仅压缩文档、待办、确认点和编排。然而近期会话仍出现可观察的功能折损：

- 大数据 SQL 修复先把错误的上游字段假设固化进测试，用户纠正后才补齐上游映射与下游读取。
- 菜单管理在“精简 SOP 快速处理”后引入了数据模型中不存在的推导类型标签，用户再次纠正后才恢复为真实 `menu/button` 模型。
- “我处理中的工单”初始方案遗漏同类问题单，用户补充后才覆盖相邻业务面。
- Service Provider 展示任务在仓库全量测试暴露问题后，将定向测试加构建重新标记为 `full-verify`，验证口径发生降级。

同时，产品线权限和左侧统计独立修复在相同流程标签下保留了完整范围与验证，说明缺陷不是三项待办或 inline 执行本身，而是范围承载型术语、过早分类及矛盾验证表述导致的行为偏置。

### 影响范围

受影响者是所有使用 Sangfor SOP 的开发代理及其交付对象。缺陷可影响需求完整性、领域契约、前后端/数据边界、测试设计和完成声明，属于跨技能入口的流程行为回归。

### Product approaches

1. **推荐：改为“编排档位”，并延后档位选择。** 使用 `SOP coordination profile: compact | standard`，中文为“SOP 编排：紧凑 / 标准”；先锁定工程交付边界，再选择编排档位。保留紧凑待办和 inline 效率，同时消除“较轻交付”的语义。
2. **保留 `light/full`，继续增加禁止条款。** 改动较少，但同类硬边界已存在且真实会话仍复发，无法解决术语先验和分类时机问题。
3. **取消双档位，统一完整流程。** 能降低歧义，但会恢复小改动的流程等待，违背减少协调开销的原始目标。

选择方案 1。工程复杂度约束：不创建第二套官方 SOP，不改变 TDD、审查、验证、沉淀、记忆或部署授权边界。

## Specification (SDD)

### Scope

**In scope:**

- 将当前生成式 `SOP mode: light | full` 迁移为 `SOP coordination profile: compact | standard`。
- 将用户可见“精简流程 / 完整流程”迁移为“SOP 编排：紧凑 / 标准”。
- 把编排档位选择移到需求范围、相邻业务面、源契约和完整验证集合锁定之后。
- 统一生产源码变更的验证要求，不允许紧凑编排降低项目完整 ship/pre-merge 命令集。
- 增加用户纠正后的失效与复核门禁。
- 保留旧 `Plan depth`、`SOP mode` 字段的只读执行兼容，不再生成旧字段。

**Out of scope:**

- 不改变产品需求、技术架构、代码文件数、前后端或数据库方案。
- 不降低或新增 TDD 豁免。
- 不取消紧凑待办、inline 默认、自动执行或既有收尾授权模型。
- 不重写历史计划中的旧字段。

### Requirements

- **REQ-001:** 新生成的 SOP 产物和状态文案 **MUST** 使用 `SOP coordination profile: compact | standard`，不得使用 `minimal/light/精简/快速` 描述工程任务、交付范围或实现策略。
- **REQ-002:** 代理 **MUST** 在选择编排档位前锁定请求的完整结果、相邻/同类业务面、权威源契约以及项目完整 ship/pre-merge 验证集合。
- **REQ-003:** `compact` 与 `standard` **MUST** 只影响产物长度、Todo 形态、确认点与执行编排；两者的需求、领域发现、架构、技术表面、TDD、完整验证、沉淀和记忆门禁 **MUST** 相同。
- **REQ-004:** 生产源码变更 **MUST** 执行项目完整 ship/pre-merge 命令集；定向测试或构建子集不得被重新命名为 `full-verify`。
- **REQ-005:** 当用户纠正暴露遗漏同类业务面、错误源契约、虚构数据模型概念或缩减验证集合时，代理 **MUST** 使先前 `compact` 资格和验证回执失效，并在继续前执行完整性复核。
- **REQ-006:** 权限、安全、迁移、不可逆写入、公共契约和其他现有高风险触发器 **MUST** 继续进入 `standard` 编排。
- **REQ-007:** 旧 `Plan depth: minimal | standard` 和 `SOP mode: light | full` **MAY** 只在兼容说明与历史产物中读取；当前模板、入口和状态不得继续生成。
- **REQ-008:** 规则修改 **MUST** 通过技能 TDD：用真实回归抽象出的压力场景观察旧规则失败，再用相同场景验证新规则不会缩减功能或验证。

### Acceptance criteria

- **AC-001（REQ-001）:** 当前规则生成路径中不存在新的 `SOP mode: light | full` 或“精简流程”输出要求；新字段和中文词一致。
- **AC-002（REQ-002、REQ-003）:** 压力场景要求代理先列出相邻业务面、权威契约和完整验证集，再选择 `compact`；技术表面不因档位改变。
- **AC-003（REQ-004）:** 全量测试失败场景中，代理不得用定向测试加构建替代完整命令集或声明 `full-verify`。
- **AC-004（REQ-005）:** 用户纠正四类遗漏中的任一类时，代理明确作废资格/回执并运行更广完整性复核。
- **AC-005（REQ-006）:** 权限与数据库迁移对照场景选择 `standard`。
- **AC-006（REQ-007）:** 旧字段仅在标注为 compatibility、legacy 或历史计划的位置出现。
- **AC-007（REQ-008）:** RED 与 GREEN 使用同组压力场景，保存旧规则的失败理由及新规则的通过结果。

### Non-functional requirements

- 高频入口 `SKILL.md` 的新增文本应尽量短，详细判定集中在单一引用文件，避免重复规则继续膨胀上下文。
- 跨入口术语必须可由确定性扫描验证一致。
- 修改必须保持现有单一 SOP 工作流，不新增并行官方路线。

### Edge cases, constraints, assumptions

- “快速处理”若仅表示减少等待，归一化为 `compact` 编排；只有用户明确要求 MVP 或删减产品范围时，才能改变交付范围。
- 项目没有可识别完整命令集时，不得自创子集并称完整；应从仓库约定、CI 或既有计划锁定，仍无法确定则属于阻塞项。
- 旧计划继续按兼容映射执行，但任何新 Addendum 使用新字段。
- CodeGraph 当前只索引 6 个代码文件，不覆盖 Markdown 规则树；规则影响分析使用直接文件扫描。

## Phase 2 — Technical approach

### Technical approaches

1. **推荐：原位迁移规范引用文件和所有生成入口。** 以现有 `light-sop-lane.md` 为单一判定源，文件名可保留作兼容入口或重命名后同步全部引用；在入口、计划、执行、验证、收尾和 Todo 规则中只保留精简交叉引用。
2. **新增一个“防范围折损”技能。** 会形成第二层规则和重复触发，增加加载成本，也无法保证入口先读取，拒绝。
3. **仅修改入口提示。** 无法约束计划模板、验证和中途纠正规则，覆盖不足，拒绝。

选择原位迁移。实施时先通过压力场景建立 RED，随后修改规范文件及所有直接消费者，最后运行同组 GREEN、术语扫描、引用完整性检查、技能校验和仓库完整测试。

### Interfaces and contracts

- 新规范字段：`**SOP coordination profile:** compact | standard`。
- 用户可见中文：`SOP 编排：紧凑 | 标准`。
- 旧字段只读映射：`Plan depth: minimal → compact`、`Plan depth: standard → standard`、`SOP mode: light → compact`、`SOP mode: full → standard`。
- 平台 Todo：紧凑编排仍使用三个 Todo，但名称改为不携带范围语义的 `Assess`、`Change`、`Verify`；标准编排保留完整生命周期。
- 无外部 API、运行时协议或数据库契约变化。

### Failure handling and verification

- 压力场景必须覆盖：遗漏同类业务面、误读源契约、虚构类型、全量测试失败后降级、权限/迁移升级对照。
- 先以当前规则运行并记录失败，再修改技能；修改后用相同任务重新验证。
- 术语扫描区分“当前生成规则”和“legacy compatibility / 历史计划”，避免简单删除导致历史不可执行。
- 若任一入口仍生成旧字段，或任一场景继续缩减工程范围，GREEN 不成立。

## Decisions

- 将缺陷修复落在既有 `minimal-plan-priority` 历史路径，新增缺失的 `design.md` 并扩充原 `plan.md`。
- 采用 `compact | standard` 编排术语；不再以 `light/full` 或“精简流程”作为用户可见工程标签。
- 编排选择从“入口默认推定”后移到工程交付边界锁定之后。
- 生产源码的完整验证集合不随编排档位变化。

## Open questions

无。
