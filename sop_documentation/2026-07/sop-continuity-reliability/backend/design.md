# SOP 连续执行与可见交付

**Work type:** `other`  
**Document language:** `zh-CN`  
**Date:** 2026-07-27  
**Path context:** `sop_documentation / 2026-07 / sop-continuity-reliability / backend`  
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

压缩、侧聊和长任务会使执行者丢失当前 SOP 阶段；现有规则虽要求 re-anchor，却未把它提升为恢复后的必经动作。用户需要的是自动续跑到收尾，而不是靠再次输入“继续”。同时，E2E 必须能从完整改动面自然推导，部署清单必须在最终结果中可见。

### Product approaches

1. 仅增加提醒文字：成本低，但仍依赖执行者记住规则。
2. 用短状态机契约、验收映射和场景测试固定恢复路径：推荐，能覆盖压缩与遗漏。

## Specification (SDD)

### Scope

**In scope:** SOP 入口、执行恢复、验证、部署交付及其静态压力测试。  
**Out of scope:** 改变产品服务的运行时行为，或自动执行外部部署。

### Requirements

- **REQ-001:** 活跃的标准 SOP 周期在压缩、恢复或侧聊后 MUST 先恢复当前生命周期与首个未完成任务，并自动继续至 `L-Artifacts`，除非用户明确取消或要求暂停。
- **REQ-002:** 验证计划 MUST 将每个 REQ/AC 映射到确定性证据；跨服务、配置、身份或发布路径 MUST 映射 E2E/集成场景，未采用时须记录替代证据。
- **REQ-003:** 任何 push/PR 前 MUST 展示分支、服务和脚本；最终交付回复 MUST 再次包含该部署清单或明确“无需部署变更”。
- **REQ-004:** 上述契约 MUST 由独立于说明文字的压力场景测试覆盖。
- **REQ-005:** Codex 存在 active goal 时，SOP MUST 将其作为首要续跑状态；缺少 goal 不得被解释为暂停或完成授权。仅在当前平台权限明确允许时创建/更新 goal，避免 Skill 文本越过工具权限。
- **REQ-006:** “指令不清”只在仓库、已确认的设计/计划与既有用户指令均无法消解、且答案会实质改变交付结果时才可停止执行。

### Acceptance criteria

- **AC-001:** 入口和执行恢复文本均含“读取状态、恢复、自动续跑、显式取消/暂停例外”。
- **AC-002:** 验证规则要求 REQ/AC→证据映射及跨边界 E2E/集成映射。
- **AC-003:** 部署清单同时在操作前和最终交付位置被要求。
- **AC-004:** 测试脚本能在删除任一关键契约时失败。
- **AC-005:** Codex re-entry 文本同时包含 active-goal 优先、无 goal 不可停、权限边界三个断言。
- **AC-006:** 执行器不再把普通的 `instruction unclear` / `don't understand` 作为独立停止条件，并保留实质决策与授权边界。

### Non-functional requirements

规则保持短小；恢复锚点优先于长篇参考文档，避免重新引入每轮加载大量上下文。

### Edge cases, constraints, assumptions

纯 Q&A 不恢复或改动 Todo。没有部署变更时仍须在最终结果显式说明。

## Phase 2 — Technical approach

### Technical approaches

1. 只调整 `SKILL.md`：无法确保安装入口及测试一致。
2. 同步调整 hook、执行/验证引用和压力测试：推荐，覆盖提示、执行与回归防护三层。
3. 将 goal 视为唯一状态机：不可行；goal 的创建权限属于平台/system 层，Skill 只能在已授权时调用，必须保留 Todo/plan 作为跨平台恢复源。

### Interfaces and contracts

不改变外部 API；变更的是各平台安装后读取的 SOP 文本契约与 shell 测试输出。

## Decisions

- 采用标准编排与 inline 执行：改动集中于相互耦合的 SOP 规则和测试。
- Codex active goal 是优先续跑租约而非替代 Todo/plan 的唯一状态；无 goal 时仍按活跃 Todo 自动续跑，避免把平台状态缺失误判为终止。
- 使用静态压力场景验证规则存在性与关键顺序；真实模型压缩行为无法由仓库脚本完全模拟。

## Open questions

无。
