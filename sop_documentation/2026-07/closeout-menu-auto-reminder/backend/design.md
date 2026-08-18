# 收尾菜单自动提醒 — Design

**Document language:** `zh-CN`
**Work type:** `defect`
**Dialogue:** `collapsed`
**Rationale:** 用户明确指出现行会话在执行完成后不再主动进入收尾提示，并要求修复后进行压力测试；仓库历史和当前收尾规则已定位到该回归的直接契约冲突。
**Residual assumptions / open questions:** 无。修复边界是自动展示收尾菜单，不授权自动 push、PR 或其他外部动作。
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

### Problem and expected behavior

最近的 closeout ordering 修订正确地阻止了未经结构化选择的 push，但同时把“主动展示收尾菜单”和“等待用户选择后的动作”混成了一个暂停点。结果是执行流程结束后，助手不在同一轮输出下一步菜单，用户必须再次提醒。

目标是恢复自动推进到收尾菜单：验证和本地收尾完成后，助手 MUST 在当前回合展示固定三项菜单；菜单本身不是 push 授权。用户选择后，才执行对应动作。

### Product approaches

1. **推荐：自动进入菜单，动作仍需选择。** 保留现有安全边界，同时恢复可见的下一步提醒。
2. 自动默认选择“不推送”。安全但会改变现有交付决策，且仍可能让用户误解为流程已结束。
3. 自动选择“推送”。违反当前显式授权和部署交接门禁，排除。

## Specification (SDD)

### Scope

- In: `sangfor-executing-plans`、`sangfor-finishing-a-development-branch`、`use-sangfor-sop` 的收尾触发与用户提示契约；对应压力测试。
- Out: 自动 push/PR、业务代码、分支策略、验证命令集、外部部署动作。

### Requirements

- **REQ-001:** 当实现任务、验证和必要的本地提交完成，且当前周期没有结构化 closeout choice 时，执行流程 MUST 在同一轮加载收尾规则并输出三项收尾菜单。
- **REQ-002:** 收尾菜单 MUST 被定义为“下一步提醒/等待选择”，不得被解释为 push、PR 或部署授权。
- **REQ-003:** 已有当前周期结构化 choice 时 MUST 跳过重复菜单并继续执行该 choice；无 choice 时 MUST NOT 自动执行外部动作。
- **REQ-004:** 压力测试 MUST 覆盖正常完成、未授权安全停留、已有 choice、验证失败和重复提醒五类场景。

### Acceptance criteria

- **AC-001:** 规则文本明确写出“同一轮主动展示菜单”，且 executing 与 finishing 的措辞一致。
- **AC-002:** 规则文本同时保留“菜单不等于授权”和“未选择不得 push/PR”。
- **AC-003:** 自动化压力测试对五类场景全部给出可观察的 PASS/FAIL 结果。
- **AC-004:** 现有 closeout ordering、deployment handoff 和 unchanged push retry 约束不被删除或放宽。

### Edge cases / assumptions

- 验证失败时不展示完成型收尾菜单，而是报告失败并停在验证门。
- 菜单重复发送属于同一回合的单次提醒；后续用户消息若没有新状态，不得重新执行收尾动作。
- 本变更是 Skill/文档契约修复，使用静态契约与压力场景测试，不引入运行时服务。

## Phase 2 — Technical approach

### Selected approach

在 `sangfor-executing-plans` 的完成后续流程增加“同轮调用 finishing 并展示菜单”的明确动作；在 finishing Skill 中把菜单定义为自动提醒，并保留 choice gate。同步 `use-sangfor-sop` 的完成门禁摘要，避免入口层把“resolve choice”误读成“等待下一轮用户消息”。

### Verification and failure handling

新增独立 shell 压力测试，读取三份权威 Skill，验证正向词组、禁止自动动作的护栏、五类场景矩阵，以及跨文件无矛盾的顺序。全仓库现有 compact 协议测试继续运行。
