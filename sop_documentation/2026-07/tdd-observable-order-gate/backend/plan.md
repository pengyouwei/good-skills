# TDD 可观测顺序门 — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline` (default)
**Goal:** 技能层强制「本 Task 测试写入先于生产路径写入」；勾选/口头不得替代工具序证据
**Scope:** `.claude/skills` 中 TDD + 入口/执行交叉引用；本目录 artifacts
**Files:** `sangfor-test-driven-development/SKILL.md`; `use-sangfor-sop/SKILL.md`; `sangfor-executing-plans/SKILL.md`; `sangfor-writing-plans/references/plan-execution-envelope.md`; `sangfor-writing-plans/references/minimal-plan-lane.md`; `sangfor-subagent-driven-development/SKILL.md`; `sangfor-subagent-driven-development/implementer-prompt.md`; `sop_documentation/2026-07/tdd-observable-order-gate/backend/design.md`; `sop_documentation/2026-07/tdd-observable-order-gate/backend/plan.md`
**Design:** `sop_documentation/2026-07/tdd-observable-order-gate/backend/design.md` (`6a900d7`)
**Document language:** `zh-CN`
**Work type:** `other`
**codegraph-skip:** `minimal-lane — non-structural`
**tdd-skip:** `content-only — SOP 技能/文档，无运行时行为`

## Eligibility record

- **Scope / blast radius:** 仅流程技能与 SOP 产物文案；无应用运行时符号
- **Risk / reversibility:** 低；git revert 即可；失败表现为代理仍先写 prod，靠门禁文案+压力场景可见
- **Verification:** 压力场景自检（口头 TDD / 勾选后先 prod / 跨 Task 复用旧测 / content-only skip）
- **Compact perspectives:** value=堵住「假 TDD」；eng=单源在 TDD 技能；DevEx=工具序可审计；failure visibility=无测试先写即违例 — residual `none`

## Execution

- [x] Make the smallest scoped change. For production behavior changes, use `sangfor-test-driven-development` and record RED → GREEN evidence.
  - Skill-doc: `tdd-skip: content-only`; GREEN = order gate + cross-refs + pressure scenarios.
- [x] Self-review the diff for scope, correctness, and accidental contract/runtime impact.

## Verify and close

- [x] Run: pressure-scenario checklist (design AC-4/AC-5); expected: oral/checkbox-without-order FAIL; cross-task reuse FAIL; content-only PASS
  - Evidence (self-check against skill text):
    1. Oral “Using TDD” then prod first → FAIL (Observable order gate + Red Flags)
    2. Check RED→GREEN without tool order → FAIL (explicit “What does NOT count”)
    3. Task N reuses only Task N−1 tests → FAIL (gate resets per Task)
    4. `tdd-skip: content-only` skill-only edit → PASS (allowlist waiver of order gate)
- [x] Confirm no escalation trigger appeared; otherwise upgrade to the standard plan.
- [x] Record artifact alignment and `sangfor-memory` capture-or-skip before completion wording.
  - `memory-skip: order gate is canonical in sangfor-test-driven-development; avoid LTM duplicate of skill text`
