# Full-verify / build 可观测门 — Design

**Work type:** `other`
**Document language:** `zh-CN`
**Dialogue:** `collapsed`
**Rationale:** 会话 `bf1b8c3c` / request `f96c435c` 已定点：vitest+浏览器或仅 `vue-tsc` 可冒充收尾；`build:sit` 从未跑却勾 M-Verify 并推送。用户选新路径 1，无需重复 Phase 1 多轮问答。
**Residual assumptions / open questions:** 无
**Design confirmation:** `skipped — minimal-lane — no discussion items`

## Phase 1 — Analysis

代理在收尾时用**最小档证据**（单测、浏览器 mock、仅 typecheck）宣称完成并 push；Todo 任务名写了 `build:sit` 却未执行同名命令；甚至把「你可再跑 build」推给用户。需要与 TDD Observable order gate 同构的 **Full-verify 可观测门**：完成/关闭菜单/push 前必须有本轮 full 命令 exit 0。

**Product approaches:**（单一切片）只改 SOP 技能与交叉引用，不改应用运行时。

## Specification (SDD)

### Scope

**In**
- 在 `sangfor-verification-before-completion` 增加 **Observable full-verify gate**
- 明确最小档替代禁令（vitest / 仅 vue-tsc / 浏览器 / ReadLints /「稍后再 build」）
- Todo/勾选命令名与同轮 Shell 命令绑定
- 交叉同步 `sangfor-finishing-a-development-branch`、`use-sangfor-sop` Red Flags、`plan-execution-envelope` N+2、`minimal-plan-lane` Verify、`evidence-and-verification-tiers`、`sangfor-executing-plans`

**Out**
- 不实现 IDE/hook 自动拦 push
- 不替代项目 CI；仅要求会话内先有证据
- 不放宽 `tdd-skip` / content-only 文档免测规则

### REQ

| ID | Requirement |
|----|-------------|
| REQ-1 | 完成/AC 已满足/M-Verify·N+2 完成/关闭菜单/commit-for-finish/push 之前，MUST 在本轮有 fresh **full-tier** 命令且 exit 0 |
| REQ-2 | Full 命令 MUST 取自 plan `## Verification (pre-merge)` 或 minimal `Verify and close` 所列；生产前端改动若计划/项目存在包级 build（如 `build:sit`），MUST 包含该 build，不得仅用单测或仅 `vue-tsc` |
| REQ-3 | Todo 或勾选文案若点名某命令，同轮 MUST 实际执行同名（或等价）命令且成功，方可标 completed |
| REQ-4 | 「请用户稍后再跑 build」、上一轮/他会话的绿、勾选本身 MUST NOT 算 full 证据 |
| REQ-5 | 有效 `tdd-skip: content-only` / 纯技能文档切片 MAY 用内容自检代替应用 build |

### AC

| ID | Criterion | Traces |
|----|-----------|--------|
| AC-1 | verification 技能含 Observable full-verify gate + 替代禁令表 | REQ-1, REQ-2, REQ-4 |
| AC-2 | finishing Step 1 / Red Flags 要求 full 证据后再 commit 菜单与 push | REQ-1 |
| AC-3 | N+2 / minimal Verify / executing-plans / tiers / use-sangfor-sop 交叉引用 | REQ-1–3 |
| AC-4 | 压力：vitest-only 收尾 FAIL；仅 vue-tsc 而 Todo 写 build:sit FAIL；同轮 build exit 0 PASS；content-only PASS | REQ-2–5 |

## Phase 2 — Technical approach

**单源权威：** `sangfor-verification-before-completion/SKILL.md` 新增门禁节；其余技能交叉引用。

**压力场景：** 见 AC-4。

## Addendum — 纠偏：去过拟合措辞（同路径）

原则句改为：**full = plan/项目认定的完整命令集；禁止用子集冒充；Todo 点名命令须同轮执行**。`build:sit` / `vue-tsc` / Vitest 等仅作 illustrative examples，不进入硬规则正文。

## Addendum — Full-verify 凭证复用（同路径，2026-07-22）

**Dialogue:** `collapsed`

**Rationale:** 用户指出 N+2 已完成完整验证、推送阶段却再次运行；本会话已审计三处触发链，展示“按代码状态复用验证凭证”的方案并获得用户明确确认。

