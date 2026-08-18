# Subagent 模型成本门 — Compact Coordination Plan

**SOP coordination profile:** `compact`  
**Execute with:** `sangfor-executing-plans`  
**Execution mode:** `inline`  
**Document language:** `zh-CN`  
**Goal:** 派发 subagent 时默认继承主会话或更便宜模型；相对升级须用户授权。  
**Engineering envelope:** outcome=相对主会话模型成本门；siblings=dispatching/subagent-driven/requesting-code-review/cursor-tools/契约脚本；source-of-truth=design.md REQ-001–005；technical surfaces=下列 Files；full verification=`bash scripts/test-compact-coordination-profile.sh` + `git diff --check`。  
**Files:**  
- modify: `.claude/skills/sangfor-dispatching-parallel-agents/SKILL.md`  
- modify: `.claude/skills/sangfor-subagent-driven-development/SKILL.md`  
- modify: `.claude/skills/sangfor-requesting-code-review/SKILL.md`  
- modify: `.claude/skills/use-sangfor-sop/references/cursor-tools.md`  
- modify: `scripts/test-compact-coordination-profile.sh`  
**Design:** `sop_documentation/2026-08/subagent-model-cost-gate/backend/design.md` (`120f40f`)  
**Design confirmation:** `self-reviewed — no human decision items`  
**Test strategies (plan-time):** Skill-policy contract = `test-required — 扩展现有契约脚本断言 inherit/相对主会话/未授权禁止升级 token`

## Assess

- **Profile evidence:** 纯 Skill/文档/静态契约；无鉴权/迁移/跨服务；可小 revert；人决策已由选项 A 锁定。
- **Compact perspectives:** 降本可控、工程面有界、DevEx 为「升级先问」、失败立即可见（契约红）。

## Change

- [x] 在 dispatching Skill 增加 **Model cost gate**（inherit 默认；同档/更便宜可；更贵须授权；存疑回退 inherit）。
- [x] 在 subagent-driven 与 requesting-code-review 复述或交叉引用同一门禁。
- [x] 在 `cursor-tools.md` 写明 Task `model` 默认 `inherit`。
- [x] 扩展 `scripts/test-compact-coordination-profile.sh` 的 `require_pattern`。
- [x] Self-review：无绝对价目表、主会话顶配 inherit 仍合法、未削弱派发独立性门禁。

## Verify

- **Impact scope:** `baseline=5ed5882; direct-modules=dispatching+subagent+review+cursor-tools+test-compact; transitive-modules=none (docs/policy); affected-services=none; global-gates=test-compact-coordination-profile; excluded-services=n/a; fallback=none`
- **Full ship/pre-merge command set:** `bash scripts/test-compact-coordination-profile.sh`; `git diff --check`
- **Plan-delta evidence:** dispatching/subagent/review/cursor-tools/test script → contract tokens → `test-required`
- [x] Run the resolved full ship/pre-merge set; every command exits 0.
- [x] Confirm no standard trigger or correction invalidation appeared.
- [x] Record artifact alignment, state-bound receipt, and `sangfor-memory` capture-or-skip.

```text
full-verify-receipt: valid
impact-scope: baseline=5ed5882; changed=dispatching SKILL + subagent SKILL + review SKILL + cursor-tools + test-compact-coordination-profile.sh; direct-modules=sop-skills+scripts; transitive-modules=none; affected-services=none; global-gates=test-compact; fallback=none
commands: bash scripts/test-compact-coordination-profile.sh; git diff --check
result: both exit 0 (PASS: compact coordination profile contract; diff --check clean)
git-HEAD-at-verify: pre-impl-commit (receipt rebound after finish commit)
bound-at: 2026-08-12
```

## Addendum — Auto Cost / Auto Balance（2026-08-12）

**Test strategies (plan-time):** Auto Cost/Balance relative anchor = `test-required — 契约断言 Auto Cost、Auto Balance、Cost 更便宜`

### Change

- [x] design/plan addendum 锁定 REQ-006/007。
- [x] dispatching `Model cost gate` + `cursor-tools.md` 写入 Auto Cost < Auto Balance。
- [x] 契约脚本 `require_pattern` 覆盖上述 token；重跑 full verify。

### Verify

- **Impact scope:** `baseline=9b5f252; direct-modules=dispatching+cursor-tools+test-compact+design/plan; transitive=none; affected-services=none; global-gates=test-compact; fallback=none`
- **Full ship/pre-merge command set:** `bash scripts/test-compact-coordination-profile.sh`; `git diff --check`
- [x] full set exit 0；invalidate prior receipt；record new receipt.

```text
full-verify-receipt: valid
impact-scope: baseline=9b5f252; changed=dispatching SKILL + cursor-tools + test-compact + design/plan addendum; direct-modules=sop-skills+scripts; transitive-modules=none; affected-services=none; global-gates=test-compact; fallback=none
commands: bash scripts/test-compact-coordination-profile.sh; git diff --check
result: both exit 0
bound-at: 2026-08-12
memory-gate: satisfied — MEM-20260812 updated (Auto Cost < Auto Balance)
```

## Addendum — 同模型优先 + 会话级授权（2026-08-12）

**Test strategies (plan-time):** same-model gate = `test-required — 契约断言 same model/inherit、different model 须授权、session-scoped auth；不再要求 Auto Cost 免授权降档`

### Change

- [x] design/plan 锁定 REQ-008–011（废止更便宜免授权）。
- [x] 重写 dispatching/subagent/review/`cursor-tools` Model cost gate。
- [x] 更新契约脚本与 Memory；重跑 full verify。

### Verify

- **Impact scope:** `baseline=785070c; direct-modules=dispatching+subagent+review+cursor-tools+test-compact+design/plan; transitive=none; affected-services=none; global-gates=test-compact; fallback=none`
- **Full ship/pre-merge command set:** `bash scripts/test-compact-coordination-profile.sh`; `git diff --check`
- [x] full set exit 0；新 receipt。

```text
full-verify-receipt: valid
impact-scope: baseline=785070c; same-model+session-auth simplification; global-gates=test-compact; fallback=none
commands: bash scripts/test-compact-coordination-profile.sh; git diff --check
result: both exit 0
bound-at: 2026-08-12
memory-gate: satisfied — MEM-20260812 updated
```


