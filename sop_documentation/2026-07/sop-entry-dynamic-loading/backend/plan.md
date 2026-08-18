# SOP 薄入口与动态加载 — Implementation Plan

**SOP coordination profile:** `standard`
**Execute with (REQUIRED):** `sangfor-executing-plans`
**Execution mode (auto):** `inline — 单一入口规则链，文件紧密耦合且无独立并行收益`
**Design:** `sop_documentation/2026-07/sop-entry-dynamic-loading/backend/design.md`
**SDD gate:** `satisfied — REQ-001…REQ-006 / AC-001…AC-005`
**Design confirmation:** `self-reviewed — no human decision items`
**Plan execution authorization:** `auto — plan-write gate passed — inline — 2026-07-24`
**Document language:** `zh-CN`
**Work type:** `other`
**Goal:** 将 8K 单体入口改为小于 5K 的安全路由器，并按场景动态加载事故复盘等详细规则。
**Architecture:** 入口保留不可绕过硬门和 phase routing；场景细节进入单一职责 reference；静态契约约束预算、触发和安全语义。
**Test strategy:** Skill-policy 采用 `verification-only` + 静态契约 RED/GREEN；无产品运行时行为。
**Code comments:** 仅对测试 helper 的内容/文件输入边界保留必要说明。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture — HOLD SCOPE:** 只降低高频入口负担，不缩减工程交付、安全或验证范围。
- [x] **Eng minimum:** 单一入口路由、单一职责 reference、静态预算和 fail-closed 安全断言；复用既有 hook/reference 架构。
- [x] **Design:** 无 UI；信息架构从单文件正文改为稳定目录，触发条件可从入口直接发现。
- [x] **DevEx:** 新增场景规则不再为了 8K 上限压缩无关段落；失败由具体静态断言暴露。
- [x] **Error & rescue / observability:** reference 缺失、触发丢失、入口超预算或硬门丢失均使契约测试失败。

## SOP lifecycle envelope

- [x] **L-Entry:** outcome、siblings、contracts、technical surfaces、impact-scope 与 full commands 已锁定。
- [x] **L-Design:** design 已提交并自审，无人类决策项。
- [x] **L-Plan:** 文件、测试路线和完整验证集已锁定。
- [x] **L-Implement:** Task 1 RED 与 Task 2 GREEN 已完成。
- [x] **L-Review:** 完整 diff 已审计；核心硬门留在入口，场景细节按需加载。
- [x] **L-Verify:** Bash 语法、compact contract、迁移 contract 和 diff check 全部 exit 0。
- [x] **L-Close:** `a301016`、`1d67fd9`、设计/计划和 `2249eed` 已推送至 `origin/zwd2`。
- [x] **L-Memory:** `memory-skip: canonical repository policy already owns the reusable rule; no duplicate LTM authority`。
- [x] **L-Artifacts:** plan 与平台 Todo 已最终对账。

## Pass gate (implementation tasks)

- 静态契约先观察预期 RED，再完成 GREEN。
- 入口硬门不依赖事故复盘 reference 才可见。
- 入口小于 5,000 bytes；hook 预算保持 4,000 / 1,600 bytes。
- 完整验证集全部 exit 0。

## File structure (planned)

| Path | Change | Responsibility |
|---|---|---|
| `.claude/skills/use-sangfor-sop/SKILL.md` | modify | 薄入口、动态触发和核心硬门 |
| `.claude/skills/use-sangfor-sop/references/incident-retrospectives.md` | create | 事故复盘证据约束 |
| `.claude/skills/use-sangfor-sop/references/resource-discipline.md` | create | 工具密集场景的读取、扫描、worktree 与委派纪律 |
| `scripts/test-compact-coordination-profile.sh` | modify | `<5000` 预算和动态加载契约 |
| `sop_documentation/2026-07/affected-service-verification/backend/{design,plan}.md` | tracked | 影响范围权威背景 |
| `sop_documentation/2026-07/sop-entry-dynamic-loading/backend/{design,plan}.md` | create | 本轮设计、计划和证据 |

## Verification (pre-merge)

### A. Impact scope