**Residual assumptions / open questions:** 无

**Design confirmation:** `approved — user confirmed in thread — 2026-07-22`

### Phase 1 — Analysis

当前 freshness 绑定“对话轮次”，导致同一代码状态可能在 Task N+2、分支收尾 Step 1、下一轮 push 各执行一次完整命令集。目标不是降低验证强度，而是把 freshness 改为绑定**待交付代码状态**：同一状态复用完整验证证据，状态变化后强制失效。

**Product approaches:**

1. **推荐：状态绑定的验证凭证** — N+2 正常只跑一次，收尾与推送验证凭证有效性；安全性与执行效率兼顾。
2. 保持每轮重跑 — 规则简单但浪费时间，正是本次要消除的问题。
3. 完全信任历史日志 — 最省时但无法证明日志对应当前代码，拒绝。

### Specification (SDD)

#### Scope

**In**
- 定义 full-verify receipt 的最小字段、产生位置、复用条件与失效条件
- Task N+2 成为正常完整验证的唯一责任点
- finishing / push 在凭证有效时只做轻量状态校验，在凭证缺失或失效时补跑完整验证
- 同步 verification、executing、finishing、tiers、plan envelope 与 SOP Red Flag

**Out**
- 不跳过项目 CI 或项目自带的 pre-push hook
- 不允许 minimal / 子集命令生成 full-verify receipt
- 不跨代码状态、环境目标或验证命令集复用凭证
- 不引入持久化脚本、数据库或运行时服务

#### Requirements

| ID | Requirement |
|----|-------------|
| REQ-6 | 完整命令集全部 exit 0 后，MUST 生成绑定当前待交付代码状态的 full-verify receipt；凭证 MUST 记录命令集、成功结果、代码状态标识、环境目标与时间 |
| REQ-7 | finishing / push / PR MUST 优先校验现有凭证；凭证有效时 MUST NOT 仅因进入新对话轮次而重跑完整命令集 |
| REQ-8 | HEAD/已验证 tree、工作区、验证命令或其配置、依赖锁文件、环境目标发生变化，或发生 amend/rebase/冲突解决/hook 文件改写时，凭证 MUST 失效 |
| REQ-9 | 凭证缺失、不可验证或失效时，MUST 在 closeout 动作前重新执行完整命令集；项目 CI 与 pre-push hook 保持独立 |
| REQ-10 | Todo 点名命令与子集替代禁令继续生效；凭证只能由同一完整命令集的可观测 exit 0 生成 |

#### Acceptance criteria

| ID | Criterion | Traces |
|----|-----------|--------|
| AC-5 | N+2 full 通过、代码状态未变、下一轮选择 push → 复用凭证，只做状态校验，不重跑 full | REQ-6, REQ-7 |
| AC-6 | N+2 后修改任一受测文件、验证配置、锁文件或环境目标 → 凭证失效，push 前重跑 full | REQ-8, REQ-9 |
| AC-7 | 只有 minimal/子集证据或凭证字段不全 → 不得 closeout，必须执行完整命令集 | REQ-9, REQ-10 |
| AC-8 | CI/pre-push 自身运行验证 → 不由 SOP 凭证绕过 | REQ-9 |

#### Edge cases / assumptions

- 分支名变化本身不等于代码状态变化；以 commit/tree、工作区及验证上下文是否一致为准。
- 外部集成环境具有易变性时，计划可声明额外失效条件；不得用通用凭证覆盖已声明的环境重验要求。
- 凭证是本次执行证据，不替代测试输出、CI 记录或发布审批。

### Phase 2 — Technical approach

**推荐方案：单一权威 + 消费者交叉引用。** `sangfor-verification-before-completion` 定义凭证契约；Task N+2 负责生成；`sangfor-finishing-a-development-branch` 只执行“复用或补跑”；其余文件仅引用该契约，避免各自维护不同 freshness 规则。

凭证至少表达：`commands`、`result=exit 0`、`verified state`、`environment`、`timestamp`。实现保持为 SOP 文本协议，不新增执行脚本。失效检查优先使用廉价、只读的 Git/配置状态检查；任何无法确认均按失效处理。
