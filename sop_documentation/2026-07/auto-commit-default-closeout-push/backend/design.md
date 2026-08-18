# 默认自动提交 + 收尾只问推送 — Design

**Work type:** `other`
**Document language:** `zh-CN`
**Dialogue:** `collapsed`
**Rationale:** 本线程已对齐策略（多任务阶段性提交 → 本地 commit 为默认；收尾只决策 push），用户先后回复「确认」与路径选项「1」，无需重复 Phase 1 多轮问答。
**Residual assumptions / open questions:**
- Cursor 个人 User Rule「未明确要求不 commit」需与 SOP 对齐（本仓库 hooks 文案或安装说明中注明）；若用户本地 User Rule 未同步，agent 可能仍冲突。

## Phase 1 — Analysis

授权执行计划后，本地 commit 应是默认落盘手段（含多 Task 阶段性提交）；人只决策远端副作用（push / PR / discard）。此前 `minimal-plan-auto-execute` 将收尾定为「仅提交 / 提交推送 / 其他」并禁止 auto-commit，与 subagent「Implement → test → commit」及「自动执行到完成」不一致，造成重复询问。

**Product approaches:**（单一切片）只改 SOP 技能默认行为与交叉引用；不改应用运行时。

## Specification (SDD)

### Scope

**In**
- 默认规则：计划执行授权后，验证通过即自动本地 commit（阶段性 + 收尾补提交）
- 收尾菜单改为：推送 / 不推送（本地已提交）/ 其他
- 同步 `sangfor-finishing-a-development-branch`、`minimal-plan-lane`、`use-sangfor-sop`、`sangfor-executing-plans`（及必要时 subagent 指针）
- 明确例外：用户禁止提交、缺权限、destructive discard、未决 push/PR

**Out**
- 不默认 auto-push、auto-PR、force-push
- 不取消 verification / memory / deployment-handoff（push 前）门禁
- 不要求本仓库改 Cursor 全局 User Rule 文件本体（可给对齐说明）

### REQ

| ID | Requirement |
|----|-------------|
| REQ-1 | 一旦人类授权执行已批准计划（含 minimal「写完 plan 即授权」），agent MUST 将本地 commit 视为默认动作，不得再把「是否提交」作为收尾主菜单选项 |
| REQ-2 | 多 Task / 批次在任务验证通过后 MUST 阶段性 commit；收尾若仍有未提交变更 MUST 先自动 commit 再问推送 |
| REQ-3 | 收尾未决时 MUST 展示三选项：推送 / 不推送 / 其他；选项文案 MUST 含真实 `<current-branch>`（`git branch --show-current`） |
| REQ-4 | 未获明确授权时 MUST NOT auto-push、auto-PR、force-push；Option「推送」前 MUST 输出 deployment handoff |
| REQ-5 | 用户明确「先别提交 / 先不动且不落盘」或 Option「其他」下的 keep-without-commit MUST 覆盖默认 auto-commit |
| REQ-6 | discard 仍 MUST 要求 typed `discard` |

### AC

- AC-1: finishing 技能不再以「仅提交 / 提交推送」为主菜单；主菜单为推送相关三选项
- AC-2: `minimal-plan-lane` 删除「Do not auto-commit」；改为默认 auto-commit、禁止默认 auto-push
- AC-3: `use-sangfor-sop` / `sangfor-executing-plans` 的 Automatic execution / Pause 文案与上述一致
- AC-4: rg 无残留「仅提交（当前分支」作为收尾主菜单；无「Do not auto-commit」禁止句（除非改写为例外说明）

## Phase 2 — Technical approach

**Selected:** 原位改写 finishing 的 Step 3–4 与 Quick Reference；minimal-lane Closeout 段对齐；入口与 executing-plans 只改指针句，避免双源。安装树 `~/.cursor/skills/sangfor-sop` 与仓库 `.claude/skills` 同步（若本环境使用 Cursor 安装副本）。

**Skill pressure baseline (RED, pre-edit):**
1. 验证通过后仍弹出「仅提交 / 提交推送」→ 违反 REQ-1/3
2. 收尾未提交就问推送且留下脏工作区 → 违反 REQ-2
3. 未授权即 push → 违反 REQ-4

---

## Supplement — 2026-07-16 — minimal 无讨论则跳过 design 确认

