# 受影响服务范围验证 — Design

**Work type:** `feature`
**Document language:** `zh-CN`
**Date:** 2026-07-23
**Path context:** `sop_documentation/2026-07/affected-service-verification/backend`
**Dialogue:** `collapsed`
**Rationale:** 用户明确指出每次验证全部模块、构建全部服务浪费资源，并确认期望按改动文件的实际引用关系选择验证对象；上一轮已明确采用反向依赖传递闭包，并在全局变更或分析不确定时回退全量。
**Residual assumptions / open questions:** 无
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

当前 full-verify 规则要求执行计划或项目列出的完整命令集，但没有要求计划在列命令前解析本次改动的影响范围。代理容易把“完整”误解为“整个仓库”，导致未引用改动的模块和服务也被重复验证、构建。

目标是把 full-verify 定义为：**完整覆盖本次待交付改动的可证明影响闭包**。范围选择必须保守且可审计；节省资源不能以漏掉间接消费者为代价。

### Product approaches

1. **推荐：影响闭包驱动的 full verify。** 从改动文件映射直接模块，沿反向依赖计算传递消费者直至可部署服务，执行该闭包的完整命令集；分析不确定时回退全量。
2. 继续默认全仓验证。安全直观，但在多服务仓库持续浪费构建资源，拒绝。
3. 仅验证直接改动模块。成本最低，但会漏掉间接依赖服务，拒绝。

### Multi-role challenge

- **Value:** 减少与改动无关的构建和测试等待。
- **Engineering guardrail:** 影响范围必须来自仓库权威的所有权/依赖/构建图或可验证的等价证据，不能靠文件名猜测。
- **DevEx:** 输出必须解释为何选择或跳过每个服务，并明确是否触发全量回退。
- **Failure visibility:** 任一文件无法映射、依赖图不完整或出现全局触发文件时，必须明显回退全量而不是静默缩小。

## Specification (SDD)

### Scope

**In scope:**

- 定义改动基线、文件到模块映射、反向依赖传递闭包、可部署服务根与全局门禁的范围解析契约。
- 要求 standard/compact 计划在 full 命令集前记录影响范围证据和精确命令。
- 同步各平台 bounded entry 与生命周期引用，使工程边界在计划前显式包含 `impact-scope`。
- 让 full-verify receipt 记录范围解析依据，并在相关依据变化时失效。
- 通过静态契约测试约束关键措辞和 fail-safe 行为。

**Out of scope:**

- 不为任一具体 monorepo 实现通用依赖图分析器。
- 不绕过项目 CI、pre-push hook 或仓库明确规定的全仓命令。
- 不把“没有受影响服务”解释为“无需验证”；模块级或全局适用门禁仍须执行。

### Requirements

| ID | Requirement |
|----|-------------|
| REQ-001 | full 命令集在计划阶段 MUST 先基于待交付 diff 的权威基线解析影响范围，再列出精确命令；“full” MUST 表示该已解析范围内的完整 ship/pre-merge 集，而非默认整个 monorepo。 |
| REQ-002 | 影响范围 MUST 包含改动文件的直接所属模块、反向依赖传递闭包、最终可部署服务根，以及项目规定对该类改动适用的共享/全局门禁。 |
| REQ-003 | 直接或传递引用改动模块的服务 MUST 验证；可证明不在影响闭包内的服务 SHOULD 跳过，并记录排除依据。 |
| REQ-004 | 发生未映射文件、所有权歧义、依赖/构建图缺失或陈旧、动态/生成耦合无法证明、权威 diff 基线不可用、或项目声明的全局触发文件时，范围解析 MUST fail closed 并回退仓库全量命令集。 |
| REQ-005 | 若仓库权威 ship/pre-merge 命令本身只提供全仓入口，计划 MUST 执行该入口；代理 MUST NOT 自行用推测出的子集替代。 |
| REQ-006 | full-verify receipt MUST 记录 diff 基线、改动文件指纹、受影响模块/服务、范围解析依据或全量回退原因、完整命令集，并在这些依据或依赖配置变化时失效。 |
| REQ-007 | 日志/交接 SHOULD 输出直接模块、传递模块、受影响服务、跳过服务及原因、全量回退状态；不得只输出无依据的数量。 |

### Acceptance criteria

| ID | Criterion | Traces |
|----|-----------|--------|
| AC-001 | 公共验证权威明确 affected-scope 解析顺序、反向依赖传递闭包和可部署服务根。 | REQ-001, REQ-002 |
| AC-002 | 计划模板要求范围证据、跳过依据、全局门禁与精确命令，不再默认所有服务。 | REQ-001, REQ-003, REQ-007 |
| AC-003 | 未映射/歧义/图不完整/全局触发/权威全仓入口等场景全部回退或保留全量。 | REQ-004, REQ-005 |
| AC-004 | receipt 绑定范围解析依据，后续状态校验覆盖影响图与相关配置。 | REQ-006 |
| AC-005 | 静态契约测试在规则缺失时失败，在所有权威面同步后通过。 | REQ-001–REQ-007 |

### Non-functional requirements

- 规则 MUST 与现有 subset ban 兼容：禁止的是遗漏**已解析完整命令集**，不是禁止可靠的影响范围解析。
- 规则 SHOULD 保持技术栈无关，不假定 Nx、Bazel、Go workspace、pnpm 或其他特定工具。
- 范围决策 MUST 可审计、可复现，并优先复用仓库/CI 已有 affected 机制。

### Edge cases, constraints, assumptions

- 共享协议、代码生成器、根构建配置、workspace/锁文件是否全量触发由仓库权威规则决定；无法证明局部影响时回退全量。
- 文档-only 改动仍按现有 content verification 路线，不制造应用服务构建。
- 测试文件改动至少影响其所属测试目标；不得仅因未改生产文件而跳过。
- 删除或重命名文件也属于 changed-file 输入，必须使用基线侧所有权/依赖信息补充解析。

## Phase 2 — Technical approach

### Technical approaches

1. **推荐：在现有单一权威中加入 scope-resolution gate，消费者只引用。** 更新 `sangfor-verification-before-completion` 为规范源；计划模板定义输入字段；tiers、各平台 bounded entry、生命周期引用与 finishing 只同步关键语义。
2. 每个技能独立复制完整算法。可见性高但容易漂移，拒绝。
3. 仅改示例文案。不能约束计划和 receipt，拒绝。

### Interfaces and contracts

范围解析记录采用文本契约：

```text
impact-scope:
baseline: <authoritative diff base>
changed-files: <deterministic fingerprint/list>
direct-modules: <owners>
transitive-modules: <reverse dependency closure>
affected-services: <deployable roots>
global-gates: <applicable repository gates>
excluded-services: <service + proof>
fallback: none | full-repo — <reason>
commands: <entire resolved command set>
```

full-verify receipt 引用或内嵌该记录，并把所有权/依赖/构建配置身份纳入 `verification-context`。

### Decisions

- “完整验证”改为“影响范围解析后，对该范围执行完整验证”。
- 依赖判断使用反向传递闭包，不只查直接 import。
- 节省资源只适用于有权威证据的排除；不确定即全量。
- 现有项目全仓命令仍是权威时，不允许 SOP 私自拆分。

## Open questions

无。
