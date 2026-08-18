# 收尾菜单自动提醒 — Implementation Plan

**SOP coordination profile:** `standard`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — 三个 Skill 文件与一组契约压力测试共享同一收尾合同`
**Design:** `sop_documentation/2026-07/closeout-menu-auto-reminder/backend/design.md`
**Design confirmation:** `self-reviewed — no human decision items`
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-24`
**Document language:** `zh-CN`
**Work type:** `defect`

**Goal:** 验证完成后在同一回合主动展示收尾菜单，同时不扩大自动 push/PR 授权。

**Architecture:** 以 `sangfor-executing-plans` 负责流程推进、`sangfor-finishing-a-development-branch` 负责 choice gate、`use-sangfor-sop` 负责摘要路由；压力测试以三者的文本契约为输入。

**Test strategy:** `test-required — Skill 行为契约由 shell 压力测试覆盖；不加载生产 TDD Skill`

## Multi-perspective checklist (mandatory)

- [ ] **CEO posture** — 恢复用户可见的流程连续性，避免任务完成后无提示；不改变发布授权边界。
- [ ] **Eng minimum** — 最小改动集中在三个已有权威 Skill 与单个测试脚本；复用既有 closeout ordering、handoff、retry 规则，不新增状态引擎。
- [ ] **Design** — 无 UI 资产；设计风险集中在“菜单提醒”和“动作授权”的语义分离，映射 REQ-001–004 与 Task 1。
- [ ] **DevEx** — 用户在同一回合看到固定三项下一步选择；压力测试检查中文菜单和英文契约关键词均不被移除，映射 Task 1/2。
- [ ] **Error & rescue / observability** — 验证失败、无 choice、已有 choice、重复提醒和自动 push 越权均由独立场景断言；失败输出包含场景名和断言。

## File structure (planned)

- Modify: `.claude/skills/sangfor-executing-plans/SKILL.md`
- Modify: `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Create: `scripts/test-closeout-auto-reminder.sh`

## Verification (pre-merge)

- `bash scripts/test-closeout-auto-reminder.sh`
- `bash scripts/test-compact-coordination-profile.sh`
- `bash -n scripts/test-closeout-auto-reminder.sh`
- `git diff --check`

## SOP execution envelope

- [x] Task 0: reconcile artifacts and current branch state
- [x] Task 1: update the three closeout contracts
- [x] Task 2: add and run pressure scenarios
- [x] Task N+1: self-review complete diff
- [x] Task N+2: run the full verification set above
- [ ] Task N+3: local closeout; push remains subject to the closeout menu

## Task 1: Restore same-turn closeout reminder

**Files:** three Skill files listed above
**Test strategy:** `test-required — REQ-001–003; static contract pressure test`

- [x] 明确执行流程在验证/本地提交完成后同轮展示菜单。
- [x] 明确菜单不构成 choice，未选择不得执行外部动作。
- [x] 保留结构化 choice、handoff 和 retry 的既有护栏。

## Task 2: Pressure-test the lifecycle

**Files:** `scripts/test-closeout-auto-reminder.sh`
**Test strategy:** `test-required — REQ-004; 五类可观察场景`

- [x] 编写场景矩阵断言并执行绿色结果记录。
- [x] 覆盖正常完成、未授权停留、已有 choice、验证失败、重复提醒。

## Pass gate

- [ ] 每个测试命令新鲜通过
- [ ] REQ/AC 与 diff 对齐
- [ ] 无 Critical/Important 问题
- [ ] plan 与实际变更一致