**Work type:** `other`
**Dialogue:** `collapsed`
**Design confirmation:** `skipped — minimal-lane — no discussion items`
**Rationale:** 用户本线程明确：「minimal 场景下，且 design 过程没有任何需要讨论的事项的话，无需用户确认 design」。与已落地的 minimal auto-execute / 默认 commit 同属减少多余确认。
**Residual assumptions / open questions:** 无

### Phase 1 — Analysis

minimal 且 design 无待讨论事项时，写完并自审提交 `design.md` 后不应再停一次「请审阅 design」；应同轮进入 `plan.md`（及 minimal auto-execute）。仍须写 design（当行为/范围需要时），只跳过**人类确认门闩**。

### Specification (SDD)

**In**
- 定义「无讨论事项」判定与 `Design confirmation: skipped — minimal-lane — no discussion items` 审计行
- 跳过 brainstorming item 9；允许同轮 design commit → plan → execute（minimal）
- 同步 `sangfor-brainstorming`、`sdd-design-checklist`、`minimal-plan-lane`、`sangfor-writing-plans`（必要时入口一句）

**Out**
- 不跳过 standard 的 design 确认
- 不在有未决 open questions / 需人选 trade-off 时跳过
- 不免除写 `design.md`（当规格仍需要时）

| ID | Requirement |
|----|-------------|
| REQ-7 | 当工作符合 minimal 资格，且 design 过程**无需要讨论的事项**（见判定），且 item 8 自审通过时，agent MUST NOT 停下来请用户确认已提交的 `design.md` |
| REQ-8 | 跳过确认时 MUST 在 `design.md` 头或 Supplement 记录 `Design confirmation: skipped — minimal-lane — no discussion items`，并同轮进入 `sangfor-writing-plans`（及 minimal auto-execute） |
| REQ-9 | 存在未决 Residual/open questions、需用户选择的 product/tech 方案、或非 minimal 时，MUST 仍走 item 9（或等价确认） |

**判定 — 无讨论事项（须全部成立）：**
1. 已判定或明显将判定为 `Plan depth: minimal`
2. `Residual assumptions / open questions` 为空，或仅含不需用户拍板的备注
3. 无未决的产品/技术方案二选一（agent 可自选且风险低）
4. Spec self-review（item 8）通过

**AC**
- AC-5: brainstorming item 9/10 与 HARD-GATE 写明上述跳过；禁止在符合条件时仍「请审阅 design 后继续」
- AC-6: writing-plans minimal 前置「user approved」接受跳过审计行 / 同轮 committed design
- AC-7: minimal-plan-lane 有对应 Interaction reduction 段

### Phase 2 — Technical approach

原位改 brainstorming checklist + Anti-Pattern 例外句；`sdd-design-checklist` User-review 段加最小跳过；`minimal-plan-lane` 增「Design confirmation skip」；writing-plans 前置条件 2 加 minimal 例外。

## Supplement — 2026-07-16 — push 前部署清单：钩子 / User Rule 防绕过

**Work type:** `other`
**Dialogue:** `collapsed`
**Design confirmation:** `skipped — minimal-lane — no discussion items`
**Rationale:** 用户要求检视并优化钩子与 User Rules：用户要求推送时主动输出简化部署清单；当前偶发绕过。
**Residual assumptions / open questions:** 无

### Phase 1 — Analysis

技能与 mid-session 已要求 handoff，但 **Cursor User Rule ⑥只提「提交」未提推送/清单**；Claude/Codex UserPromptSubmit 也无 push→清单硬句；agent 常在同一轮先 `git push` 再事后补清单。

### Specification (SDD)

**In:** 强化 Cursor User Rule、Copilot instructions、SessionStart/UserPromptSubmit 文案、handoff checklist 顺序硬规则、finishing Option 1、cursor-tools 一行。
**Out:** 不恢复 PreToolUse 拦截（仍靠规则 + 文案）；不自动改用户未安装的 Cursor Settings 以外文件（install 脚本同步）。

| ID | Requirement |
|----|-------------|
| REQ-10 | Cursor User Rule MUST 明示：推送/PR 前先输出简化部署清单，且 MUST 在任何含 `git push` 的 Shell **之前**出现在回复中 |
| REQ-11 | Claude/Codex UserPromptSubmit 注入 MUST 含同义硬句；Copilot instructions MUST 含同义硬句 |
| REQ-12 | 「直接推 / 选 1」仅豁免「再问一次是否推」，MUST NOT 豁免清单本身 |

### Phase 2

原位改 `hooks/cursor-sangfor-sop-entry.user-rule.md`、session-start bash/ps1、copilot instructions、`deployment-handoff-checklist.md`、finishing、`cursor-tools.md`；跑 `install-cursor-user-rule` 同步本地。