`baseline=0ca43d9; direct-modules=SOP Skill/hook contract; transitive-modules=Codex/Claude/Cursor/Copilot/Gemini entry consumers; affected-services=none; global-gates=compact contract + migration contract + Bash syntax + diff check; excluded-services=application services — documentation/Skill policy only; fallback=full repository SOP contract set`

### B. Full ship/pre-merge command set

```bash
bash -n hooks/sangfor-sop-session-start scripts/test-compact-coordination-profile.sh scripts/test-migrate-zwd-to-zwd2.sh
bash scripts/test-compact-coordination-profile.sh
bash scripts/test-migrate-zwd-to-zwd2.sh
git diff --check
```

### C. Traceability

| Requirements | Task | Evidence |
|---|---|---|
| REQ-002, REQ-004, REQ-005 / AC-002, AC-003 | Task 1 | 预算/reference 断言 RED |
| REQ-001…REQ-005 / AC-001…AC-004 | Task 2 | compact contract GREEN |
| REQ-006 / AC-005 | Design commit | affected-service artifacts tracked |

## SOP execution envelope

### Task 0: Confirm execution state

**Test strategy:** `verification-only — Git 状态与 design commit 可确定性读取`

- [x] 当前分支为 `zwd2`，用户已授权分别提交并最终推送。
- [x] Design commit：`2ffa38e`。
- [x] 工作区无本轮范围外的未提交文件。

### Task 1: Add failing dynamic-loading contracts

**Files:** `scripts/test-compact-coordination-profile.sh`
**Test strategy:** `verification-only — 静态 contract 直接检测入口预算与 reference 语义`

- [x] 将入口预算收紧为小于 5,000 bytes。
- [x] 断言事故复盘 reference、动态触发和反过拟合语义。
- [x] 运行 compact contract，记录入口仍为 8,000 bytes 的预期 RED。

### Task 2: Split the entry and restore GREEN

**Files:** `.claude/skills/use-sangfor-sop/SKILL.md`; `.claude/skills/use-sangfor-sop/references/incident-retrospectives.md`
**Test strategy:** `verification-only — 无产品行为；静态契约 + readback`

- [x] 创建单一职责事故复盘 reference，并将资源纪律同步拆分。
- [x] 将入口收缩为核心硬门、phase routing 和按需指针；当前 4,835 bytes。
- [x] 运行 focused contract 并审计入口没有安全语义缺口：`PASS: compact coordination profile contract`。

### Task 3: Full verification and closeout

**Files:** 本计划
**Test strategy:** `verification-only — 完整仓库 SOP contract set`

- [x] 执行 Verification §B 全部命令并记录 receipt。
- [x] 更新 lifecycle/artifact evidence。
- [x] 提交优化并按用户授权推送 `zwd2`；首次网络失败后 unchanged retry 成功。

## Addendum — Independent review and pressure validation

**Addition:** 用户在已推送状态上明确要求独立 agent 审核与压力测试。
**Review scope:** `0ca43d9..03af9a0`，重点为 `use-sangfor-sop` 薄入口、动态 references、跨平台 entry/re-entry 和契约测试。
**Execution:** 两个 `fork_context=false` 隔离 agent 并行；review agent 使用 standalone `REPORT_MODE: full`，pressure agent 使用 `testing-skills-with-subagents.md` 场景合同。

- [x] **Independent review:** 0 Critical、1 Important、1 Minor；Important 为 Skill 缺失提示同时 fail-open/fail-closed，Minor 为 PowerShell 对等契约缺口。
- [x] **Pressure validation:** 初测 5/6，失败来自 agent 自身违反已加载资源纪律；严格遵循 reference 后六类核心场景全部 PASS。
- [x] **Controller adjudication:** R1/R2 已修复并由原 reviewer 精准复审关闭；无新增 Critical/Important，Ready to merge = yes。
- [x] **Verification:** 最终候选状态的 Bash 语法、compact contract、迁移 contract 和 diff check 全部 exit 0；full-verify receipt 有效。
- [ ] **Artifacts/closeout:** 记录剩余 Minor：8,001–12,000 token 例外条件可更明确；本轮不扩大规则。等待用户确认是否提交/推送修复。
