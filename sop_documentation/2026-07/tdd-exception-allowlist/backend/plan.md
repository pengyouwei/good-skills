# TDD exception allowlist — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline` (default)
**Goal:** 封闭 TDD 免测清单 + `tdd-skip` 审计 + 反绕过，且不引入可默示绕过的口子
**Scope:** `.claude/skills/sangfor-test-driven-development/SKILL.md`、`.claude/skills/use-sangfor-sop/SKILL.md`（必要时 writing-plans 一行指针）、本目录 artifacts
**Files:** `sangfor-test-driven-development/SKILL.md`; `use-sangfor-sop/SKILL.md`; `sangfor-writing-plans/SKILL.md`（仅 TDD 行对齐）；`sop_documentation/2026-07/tdd-exception-allowlist/backend/design.md`; `sop_documentation/2026-07/tdd-exception-allowlist/backend/plan.md`
**Design:** `sop_documentation/2026-07/tdd-exception-allowlist/backend/design.md`
**codegraph-skip:** `minimal-lane — non-structural`

## Eligibility record

- **Scope / blast radius:** 仅流程技能与 SOP 产物文案；无应用运行时符号
- **Risk / reversibility:** 低；git revert 即可；失败表现为代理误跳过 TDD，靠封闭清单+审计行可见
- **Verification:** 压力场景自检（配置误判 / 契约文案 / 无 tdd-skip）；diff 确认删除裸 Configuration 例外
- **Compact perspectives:** value=降纯内容仪式、保行为 TDD；eng=单源权威在 TDD 技能；DevEx=明确 tdd-skip；failure visibility=`tdd-skip` 缺失即违例 — residual `none`

## Execution

- [x] Make the smallest scoped change. For production behavior changes, use `sangfor-test-driven-development` and record RED → GREEN evidence.
  - Skill-doc TDD: RED baseline already in design.md; GREEN = allowlist + counters; verify via pressure scenarios below.
- [x] Self-review the diff for scope, correctness, and accidental contract/runtime impact.

## Verify and close

- [x] Run: pressure-scenario checklist (see design REQ/AC); expected: config-by-extension rejected; contract copy rejected; silent skip rejected; allowlisted content-only accepted only with `tdd-skip`
  - Evidence: [pressure-test](17856efc-9199-4274-85d2-43600818e4c5) — 6/6 pass, no FAIL-REGRESSION
- [x] Confirm no escalation trigger appeared; otherwise upgrade to the standard plan.
- [x] Record artifact alignment and `sangfor-memory` capture-or-skip before completion wording.
  - `memory-skip: allowlist is canonical in sangfor-test-driven-development; avoid LTM duplicate of skill text`

## Addendum — risk-proportional TDD routing (2026-07-22)

