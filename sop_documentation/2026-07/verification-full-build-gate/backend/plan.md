# Full-verify / build 可观测门 — Minimal Plan

**Plan depth:** `minimal`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline` (default)
**Goal:** 收尾前本轮跑完 plan/项目 **完整 full 命令集** 且均 exit 0；禁止子集冒充；Todo 点名命令须同轮真跑
**Scope:** `.claude/skills` 验证/收尾交叉引用；本目录 artifacts
**Files:** `sangfor-verification-before-completion/SKILL.md`; `sangfor-finishing-a-development-branch/SKILL.md`; `use-sangfor-sop/SKILL.md`; `sangfor-executing-plans/SKILL.md`; `sangfor-writing-plans/references/plan-execution-envelope.md`; `sangfor-writing-plans/references/minimal-plan-lane.md`; `references/evidence-and-verification-tiers.md`; `sop_documentation/2026-07/verification-full-build-gate/backend/design.md`; `sop_documentation/2026-07/verification-full-build-gate/backend/plan.md`
**Design:** `sop_documentation/2026-07/verification-full-build-gate/backend/design.md`
**Document language:** `zh-CN`
**Work type:** `other`
**codegraph-skip:** `minimal-lane — non-structural`
**tdd-skip:** `content-only — SOP 技能/文档，无运行时行为`

## Eligibility record

- **Scope / blast radius:** 仅流程技能与 SOP 产物文案；无应用运行时符号
- **Risk / reversibility:** 低；git revert 即可
- **Verification:** 压力场景自检（子集冒充 / Todo 名绑定 / 全集 exit 0 / content-only）
- **Compact perspectives:** value=堵住假收尾；eng=单源在 verification 技能；DevEx=命令可审计；failure visibility=子集即违例 — residual `none`

## Execution

- [x] Make the smallest scoped change. For production behavior changes, use `sangfor-test-driven-development` and record RED → GREEN evidence.
  - Skill-doc: `tdd-skip: content-only`; GREEN = full-verify gate + cross-refs + pressure scenarios.
- [x] Self-review the diff for scope, correctness, and accidental contract/runtime impact.
- [x] **纠偏:** 原则句通用化；事故命令名降为 examples only（design Addendum）。

## Verify and close

- [x] Run: pressure-scenario checklist (design AC-4 + Addendum); expected: subset-as-full FAIL; Todo name without Shell FAIL; entire set exit 0 PASS; content-only PASS
  - Evidence (self-check against skill text):
    1. Minimal/subset then M-Verify/push → FAIL (Observable full-verify + subset ban)
    2. Todo names a command, marked complete without Shell → FAIL (name binding)
    3. Hard rule text has no mandatory `build:sit`/`vue-tsc` — PASS (examples only)
    4. Entire full set this turn exit 0 → PASS
    5. `tdd-skip: content-only` skill-only → PASS
- [x] Confirm no escalation trigger appeared; otherwise upgrade to the standard plan.
- [x] Record artifact alignment and `sangfor-memory` capture-or-skip before completion wording.
  - `memory-skip: full-verify gate is canonical in sangfor-verification-before-completion; avoid LTM duplicate of skill text`

## Addendum — Full-verify 凭证复用（2026-07-22）

**SOP mode:** `light`

**Execute with:** `sangfor-executing-plans`

**Execution mode:** `inline`

**Goal:** 同一待交付代码状态只执行一次 SOP 完整验证；收尾与后续 push 复用有效凭证，状态变化才重跑。

**Scope:** `.claude/skills` 中 full-verify / closeout 契约及本路径 artifacts。

**Files:** `.claude/skills/sangfor-verification-before-completion/SKILL.md`; `.claude/skills/sangfor-finishing-a-development-branch/SKILL.md`; `.claude/skills/sangfor-executing-plans/SKILL.md`; `.claude/skills/references/evidence-and-verification-tiers.md`; `.claude/skills/sangfor-writing-plans/references/plan-execution-envelope.md`; `.claude/skills/use-sangfor-sop/SKILL.md`; `sop_documentation/2026-07/verification-full-build-gate/backend/design.md`; `sop_documentation/2026-07/verification-full-build-gate/backend/plan.md`

**Design:** `sop_documentation/2026-07/verification-full-build-gate/backend/design.md`

**Document language:** `zh-CN`

**Work type:** `other`

**codegraph-skip:** `light-sop — non-structural`

**tdd-skip:** `content-only — 仅修改 SOP 技能/文档契约，无应用运行时行为`

### Eligibility record

- **Scope / blast radius:** 单一流程语义；消费者已由定向引用扫描界定，无运行时调用链。
- **Risk / reversibility:** 不触及安全、数据、公共 API 或部署运行时；单次 revert 可恢复原规则。
- **Verification:** 压力场景矩阵 + 旧 “this turn” 冲突扫描 + 文件清单/diff 自检。
- **Compact perspectives:** value=消除重复 full；engineering=verification 单一权威；DevEx=push 延迟下降；failure visibility=凭证失效即补跑；residual=none。

### Execution

- [x] 在 verification 技能定义 full-verify receipt、复用条件和失效条件，并保留完整命令集/子集禁令。
- [x] 同步 executing、finishing、tiers、plan envelope、use-sangfor-sop 的消费者语义；不得残留“仅因新一轮对话重跑”的冲突规则。
- [x] Self-review diff，确认没有放宽 CI/pre-push、Todo 命令绑定或完整命令集要求。
  - Evidence: receipt canonical contract + five invalidation checks; finishing reuses only valid state/context; repository hooks and CI remain independent; Todo command binding now targets the successful receipt command set.

### Verify and close

- [x] 压力场景：同状态跨轮 push=复用；代码/配置/锁文件/环境变化=失效；minimal/字段不全=失效；CI/pre-push=独立。
  - Evidence: content pressure suite exit 0 — same-state reuse、五类失效条件、subset ban、CI/pre-push independence 均命中。
- [x] 运行引用一致性扫描：full-verify 相关文件不得继续把 freshness 仅定义为 `this turn`；完整命令集和子集禁令仍可检索。
  - Evidence: conflict scan exit 0；旧 `this-turn entire full` 规则零命中；六个消费者文件映射完整。
- [x] 确认未出现升级触发；完成 artifact alignment 与 `sangfor-memory` capture-or-skip。
  - Artifact alignment: design REQ-6…10 / AC-5…8 与 skill diff 一致；SOP mode 保持 `light`。
  - Memory: `captured — MEM-20260722-state-bound-verification-receipt`; fusion=`new`; STM current-cycle promoted=0, discarded=0, quarantined=0。
