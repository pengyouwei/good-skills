# design.md Phase 1 产品视角 + 双层 approaches — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline`
**Goal:** Phase 1 保持产品视角（工程早参与只做护栏）；产品 approaches 进 P1，技术 approaches 进 P2
**Scope:** `sangfor-brainstorming` 技能树（与 `~/.cursor/skills/sangfor-sop` hardlink）
**Files:** `SKILL.md`, `references/artifact-model.md`, `work-types.md`, `multi-role-lenses.md`, `technical-lenses.md`, `sdd-design-checklist.md`, 本 `plan.md`
**Design:** `not required — process-doc Phase perspective only`

## Eligibility record

- **Scope / blast radius:** SOP 技能文案；无运行时代码
- **Risk / reversibility:** 文档可回滚；无契约/数据风险
- **Verification:** rg：P1 产品 approaches / 工程护栏；P2 技术 approaches；禁 P1 写实现正文
- **Compact perspectives:** DevEx 减少产品范围跑偏；`none`

## Execution

- [x] 更新 `artifact-model.md` skeleton：P1 产品 approaches + 工程护栏；P2 技术 approaches
- [x] 更新 `work-types.md` + `multi-role-lenses.md`：Lens B = 复杂度护栏，非技术正文
- [x] 更新 `technical-lenses.md` + `sangfor-brainstorming/SKILL.md`：双层 approaches 流程与 checklist（顺带 `sdd-design-checklist.md`）

## Verify and close

- [x] Run: `rg` Product/Technical approaches + guardrail / Forbidden in Phase 1；expected: 分相明确；旧单层 “Propose 2-3 approaches” checklist 表述已替换
- [x] Confirm no escalation; `memory-skip: process-doc — Phase 1 PM voice + dual approaches already agreed in thread` + 收尾三项菜单
