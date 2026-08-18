# SOP 薄入口与动态加载 — Design

**Work type:** `other`
**Document language:** `zh-CN`
**Date:** 2026-07-24
**Path context:** `sop_documentation/2026-07/sop-entry-dynamic-loading/backend`
**Dialogue:** `collapsed`
**Rationale:** 用户明确提出入口不应以 8K 为设计目标，并确认按 SOP 优化为动态加载；前序对话已确定事故复盘规则应按需加载，既有 affected-service 文档应纳入本轮优化计划。
**Residual assumptions / open questions:** 无
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

`use-sangfor-sop` 当前正好达到 8,000 bytes。8K 原本是防止入口无限增长的上限，却逐渐成为内容压缩目标，导致新增规则时需要改写无关段落，也让每次工程入口加载大量并非当前场景所需的细节。

本轮目标是把入口改成稳定路由器：始终保留工程进入、安全、验证和授权硬门；将事故复盘、Path/Todo、资源纪律、平台细节等场景规则拆到 references，并以明确触发条件动态加载。已有“受影响服务范围验证”设计与计划作为 full-verify 影响范围的权威背景一并纳入版本控制，不重写其需求。

### Product approaches

1. **推荐：薄入口 + 显式场景路由。** 入口保留不可绕过的决策和 phase Skill 映射，详细协议按触发加载；兼顾安全、可发现性和 token 成本。
2. 继续维持 8K 单文件。改动最少，但新增规则持续挤压无关文案，拒绝。
3. 将入口缩成纯目录。体积最低，但关键安全门依赖二次加载，存在绕过风险，拒绝。

### Guardrails

- 动态加载只能移动场景细节，不能移动工程入口、artifact-before-production、验证、危险操作、push/PR 授权等硬门。
- reference 必须有入口触发词和单一职责，不能要求代理预加载全部 references。
- 入口体积阈值是回归门禁，不是填充目标。
- affected-service 文档只作为本轮纳入版本控制的既有权威材料，不借机扩大其实现范围。

## Specification (SDD)

### Scope

**In scope:**

- 将事故复盘规则移动到独立 reference，并只在 incident summary / retrospective / SOP case review 场景加载。
- 将入口中的可延迟细节收敛为按需引用，保留核心硬门和 phase Skill 路由。
- 将入口预算从“≤8K 兼容上限”收紧为更低的实际回归阈值。
- 增加静态契约，验证核心门禁仍在入口、动态规则存在明确触发器且不会被默认预加载。
- 纳入 `affected-service-verification` 的 design/plan artifacts。

**Out of scope:**

- 不改变 compact/standard 的工程范围、测试强度或 full-verify 语义。
- 不改变 hook 的 4K/1.6K 运行时预算。
- 不新增运行时状态机、自动 reference loader 或平台插件。
- 不修改具体业务服务、CI 或部署配置。

### Requirements

| ID | Requirement |
|---|---|
| REQ-001 | `use-sangfor-sop` MUST 保留工程进入、非工程 bypass、工程包络、artifact-before-production、测试策略、full-verify、危险操作及 push/PR 授权硬门。 |
| REQ-002 | 事故复盘的证据约束 MUST 位于独立 reference，并由入口明确指示仅在事故总结、复盘或以个案优化 SOP 时加载。 |
| REQ-003 | Path/Todo、平台映射和资源纪律等细节 SHOULD 通过职责单一的既有或新增 references 动态加载；入口 MUST NOT 要求预加载全部 references。 |
| REQ-004 | 入口文件 MUST 小于 5,000 bytes；该阈值是最大值，不是目标值。 |
| REQ-005 | 静态契约 MUST 验证核心硬门仍在入口、事故复盘 reference 的事实/假设/建议分离和禁止无证据泛化语义、以及按需加载触发。 |
| REQ-006 | `affected-service-verification` design/plan MUST 纳入版本控制，且其影响闭包与 fail-closed 规则不得因入口拆分而弱化。 |

### Acceptance criteria

| ID | Criterion | Traces |
|---|---|---|
| AC-001 | 入口小于 5,000 bytes，且契约脚本仍命中全部不可延迟硬门。 | REQ-001, REQ-004 |
| AC-002 | 事故复盘规则位于独立 reference；入口只有触发与指针，默认工程入口不加载正文。 | REQ-002, REQ-003 |
| AC-003 | 契约测试能在 reference 缺失、触发指针缺失、无证据泛化禁令缺失时失败。 | REQ-005 |
| AC-004 | compact、跨平台 hook 预算、Bash 语法、diff check 与安全扫描继续通过。 | REQ-001, REQ-005 |
| AC-005 | affected-service design/plan 被跟踪，内容与当前影响范围规则一致。 | REQ-006 |

### Edge cases / assumptions

- 如果入口压缩导致核心硬门只能靠 reference 才可见，应恢复该硬门，而不是放宽测试。
- reference 名称和触发语义必须跨平台中立；hook 仍只负责加载入口，不直接加载场景 reference。
- 事故记录不可用时，复盘只报告证据缺口和最小流程修正，不生成技术根因。

## Phase 2 — Technical approach

### Recommended architecture

1. `use-sangfor-sop/SKILL.md` 保留 trigger boundary、entry/re-entry、phase routing、artifact/test/closeout hard gates。
2. 新增 `references/incident-retrospectives.md`，承载事实、假设、建议分层和反过拟合规则。
3. 入口以一行 trigger pointer 路由该 reference；Path/Todo、平台和 phase 细节继续指向既有 references/Skills。
4. `scripts/test-compact-coordination-profile.sh` 将入口阈值改为 `< 5000 bytes`，并增加 reference 内容及动态触发断言。
5. 运行现有 compact 契约、Bash 语法、diff check 和权威范围安全扫描；不修改 hook 运行时预算。

### Verification strategy

本轮为 Skill-policy 静态契约变更，使用 `sangfor-writing-skills` 的 contract validation：

- 修改前新增入口预算和 reference 断言，观察 RED。
- 实现拆分后运行同一脚本获得 GREEN。
- 对最终候选状态执行计划列出的完整验证集并绑定 receipt。
