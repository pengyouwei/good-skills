# Sangfor SOP 研发工作流汇报版

> 面向汇报讲解：每页一个观点，图示优先，文字只保留讲述锚点。执行细节仍以 `.claude/skills/` 为准。

---

## Slide 1 — 一句话结论

![汇报结论](./07_report_summary.png)

**SOP 的价值：** 把“我觉得做完了”变成“我能证明做完了”。

- 统一入口：先路由、锁路径、确认工具。
- 双轨沉淀：平台 Todo 管当前执行，`plan.md` 管长期追溯。
- 证据闭环：Review、Verification、Memory、Artifact 四个门禁一起防误判。

---

## Slide 2 — 主链路：一次任务怎么走

![整体工作流概览](./01_overall_workflow.png)

**讲述顺序：**

1. Entry 先定状态、路径和工具。
2. Design / Plan 把“做什么”和“怎么做”沉淀下来。
3. Implement 按计划推进，必要时 TDD。
4. Close 阶段用证据收口，而不是靠口头判断。

---

## Slide 3 — 三条轨道同时跑

| 轨道 | 载体 | 解决的问题 |
|---|---|---|
| 决策轨 | `design.md` | 为什么做、做什么、不做什么、怎么验收 |
| 执行轨 | 平台 Todo + `plan.md` | 当前做到哪一步、下一步是什么、谁能接手 |
| 完成轨 | Review / Verify / Memory / Artifact Gate | 如何证明交付可信、可复用、可追溯 |

**关键判断：** 只要三条轨道有一条断了，就不能轻易说“完成”。

---

## Slide 4 — 设计与计划：从想法到可执行

![头脑风暴与计划审查细节](./02_brainstorming_detail.png)

**设计阶段输出：**

- Phase 1：上下文与方案判断。
- SDD：Scope、REQ、AC、边界和假设。
- Phase 2：落地方式、文件影响、接口/契约。

**计划阶段输出：**

- Multi-perspective checklist。
- SOP lifecycle envelope。
- Task 0、Tasks 1..N、Task N+1..N+3。

---

## Slide 5 — 平台 Todo 和 plan.md 的分工

| 对比项 | 平台 Todo | `plan.md` |
|---|---|---|
| 角色 | 实时执行轨 | 可提交沉淀 |
| 生命周期 | 当前会话 | 入库长期保留 |
| 主要风险 | 不同步会跑偏 | 不更新会失真 |
| 正确姿势 | 阶段推进时更新 | 同一回合勾选对应 checkbox |

**讲述点：** Todo 不是 `plan.md` 的替代品，`plan.md` 也不是实时进度条；两者必须同步。

---

## Slide 6 — 四个完成门禁

![四个完成门禁](./05_gate_matrix.png)

**完成声明前要同时回答：**

- Review Gate：有没有看完整影响面？
- Verification Gate：有没有 fresh output？
- Memory Gate：有没有沉淀或明确 skip？
- Artifact Gate：设计、计划、交付是否一致？

---

## Slide 7 — 执行阶段：失败时先证据后修

![执行阶段细节](./03_execution_detail.png)

**执行原则：**

- Task 0 先读 `design.md` 和 `plan.md`。
- 编码前先找可复用实现，禁止无理由重复编码或平行实现同一能力。
- 成熟通用能力优先使用可靠开源组件；自研轮子必须在计划中说明约束和理由。
- 涉及多语言时必须走统一 i18n / localization 逻辑，禁止每个功能或页面单独处理。
- 每个任务结束要更新 checkbox，并给出验证证据。
- 遇到测试失败、行为异常或工具异常，先进入系统化调试。
- 不用“应该可以”替代 fresh verification。

---

## Slide 8 — CodeGraph 经验：不要把可修复问题误判成阻塞

![CodeGraph 分层诊断](./06_codegraph_diagnosis.png)

| 现象 | 真实含义 | 处理 |
|---|---|---|
| `codegraph: command not found` | CLI / PATH 问题 | 安装或修 PATH |
| MCP 没有 `codegraph` | Agent MCP 未注册 | `codegraph install --target=<agent>` |
| `CodeGraph not initialized in <project>` | 项目缺索引 | 在项目根运行 `codegraph init -i` |
| CLI/索引正常但工具不可用 | 当前会话未刷新 | 重启或刷新 Agent |

**本次教训：** 当 MCP 已配置、CLI 也存在时，优先检查项目索引；不要直接要求用户回复 `codegraph-skip:`。

---

## Slide 9 — 分层架构：每层只负责一件事

![分层架构视图](./04_layered_architecture.png)

| 层级 | 关注点 | 代表技能 |
|---|---|---|
| L1 路由 | 状态、路径、技能选择 | `use-sangfor-sop` |
| L2 规范 | 设计、计划、验证、收尾 | brainstorming / writing-plans / verification |
| L3 执行 | 单线、子 Agent、并行、调试 | executing / subagent / debugging |
| L4 知识 | 记忆、技能维护 | memory / writing-skills |

---

## Slide 10 — 汇报收束：三件事要记住

![汇报结论](./07_report_summary.png)

1. **没有路径，不固定交付。** `Path: pending` 时先确认文档路径。
2. **没有计划，不进入执行。** `design.md` 决策，`plan.md` 拆任务。
3. **没有证据，不声明完成。** Review、Verify、Memory、Artifact gate 缺一不可。

---

## 附录 — 快速操作清单

```text
1. use-sangfor-sop：状态、路径、CodeGraph
2. sangfor-brainstorming：design.md + SDD
3. sangfor-writing-plans：plan.md + 多视角审查
4. 执行：TDD / plan checkbox / [plan] 进度
5. 收尾：Review -> Verification -> Finish -> Memory -> Artifact
```

---

## 附录 — 关联文档

- 快速推广说明：`一纸禅.md`
- 安装与仓库入口：`README.md`
- 技能真源：`.claude/skills/`
- CodeGraph 安装技能：`.claude/skills/sangfor-codegraph-setup/SKILL.md`
- 本汇报 PPT：`sop_documentation/SOP_Workflow_Guide.pptx`

**维护人：** 邹汶达 43913  
**更新：** 2026-06-15