**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline`
**Goal:** 对低风险、已有契约、验证比人为 RED 更有效的小改动开放 verification-only skip，同时保留高风险行为变化的 TDD。
**Engineering envelope:** outcome=更新 TDD 判定与入口指针；siblings=TDD 技能、SOP 入口、planning 指针、compact profile 不降级约束；source-of-truth=`sangfor-test-driven-development/SKILL.md`；technical surfaces=仅技能和本 Addendum；full verification=压力场景复测、规则一致性脚本、diff/格式检查。
**Files:** `.claude/skills/sangfor-test-driven-development/SKILL.md`; `.claude/skills/use-sangfor-sop/SKILL.md`; `.claude/skills/sangfor-writing-plans/SKILL.md`; `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md`; `.claude/skills/sangfor-executing-plans/SKILL.md`; `.claude/skills/sangfor-subagent-driven-development/implementer-prompt.md`; `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-envelope.md`; `.claude/skills/sangfor-verification-before-completion/SKILL.md`; `sop_documentation/2026-07/tdd-exception-allowlist/backend/design.md`; `sop_documentation/2026-07/tdd-exception-allowlist/backend/plan.md`
**Design:** `sop_documentation/2026-07/tdd-exception-allowlist/backend/design.md` Addendum 2026-07-22

### Assess

- **Profile evidence:** 单一规则结果、无应用运行时或外部契约、可通过 revert 恢复；失败风险是代理误分类，能由命名 skip、验证凭据和反例压力测试直接暴露。
- **Compact perspectives:** value=减少仪式性测试成本；engineering=按风险与测试价值分流且 TDD 技能保持单源；DevEx=一行 skip+verify 可审计；failure visibility=混合切片或缺少验证凭据即回退 TDD。
- [x] RED baseline：当前规则对声明式 RBAC、纯视觉样式、已有覆盖机械重构均强制 RED→GREEN。

### Change

- [x] 在 TDD 技能增加共同硬门槛及 verification-only allowlist，更新反绕过和最终判定。
- [x] 同步 SOP 入口、planning/执行器指针与 compact profile 的不降级措辞，不复制 allowlist。
- [x] Self-review 完整 diff，确认保留工作区已有的 requirement-complete wording 修改。

### Verify

- **Full ship/pre-merge command set:** 同场景独立代理复测；`bash scripts/test-compact-coordination-profile.sh`; `git diff --check`; TDD/SOP 关键字一致性扫描。
- [x] GREEN：三个低风险场景分别命中 `declarative-existing-contract`、`presentation-only`、`mechanical-refactor-covered`，均给出确定性验证而非人为 RED。
- [x] Guardrail：角色继承/默认授权算法、条件渲染/点击事件、无覆盖且改变签名的重构均回退 TDD required。
- [x] 所有命令退出 0：compact profile contract PASS；skill `quick_validate.py` PASS；关键规则断言 PASS；禁用旧硬编码措辞扫描无命中；`git diff --check` PASS。
- [x] 执行 `sangfor-memory` capture-or-skip，并对齐平台 todo。
  - `memory-recall-hit: MEM-20260714-risk-gated-minimal-plan` — compact coordination 不得决定工程测试强度。
  - `memory-captured: MEM-20260722-risk-proportional-tdd` — 用户明确偏好按语义新颖度、风险和测试价值选择 TDD 或 verification-only。

## Addendum — plan-time per-task test routing (2026-07-22)

**SOP coordination profile:** `standard`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline — 单一规则链与共享文件，低风险 inline 优于反复调度；仅 skill RED/GREEN 压力测试按 writing-skills 要求使用独立代理`
**Goal:** 计划编写时逐 Task 明确 TDD-required 或 verification-only，并让 lifecycle/Todo 使用中性、准确的执行标题。
**Engineering envelope:** outcome=逐 Task 测试路线成为 plan 一等字段；siblings=writing-plans 主技能、lifecycle 模板、Cursor Todo 模板、现有 TDD 单源；source-of-truth=`sangfor-test-driven-development/SKILL.md`；technical surfaces=仅技能/模板/本 Addendum；full verification=旧规则 RED、同场景 GREEN、反例、关键字扫描、diff check、仓库现有技能校验。
**Files:** `.claude/skills/sangfor-writing-plans/SKILL.md`; `.claude/skills/sangfor-writing-plans/references/compact-coordination-profile.md`; `.claude/skills/sangfor-writing-plans/references/sop-lifecycle-envelope.md`; `.claude/skills/use-sangfor-sop/references/cursor-tools.md`; `sop_documentation/2026-07/tdd-exception-allowlist/backend/design.md`; `sop_documentation/2026-07/tdd-exception-allowlist/backend/plan.md`
**Design:** `sop_documentation/2026-07/tdd-exception-allowlist/backend/design.md` Addendum 2026-07-22
**Test strategy:** skill-document TDD：先让代理仅依据旧 writing-plans 生成三类 Task，记录全局 TDD/缺少逐 Task route 的失败；修改后复用同场景验证，并用新鉴权算法反例确认仍选 TDD-required。

### L-Design / L-Plan

- [x] L-Entry：CodeGraph `configured-indexed` 探活成功；规则文件为 Markdown，无运行时符号依赖。
- [x] L-Design：本 Addendum 已锁定逐 Task 分类、单源 authority 与不降级边界。
- [x] L-Plan：文件清单、压力场景和 full verification set 已确定。

### L-Implement

- [x] Task 0 — 用旧 writing-plans 运行三类 Task 压力场景并记录 RED。
  - RED：旧模板无统一 `Test route:` 字段；Cursor/lifecycle 固定显示 `+ TDD` / `TDD per`；仅凭 writing-plans 还把既有 RBAC 声明式绑定误判为 TDD-required。
- [x] Task 1 — 修改 writing-plans：总览/header、逐 Task Test route gate、两个模板与 self-review。
- [x] Task 2 — 修改 lifecycle 与 Cursor Todo 模板的 L-Implement 中性措辞。
- [x] Task 3 — 修改 compact plan 模板，按具体实施切片预先记录 Test route。

### L-Review / L-Verify / close

- [x] Task N+1 — 检查 TDD authority 未复制、混合/不确定回退规则完整、措辞无歧义。
  - Review：allowlist 仍仅由 TDD 技能定义；标准与 compact 模板只引用 authority；mixed/uncertain 均 fail closed 到 TDD-required。
- [x] Task N+2 — 同场景 GREEN + 高风险反例；运行关键字扫描、现有校验脚本与 `git diff --check`。
  - GREEN：`content-only`、`declarative-existing-contract`、鉴权继承 `TDD-required` 三类路由均通过；compact AC-B5 通过且鉴权切片触发 standard 升级。
  - Commands：`bash scripts/test-compact-coordination-profile.sh` PASS；旧 blanket-TDD 扫描无命中；Test route 正向断言通过；`git diff --check` PASS。
- [x] Task N+3 — 对齐 artifacts、平台 Todo 与 memory capture-or-skip；不自动 push。
  - `memory-recall-hit: MEM-20260722-risk-proportional-tdd`
  - `memory-updated: MEM-20260722-risk-proportional-tdd` — 增补 plan-time per-task/slice route 与 neutral lifecycle wording；fusion action=`update`。
