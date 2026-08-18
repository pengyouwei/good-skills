# Deployment handoff checklist (simplified)

**When:** Immediately **before** `git commit`, `git push`, PR/MR creation, or any user-facing “提交 / 推送 / 发布” confirmation — **after** L-Verify and todo/plan reconcile pass.

**Same-turn order (hard):** In the assistant turn that will push:

1. Output the concise checklist (**分支 + 服务清单 + 脚本清单**) in the **user-visible reply**
2. **Only then** run Shell / `gh` that performs `git push` or opens PR/MR

**Forbidden:** run `git push` first and paste the checklist afterward in the same or next message; omit any fixed field when empty (use 无需变更 / 无需执行 instead); output empty conditional sections.

**Purpose:** Give operators a **short, actionable** deploy inventory derived from **this slice’s** changes. Default to the concise checklist below; do not turn routine handoff into a runbook.

**Language:** Follow `Document language:` on the locked `design.md` / `plan.md`; default to the user’s chat language.

---

## Derivation sources (in order)

1. **`git diff`** (staged + unstaged) and branch delta vs merge-base
2. **`plan.md`** — §A file map, `## Verification (pre-merge)` §C/D, `## Operational metrics & reconciliation`, Addendum tasks
3. **Project conventions** — `Makefile`, `docker-compose*.yml`, `deploy/`, `scripts/`, `migrations/`, `AGENTS.md` / `CLAUDE.md` deploy notes
4. **Explicit user input** this session (env, region, rollout window)

If deployment-relevant information cannot be inferred with confidence, list it under the conditional **特殊情况** block. Do not fabricate it or expand the whole checklist by default.

---

## Default output — concise deployment checklist

Use this concise form unless the user explicitly asks for the full/detailed version. The three fixed fields are **分支、服务、脚本**; keep one line per item and avoid tables.

```markdown
## 部署清单（简易版）

- 分支：`<branch>`
- 服务：`<name>` — 部署 / 重启
- 脚本：`<path or job>` — 执行一次

<!-- 无项目时分别写“服务：无需变更”“脚本：无需执行”。 -->

### 执行顺序（条件段）

<!-- 仅在存在强制执行顺序时输出；没有强制依赖时省略整个段落。 -->

1. `<required first step>`
2. `<required next step>`

### 特殊情况（条件段）

<!-- 仅在存在特殊情况时输出；一般场景省略整个段落。特殊情况包括风险、人工动作、环境差异、回滚限制或影响部署的待确认事项。 -->

- `<special case>`
```

**English variant** (when `Document language: en`):

```markdown
## Deployment handoff (concise)

- Branch: `<branch>`
- Services: `<name>` — deploy / restart
- Scripts: `<path or job>` — run once

### Required order (conditional)

<!-- Include only when steps have a mandatory dependency; otherwise omit this section. -->

1. `<required first step>`
2. `<required next step>`

### Special cases (conditional)

<!-- Include only when a risk, manual action, environment difference, rollback constraint, or deployment-relevant open question exists. -->

- `<special case>`
```

For no-op items, write `Services: none` / `Scripts: none`. Multiple services or scripts remain one short line each.

## Full output — explicit request only

仅当用户明确要求完整版或详细版（或同义表达）时使用本节。完整版可补充基准、变更摘要、原因和逐项顺序；不得因信息“可能有用”而默认升级。

```markdown
## 部署清单（完整版）

> 分支：`<branch>` · 基准：`<base>` · 变更摘要：<1 句>

### 服务清单

| 服务/组件 | 动作 | 说明 |
|-----------|------|------|
| `<name>` | 部署 / 重启 / 无需变更 | `<why — file or AC cite>` |

### 脚本清单

| 脚本/迁移/任务 | 动作 | 顺序 | 说明 |
|----------------|------|------|------|
| `<path or job>` | 执行一次 / 跳过 | 1 | `<why>` |

### 特殊情况（存在时）

- `<risk, manual action, environment difference, rollback constraint, or open question>`
```

---

## Mapping hints (non-exhaustive)

| Change signal | Typical service row | Typical script row |
|---------------|--------------------|--------------------|
| `*.proto`, gRPC/HTTP handler | API / gateway **重启** | — |
| `migrations/*.sql`, schema tools | app that owns DB **重启** | migration **执行一次** (note order) |
| `config/*.yaml` runtime keys | affected service **重启** | config reload script if repo documents one |
| Frontend static bundle only | CDN / static host **部署** | build script path |
| Consumer/worker code | worker service **部署/重启** | — |
| Cron / batch job definition | scheduler **更新** | job script **执行一次** or new schedule |
| Docs / tests / skills only | **无需变更** | **无需执行** |
| Feature flag only | flag service or config **更新** | — |

**Order:** When these dependencies apply, use DB migration → config → service restart → smoke per plan §C/D. Output the order block only when the sequence is mandatory for this slice.

---

## Rules

| Rule | Detail |
|------|--------|
| **Default format** | Always use the concise checklist unless the user explicitly requests a full/detailed version |
| **Fixed fields** | Always list branch, services, and scripts; when empty use “无需变更 / 无需执行” |
| **Conditional fields** | Output execution order only for mandatory dependencies; output special cases only when one actually exists; omit empty conditional sections |
| **No fabrication** | Do not invent services or scripts not supported by diff/plan/project layout |
| **Scope = this slice** | Only items touched or required by **this** branch’s deliverable |
| **After verify** | Never replace L-Verify; this is an **additional** handoff step, reached only after the closeout menu has been shown or a structured current-cycle closeout choice `1` has been recorded |
| **User confirm** | For `push` / PR: show checklist **then** ask to proceed unless user said “直接推” / already chose closeout **「推送并输出部署清单」** / `1`. **「直接推」/ closeout「1」waives only the re-ask — never the checklist itself or the prior closeout-choice gate.** |
| **Order** | Checklist text in the reply **before** any `git push` Shell; never push-then-handoff |
| **Closeout label** | Finishing menu Option 1 is **推送并输出部署清单** (bundled) — not bare「推送」 |
| **PR body** | Option: paste the simplified checklist into PR/MR description under `## Deploy` |

---

## Cross-refs

- `use-sangfor-sop/references/mid-session-addition-gates.md` — “提交 / push / done”
- `sangfor-verification-before-completion/SKILL.md` — gate function step 8
- `sangfor-finishing-a-development-branch/SKILL.md` — Option 1 推送并输出部署清单 (handoff then push; PR only if also requested)
- `sangfor-writing-plans/references/plan-body-sections.md` — `## Verification (pre-merge)` §C/D
