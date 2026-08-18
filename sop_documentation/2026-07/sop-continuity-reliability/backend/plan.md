# SOP 连续执行与可见交付 Implementation Plan

**Execute with (REQUIRED):** `sangfor-executing-plans`  
**Execution mode (auto):** `inline — one tightly-coupled policy and test change`  
**Design:** `sop_documentation/2026-07/sop-continuity-reliability/backend/design.md`  
**SDD gate:** satisfied — REQ/AC self-review on 2026-07-27  
**Design confirmation:** `self-reviewed — no human decision items`  
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-27`  
**Document language:** `zh-CN`  
**Work type:** `other`  
**Goal:** 压缩或侧聊后自动恢复并完成 SOP，完整改动面有可追溯验证，部署交付始终可见。  
**Architecture:** 用短 hook 恢复锚点触发执行状态恢复；用验证契约要求 REQ/AC→证据和跨边界 E2E；用压力测试防止规则回退。  
**Test strategy:** Task 1 = `test-required — shell pressure scenarios`; Task 2 = `test-required — shell regression suite`.  
**Test coverage and evidence:** 本次仅修改规则/脚本；以新增的压力场景脚本和现有 SOP 回归脚本作文件级行为证据。  
**Test integrity (business logic):** 不改变产品业务逻辑，仅实现设计中确认的 SOP 契约。  
**Code comments:** 必要而不冗余。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture** — 减少“已实现但未验证/未交付”的漏网风险，且不要求用户重复催办。
- [x] **Eng minimum** — 变更覆盖安装入口、运行规则、验证规则和回归测试；不新增运行时依赖。
- [x] **Design** — 无 UI；风险是压缩后状态仍可能不可得，以 Todo/plan 为短状态真源缓解。
- [x] **DevEx** — 规则短锚点在 hook 中，细节留在按需引用；测试给出明确失败信号。
- [x] **Error & rescue / observability** — 契约缺失由 shell 测试失败可见；恢复失败要求报告阻塞而非结束周期。

## SOP lifecycle envelope (mandatory)

- [x] **L-Entry** — `use-sangfor-sop` 已加载；Path 已锁定；`codegraph-skip: SOP 文本与 shell 脚本无结构代码图可用`
- [x] **L-Design** — `design.md` 已提交且确认门禁通过
- [x] **L-Plan** — 本 `plan.md` 已提交
- [x] **L-Implement** — Task 0 + Tasks 1…2
- [x] **L-Review** — Task 3 与 Task 7 全范围审查；Task 7 独立审查的 Important 已补齐跨平台回归断言并复审通过
- [x] **L-Verify** — Task 4 与 Task 8 全量验证
- [ ] **L-Close** — Task 5 分支收尾
- [x] **L-Memory** — `MEM-20260615-platform-todo-final-reconcile` 已更新：active goal 是续跑租约，Todo/plan 仍是恢复真源，goal API 需现有权限
- [ ] **L-Artifacts** — 产物与交付一致

## SOP live-state checklist

- [x] Platform todos created
- [x] Platform todos reconciled with `plan.md`
- [x] Review gate done
- [x] Verification gate done
- [x] Memory gate done or skipped
- [ ] Artifact gate done

## Pass gate (implementation tasks)

- [ ] Selected test strategy completed and evidence recorded
- [ ] Fresh tests pass
- [ ] Plan checkboxes updated

## Verification (pre-merge)

| File | Change | Evidence |
|---|---|---|
| `hooks/sangfor-sop-session-start` | modify | `bash scripts/test-sop-continuity.sh` |
| `hooks/sangfor-sop-session-start.ps1` | modify | `bash scripts/test-sop-continuity.sh` |
| `hooks/cursor-sangfor-sop-entry.user-rule.md` | modify | `bash scripts/test-sop-continuity.sh` |
| `hooks/copilot-sangfor-sop-entry.instructions.md` | modify | `bash scripts/test-sop-continuity.sh` |
| `.claude/skills/sangfor-executing-plans/SKILL.md` | modify | `bash scripts/test-sop-continuity.sh` |
| `.claude/skills/sangfor-verification-before-completion/SKILL.md` | modify | `bash scripts/test-sop-continuity.sh` |
| `scripts/test-sop-continuity.sh` | create | `bash scripts/test-sop-continuity.sh` |

### AC / REQ traceability

| Requirement | Task / evidence |
|---|---|
| REQ-001, AC-001 | Task 1; continuity pressure test |
| REQ-002, AC-002 | Task 1; continuity pressure test |
| REQ-003, AC-003 | Task 1; continuity pressure test |
| REQ-004, AC-004 | Task 2; independent regression suite |

## SOP execution envelope

### Task 0: Execution setup

- [x] Read design and plan; CodeGraph skip recorded; Todo rail active.

### Task 1: 固化恢复、覆盖与交付契约

**Agent group / logical ownership:** `G1 — SOP policy`  
**Owned tasks:** `Task 1`  
**Impact closure:** hook、执行规则、验证规则、部署交付文本和测试。  
**Stop boundary:** 发现与现有跨平台入口相冲突的语义。  
**Review risk:** `high — controls completion and deployment workflow across platforms`  
**Test strategy:** `test-required — add shell assertions for each REQ/AC`  

- [x] 修改恢复锚点、E2E 映射和最终部署清单契约。
- [x] 新建压力测试并运行，记录输出：`bash scripts/test-sop-continuity.sh` 通过。

**Pass gate:** task-specific — default items plus independent review before full verification.

### Task 2: 验证回归与安装入口一致性

**Agent group / logical ownership:** `G1 — SOP policy`  
**Owned tasks:** `Task 2`  
**Impact closure:** 所有现有 shell SOP 回归脚本和 hook 语法。  
**Stop boundary:** 任一既有回归失败。  
**Review risk:** `default`  
**Test strategy:** `test-required — execute complete SOP shell regression set`  

- [x] 运行新增与既有回归脚本、shell 语法检查，并记录结果：新增压力测试、closeout 回归、compact profile 回归与 `bash -n` 全部通过。

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task 3: 独立全范围审查

- [x] 使用隔离审查者审查 `d088d08..72eb479`；无 Critical / Important / Minor。

### Task 4: 全量验证

- [x] 运行全部命令：continuity、closeout、compact-profile、shell 语法、`git diff --check` 均通过；Codex re-entry 输出 1557 bytes（上限 1600）。

`full-verify-receipt: valid; impact-scope=hooks+SOP skills+shell tests; commands=bash scripts/test-sop-continuity.sh && bash scripts/test-closeout-auto-reminder.sh && bash scripts/test-compact-coordination-profile.sh && bash -n hooks/sangfor-sop-session-start scripts/test-sop-continuity.sh && git diff --check; result=exit 0; verified-state=72eb479; verification-context=local macOS shell; recorded-at=2026-07-27`

### Task 5: 收尾

- [x] Memory update：`MEM-20260721-concise-deployment-handoff` 已更新，要求最终回复重复可见部署清单。
- [ ] 完成计划/Todo 对齐和分支收尾选择。

### Task 6: 固化 goal 续跑与精确暂停边界

**Impact closure:** Codex/跨平台 re-entry hook、执行器停止条件与连续执行压力测试。
**Review risk:** `high — controls continuation and completion semantics across platforms`
**Test strategy:** `test-required — extend shell pressure scenarios for REQ-005/006`

- [x] 将 active goal 定义为 Codex 的优先续跑状态；无 goal 不得允许停止，且仅在平台当前权限允许时创建或更新。
- [x] 将“instruction unclear”收窄为无法自行消解且会实质改变结果的事实缺口。
- [x] 更新 hooks、执行器和压力测试，并运行聚焦回归。

**Pass gate:** changed policy files and assertions agree; focused continuity/autonomy tests pass.

### Task 7: 全范围审查

- [x] Review the Task 6 diff for platform-permission overreach, contradictory stop conditions, and hook-size regressions. `REPORT_MODE=minimal`: 初审发现 PowerShell/Cursor/Copilot 断言覆盖不足；补齐后复审为 `Resolved`，无 Critical / Important。

### Task 8: 全量验证

- [x] Run the complete SOP shell regression set, hook syntax checks, and `git diff --check`; record a fresh state-bound receipt.

`full-verify-receipt: valid; impact-scope=baseline=50378667ec31171eb39d249d87bd3d0b65475669; direct-modules=SOP skills+cross-platform hooks+shell policy tests; transitive-modules=installed SOP entry pointers; affected-services=none (policy-only); global-gates=SOP shell regression+shell syntax+diff whitespace; fallback=none; commands=bash scripts/test-sop-continuity.sh && bash scripts/test-sop-autonomy.sh && bash scripts/test-closeout-auto-reminder.sh && bash scripts/test-compact-coordination-profile.sh && bash scripts/test-sop-state-gate.sh && bash -n hooks/sangfor-sop-session-start scripts/test-sop-continuity.sh scripts/test-sop-autonomy.sh && git diff --check; result=each exit 0; verified-state=acdd94f03bd75c0718814f4ef130f9710569d56c; verification-context=local macOS zsh/bash; recorded-at=2026-07-28T09:40:19Z`

`artifact-supplement: valid; paths=sop_documentation/2026-07/sop-continuity-reliability/backend/plan.md; delta=receipt metadata and lifecycle status only; checks=git diff --check exit 0 + changed-path inspection confirms no production/test/config/command-set delta; recorded-at=2026-07-28T09:40:19Z`

### Task 9: 收尾

- [x] Complete Memory capture-or-skip: update `MEM-20260615-platform-todo-final-reconcile` after L0 recall and Reusability Gate.
- [ ] Reconcile plan/Todo after the branch closeout choice.
