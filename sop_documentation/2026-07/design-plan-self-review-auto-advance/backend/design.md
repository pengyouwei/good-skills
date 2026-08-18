# Design / Plan 自审自动推进 — Design

**Work type:** `other`
**Document language:** `zh-CN`
**Dialogue:** `collapsed`
**Rationale:** 用户明确要求优化 SOP：当文档没有任何需要人类确认的事项时，`design.md` 与 `plan.md` 均不再等待用户审核，自审通过即可继续；截图同时给出了当前重复确认的具体表现。
**Design confirmation:** `self-reviewed — no human decision items`
**Residual assumptions / open questions:** 无

## Phase 1 — Analysis

当前规则只允许精简流程在“无讨论事项”时跳过 design 确认，完整流程仍强制等待用户审核；plan 虽已有自动执行门，但部分前置字段、生命周期文案和 manual handoff 仍容易让 agent 将“文档规格更完整”误解成“必须再让用户审一次”。这会在用户目标、范围和方案均已明确时制造无价值停顿。

**Product approaches:**

- **选择：按决策需求设门。** SOP 模式只决定文档深度，不决定是否需要人类审核；自审通过且无真实人类决策项时自动推进。
- **未选：仅扩大精简流程例外。** 改动小，但完整流程仍会复现截图中的冗余确认。
- **未选：彻底取消人类确认。** 会在范围冲突、风险接受、权限或不可逆动作等情形下越权。

**Engineering guardrails:** 保留 `design.md` / `plan.md`、SDD、自审、多视角、TDD、验证和审计字段；只移除无决策价值的人工停顿。

## Specification (SDD)

### Scope

**In scope**

- 将 design 确认规则统一为“自审通过 + 无人类决策项即可自动推进”，同时覆盖 `SOP mode: light` 与 `SOP mode: full`。
- 将 plan 交接规则统一为“自审和 auto-execute gate 通过即可自动执行”，不得追加 plan 审核或继续确认。
- 同步 brainstorming、SDD checklist、writing-plans、light lane、生命周期与入口技能中的相关措辞和审计字段。
- 增加结构化压力测试，验证 agent 在完整流程和高压场景下仍会自动推进。

**Out of scope**

- 不跳过 `design.md` / `plan.md` 的生成、提交、自审、多视角检查、TDD、review、verification 或 memory 门禁。
- 不替 agent 决定真正需要人类授权的事项，例如范围冲突、多个 materially different 方案、风险接受、凭证、破坏性操作、push/PR 或用户明确要求的审查点。
- 不改变 plan 的执行模式选择算法，也不默认 push、PR 或部署。

### Requirements

| ID | Requirement |
|----|-------------|
| REQ-001 | 当 `design.md` 已提交且 SDD 自审通过，并且没有需要人类决定的 scope、trade-off、risk acceptance、authority 或不可逆动作时，agent MUST 记录自审自动放行审计行，并立即进入 planning；该规则 MUST 同时适用于 light 与 full SOP。 |
| REQ-002 | agent MUST NOT 仅因文档属于 full SOP、规格较长、首次写入或尚未发生独立“审核 design”回合而请求用户审查。 |
| REQ-003 | 当 `plan.md` 自审完成且 plan auto-execute gate 全部通过、没有待确认项时，agent MUST 记录自动执行授权并立即进入执行；MUST NOT 追加“请审核 plan”“是否继续”或执行方式菜单。 |
| REQ-004 | 只有存在真实人类决策项、缺少权限/凭证、不可逆或外部副作用授权、用户显式要求 review stop，或规则明确要求 closeout 选择时，agent MUST 暂停并询问。 |
| REQ-005 | design 与 plan 的审计字段、前置条件、生命周期完成条件和交叉引用 MUST 使用一致语义，不得保留“full SOP 一律人工审核”的冲突规则。 |
| REQ-006 | 变更 MUST 保留文档自审和质量门；“自审自动放行”不得被解释为跳过自审或隐瞒 open questions。 |

### Acceptance criteria

| ID | Traces | Criterion |
|----|--------|-----------|
| AC-001 | REQ-001, REQ-002 | full SOP 的 design 在无决策项且自审通过时，技能明确要求同轮进入 planning，并禁止常规 review prompt。 |
| AC-002 | REQ-003 | full/light plan 在 gate 通过时均无 plan approval checkpoint，且自动执行授权字段可记录自审依据。 |
| AC-003 | REQ-004 | 规则列出需要暂停的决策类型，并保留用户显式 review stop 与外部副作用授权。 |
| AC-004 | REQ-005 | 结构扫描不再发现“full SOP 必须 design 确认”“user approved spec 才能 planning”等无条件门闩。 |
| AC-005 | REQ-006 | SDD checklist、plan self-review、多视角和 verification 规则仍存在；压力测试能区分“无决策自动推进”和“有决策必须询问”。 |

### Edge cases / assumptions

- 非阻塞备注和 agent 可依据既有约束自行作出的低风险选择，不算人类决策项，但必须写入 assumptions/decisions。
- 两个方案只要会显著改变用户可见范围、风险、成本、兼容性或交付结果，即属于人类决策项；不能借“agent 推荐方案”自动吞掉。
- 用户最初明确授权执行目标，不等于授权 push、PR、部署、删除或风险接受。
- 用户显式说“先给我看 design/plan”时，即使无其他待确认项，也必须停在所点名的审核点。

### Non-functional requirements

- 规则必须可被关键词扫描和压力场景稳定验证。
- 高频入口技能只保留摘要，详细判定以 brainstorming / writing-plans 为单一权威，避免重复漂移。

### Interfaces and contracts

无应用 API、数据格式或运行时契约变化；改变的是 agent 流程契约和文档审计字段。

## Phase 2 — Technical approach

**Selected approach:** 原位扩展现有 design skip 与 plan auto-execute 规则，将 light-only 条件改为 mode-agnostic 的 `no human decision items` 判定；同步所有强制人工审核措辞与元数据字段，不新建第二套审核框架。

**Rule ownership:**

- `sangfor-brainstorming/SKILL.md`：design 自动放行的权威判定、禁止项与流程分支。
- `sdd-design-checklist.md`：自审完成后的 auto-advance / human-decision 分流。
- `sangfor-writing-plans/SKILL.md` + `plan-auto-execute-gate.md`：plan 自审、自动执行与 manual 分流。
- `use-sangfor-sop`、`light-sop-lane.md`、`sop-lifecycle-envelope.md`、`artifact-model.md`：只同步摘要和状态字段。

**Skill pressure baseline (RED, pre-edit):**

1. full SOP design 即使自审通过且无 open questions，现行 `User Review Gate` 仍要求等待用户明确批准。
2. writing-plans 前置条件仍要求 “user approved spec”，无法接受 full SOP 的自审自动放行审计行。
3. lifecycle 的 L-Design 完成条件仍固定为 “user approved spec for planning”，会让执行器回退到人工门。

**Verification approach:** 使用同一组高压场景在修改前后测试；再用结构断言扫描无条件人工审核措辞、检查允许暂停的决策条件以及 design/plan 审计字段一致性；最后运行仓库可用的完整校验与 `git diff --check`。

**Decisions:** 文档深度与人类审核解耦；自审质量门保留；询问由“存在真实决策/授权点”触发。

**Open questions:** 无。
