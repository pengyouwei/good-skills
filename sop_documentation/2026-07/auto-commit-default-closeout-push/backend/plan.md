# 默认自动提交 + 收尾只问推送 — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline`
**Goal:** 收尾 Option 1 文案改为「推送并输出部署清单」并同步交叉引用
**Scope:** finishing 菜单 + minimal-lane + entry + executing-plans + hooks
**Files:** finishing SKILL, minimal-plan-lane, use-sangfor-sop, executing-plans, hooks user-rule/session-start/copilot, deployment-handoff-checklist
**Design:** `sop_documentation/2026-07/auto-commit-default-closeout-push/backend/design.md`

## Eligibility record

- **Scope / blast radius:** SOP/hooks 文案
- **Risk / reversibility:** 标签捆绑 handoff；可 revert
- **Verification:** rg 主菜单为「推送并输出部署清单」；无仅「1. 推送（当前分支」主菜单
- **Compact perspectives:** DevEx；`none`

## Execution

- [x] finishing 菜单 + Option 1 捆绑语义
- [x] 交叉引用 + hooks User Rule 同步

## Verify and close

- [x] rg 核对
- [x] memory-skip
- [x] closeout 用新菜单文案

## Supplement — 2026-07-21 — 默认简易版部署清单

**SOP mode:** `light`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline`
**Goal:** 部署清单默认只简列分支、服务和脚本，并仅在实际存在时追加强制执行顺序或特殊情况。
**Scope:** 部署交接输出模板与简易版/完整版选择规则。
**Files:** `.claude/skills/references/deployment-handoff-checklist.md`、引用该清单字段摘要的 SOP skills/hooks、本 `design.md` / `plan.md`
**Design:** `sop_documentation/2026-07/auto-commit-default-closeout-push/backend/design.md`（commit `19ef485`）

### Eligibility record

- **Scope / blast radius:** 单一部署交接规则文件；交叉引用继续复用该规则，无共享代码或运行时影响。
- **Risk / reversibility:** 仅改变 agent 默认输出密度，可单提交回滚；push/PR 门禁与内容推断保持不变。
- **Verification:** 用结构断言检查默认模板、条件段、完整版显式入口，并运行 `git diff --check`。
- **Compact perspectives:** 保留运维必要信息和异常可见性；默认路径减少噪声；无 UI、数据或服务契约风险。

### Execution

- [x] 将短列表设为默认模板，固定包含分支、服务、脚本。
- [x] 将执行顺序、特殊情况设为“仅存在时输出”的条件段。
- [x] 保留详细表格为仅在用户明确要求时使用的完整版。
- [x] 将入口摘要同步为“分支 + 服务清单 + 脚本清单”，避免调用方遗漏分支。
- [x] 自审规则无重复来源、无 push/PR 门禁退化。

### Verify and close

- [x] 运行结构断言：默认模板无基准/摘要/多列表格，且包含三个固定字段和两个条件字段。
- [x] 运行结构断言：完整版存在且明确要求显式触发。
- [x] 运行 `git diff --check` 并确认无升级到完整 SOP 的触发项。
- [x] 对齐 design/plan，完成 memory capture-or-skip。
