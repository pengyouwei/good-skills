# 产物路径一次三选一 Ask — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline`
**Goal:** 无历史扩充时自动 Locked 推荐新路径；有历史或用户要改才出菜单/调整
**Scope:** `use-sangfor-sop` Paths + minimal-plan-lane；仓库与 `~/.cursor/skills` hardlink
**Files:** `use-sangfor-sop/SKILL.md`, `sangfor-writing-plans/references/minimal-plan-lane.md`, `sangfor-brainstorming/references/artifact-model.md`, 本 `plan.md`
**Design:** `not required — process-doc Ask UX only`

## Eligibility record

- **Scope / blast radius:** SOP 技能文案；无运行时代码
- **Risk / reversibility:** 文档可回滚；无契约/数据风险
- **Verification:** rg：无历史→auto-lock；有历史→菜单；禁五字段追问
- **Compact perspectives:** DevEx 少一轮；`none`

## Execution

- [x] 将 Paths **Ask** 改为：1 新路径（须推荐）/ 2 历史扩充（无则隐藏）/ 3 其他；改掉五字段与分轮追问措辞
- [x] 对齐 `minimal-plan-lane` Path default lock 标题/表述；两边技能树同步（hardlink）
- [x] **纠偏：** 明确无历史扩充 → 自动推荐并 Locked，不咨询；过程中/后续用户要求变更才调整；有历史才出菜单

## Verify and close

- [x] Run: `rg` auto-lock / 历史菜单；expected: 无历史不强制 Ask
- [x] Confirm no escalation; `memory-skip: process-doc — auto-lock path when no history` + 收尾三项菜单
