# CodeGraph 运行时自动修复 — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline` (default)
**Document language:** `zh-CN`
**Work type:** `defect`
**Goal:** SOP 门禁强制 L-Entry 探测+同轮 repair，且全平台 setup/MCP 推荐不再依赖未验证 `${workspaceFolder}`，消除 CodeGraph 假生效；**Addendum 2026-07-16** 补齐 status 探活等价、缺工具分轨、Grep flood。
**Scope:** `.claude/skills` 下 CodeGraph 门禁与 setup / usage 文档（无产品运行时代码）。
**Files:**
- Modify: `.claude/skills/use-sangfor-sop/references/codegraph-optional-gate.md`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`
- Modify: `.claude/skills/use-sangfor-sop/references/codegraph-usage-by-phase.md`
- Modify: `.claude/skills/use-sangfor-sop/references/codegraph-mcp-by-platform.md`（首轮已完成）
- Modify: `.claude/skills/sangfor-codegraph-setup/SKILL.md`（首轮已完成）
**Design:** `sop_documentation/2026-07/codegraph-runtime-auto-repair/backend/design.md`（基线 `37df9d2`；Addendum `73d7b46`；`Design confirmation: skipped — minimal-lane — no discussion items`）

## Eligibility record

- **Scope / blast radius:** 单一 defect 切片：探活等价 + flood；仅 SOP skill/参考文档；无共享产品合约。
- **Risk / reversibility:** 无安全/迁移/公开 API 触发器；git revert 即可回滚。
- **Verification:** `rg` 核对 REQ-008…012 / AC-007…010 关键词。
- **Compact perspectives:** HOLD SCOPE；复用 gate/usage；无 UI；DevEx=agent 可读；失败可见=`codegraph-fallback:` — residual `none`

## Execution（首轮 2026-07-15 — 已完成）

- [x] 按 design T1 改齐上述五文件（L-Entry 强制探测、扩展 repair、全平台 MCP 推荐、排查表、Red Flags）。
- [x] Self-review：与 design REQ-001…007 / AC-001…006 对齐；setup 明示步骤已修本机 `~/.cursor/mcp.json`（去掉 `${workspaceFolder}`）。

## Execution（Addendum 2026-07-16）

- [x] 改 `codegraph-optional-gate.md`：探活优先级 + 等价探活（REQ-008/009）；**MCP tool-surface errors** 分轨（REQ-010）；fallback 与 `configured-indexed` 互斥（REQ-012）。
- [x] 改 `codegraph-usage-by-phase.md`：L-Entry 探活表述对齐；flood guard 强化 L-Implement / 结构意图（REQ-011）；工具表注明 status 可能缺席。
- [x] 改 `use-sangfor-sop/SKILL.md`：gate 摘要 + Red Flags 对齐 REQ-008…012。
- [x] Self-review：与 Addendum REQ-008…012 / AC-007…010 对齐（`~/.cursor/skills/sangfor-sop` 为 symlink，无需双写）。
- [x] （2026-07-16 续）Cursor User Rule ⑦ CodeGraph 短提醒；Claude/Codex `UserPromptSubmit` 增加 CodeGraph pointer；`install-cursor-user-rule.sh install` 同步本机。

## Verify and close

- [x] （首轮）Run: `rg` AC 关键词 + CLI `codegraph status` OK。
- [x] （Addendum）Run: `rg` 命中探活等价、tool-surface、flood、互斥；expected: AC-007…010 齐套。
- [x] Confirm no escalation；artifact 勾选一致；`sangfor-memory` capture-or-skip；closeout 三选一（待用户选型）。

**tdd-skip:** `docs-prose` — 仅规范技能/参考 Markdown，无生产行为代码。