## Supplement — 2026-07-16 — 收尾选项改名为「推送并输出部署清单」

**Work type:** `other`
**Dialogue:** `collapsed`
**Design confirmation:** `skipped — minimal-lane — no discussion items`
**Rationale:** 用户发现走收尾动作选「推送」仍会绕过部署清单；要求收尾选项文案扩充为「推送并输出部署清单」。
**Residual assumptions / open questions:** 无

### Phase 1

菜单标签本身须把清单绑进 Option 1，避免 agent 把「1」理解成裸 push。

### Specification (SDD)

| ID | Requirement |
|----|-------------|
| REQ-13 | 收尾主菜单 Option 1 MUST 为「推送并输出部署清单（…）」；交叉引用（minimal-lane / entry / executing-plans / hooks）MUST 同步 |
| REQ-14 | 执行 Option 1 时 MUST 先输出简化部署清单再 `git push`；选「1」等同授权该捆绑动作，不得省略清单 |

### Phase 2

改 finishing 菜单与 Option 1 标题/表；同步 minimal-lane、use-sangfor-sop、executing-plans、hooks 文案中的 closeout 选项名。

## Supplement — 2026-07-21 — 默认输出简易版部署清单

**Work type:** `feature`
**Dialogue:** `normal — user confirmed the proposed default and refined required fields`
**Design confirmation:** `approved — user confirmed on 2026-07-21`
**Residual assumptions / open questions:** 无

### Phase 1 — Analysis

现有“简化版”仍默认展示基准、变更摘要、三至四列表格、原因、顺序和待确认项，日常收尾信息密度过高。默认交付应只保留操作者通常需要的分支、服务与脚本信息，同时不能隐藏真实存在的强制执行顺序或特殊情况。

**Product approaches:**
- 选择：默认简易版，按需追加“执行顺序”和“特殊情况”；用户明确要求时输出完整版。
- 未选：继续使用现有固定详细表格；信息完整但违背日常简洁目标。
- 未选：始终只输出三行；过度简化，会遗漏强制顺序和异常事项。

### Specification (SDD)

**In scope:** 默认部署清单模板、简易版与完整版的选择规则、简易版条件字段。

**Out of scope:** 改变部署清单的触发时机、push/PR 授权逻辑、部署内容推断来源、实际部署或推送行为。

| ID | Requirement |
|----|-------------|
| REQ-15 | 部署清单 MUST 默认输出简易版，仅简列当前分支、服务清单和脚本清单 |
| REQ-16 | 当存在强制依赖或不可交换的步骤时，简易版 MUST 增加执行顺序；不存在时 MUST 省略该段 |
| REQ-17 | 当存在特殊情况、风险、人工动作或未决事项时，简易版 MUST 增加特殊情况；不存在时 MUST 省略该段 |
| REQ-18 | 只有用户明确要求“完整版”“详细版”或同义表达时，才 MUST 输出包含基准、摘要、原因等扩展信息的完整版 |
| REQ-19 | 空服务或空脚本 MUST 使用“无需变更”或“无需执行”，不得为保持表格形态而输出冗余占位列 |

**Acceptance criteria:**
- AC-15（REQ-15/19）：默认模板只固定展示分支、服务、脚本，采用短列表而非多列表格。
- AC-16（REQ-16）：有强制顺序的示例展示顺序段；无顺序要求的默认模板不展示该段。
- AC-17（REQ-17）：有特殊情况的示例展示特殊情况段；一般场景不展示空段。
- AC-18（REQ-18）：文档保留完整版模板，并明确只有显式请求才使用。

**Edge cases / assumptions:** 多服务或多脚本时每项一行；只有可选建议而非强制依赖时，不升级为“执行顺序”；无法确认但影响部署的信息归入“特殊情况”。

### Phase 2 — Technical approach

原位重构 `deployment-handoff-checklist.md`：把短列表设为默认模板，将执行顺序和特殊情况设为条件块，把现有表格收纳为显式请求才使用的完整版。交叉引用继续指向同一文件，并将入口摘要从“服务+脚本”同步为“分支+服务+脚本”，无需建立第二套规则源。

**Interfaces and contracts:** 无应用 API、事件或数据格式变化；仅调整 agent 面向用户的部署交接输出契约。

**Decisions:** 默认简易版保留分支；强制顺序和特殊情况按存在性输出；完整版仅按明确请求输出。

**Open questions:** 无。
