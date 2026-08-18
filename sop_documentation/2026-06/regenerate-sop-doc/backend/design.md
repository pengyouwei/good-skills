# Regenerate SOP Documentation
**Work type:** `other`
**Document language:** `zh-CN`
**Date:** 2026-06-15
**Path context:** `sop_documentation / 2026-06 / regenerate-sop-doc / backend`

**Dialogue:** `collapsed`
**Rationale:** 用户明确要求“重新生成sop_doc，有必要的话抛弃掉原来的内容重新编排，目的是说明清楚”，随后补充“总结codegraph失败的经验，避免后续误判”。现有 `sop_documentation/SOP_Workflow_Guide.md`、`README.md`、`一纸禅.md` 和 CodeGraph 初始化输出足以支撑低风险文档重编。
**Residual assumptions / open questions:**
- `sop_doc` 指现有 `sop_documentation/SOP_Workflow_Guide.md` 及其同步 HTML 版本。
- 现有 drawio/png 图源可能已经过时；本次必须审查图文一致性，必要时重绘或替换图片资产。

## Phase 1 — Analysis

### Current state

现有 `SOP_Workflow_Guide.md` 覆盖了整体阶段、分层架构、头脑风暴、执行分支和收尾，但说明方式偏“技能清单 + 阶段枚举”。对新读者来说，最容易误解的点是：

- `Path: pending/locked`、平台 Todo、`design.md` / `plan.md` 三者的职责边界不够突出。
- CodeGraph 被称为“可选”，但 SOP gate 在未初始化时会阻塞实质工作；缺少“MCP 已配置但项目索引缺失”的判断经验。
- Memory gate、Artifact gate、Verification gate 的完成顺序和证据要求散在不同段落。
- 主链路中“什么时候问用户、什么时候可折叠、什么时候必须停下”没有形成操作清单。

### Desired outcome

重编后的 SOP 文档应当让读者按以下顺序看懂：

1. 先知道 SOP 解决什么问题，哪些规则是硬门禁。
2. 再知道一次任务从入口到收尾如何走。
3. 然后知道每个关键产物和工具状态由谁负责。
4. 最后知道常见误判如何排查，尤其是 CodeGraph 初始化失败的真实原因分类。

### Approach options

1. **保守修补原文**：只在现有章节里补几段说明。成本低，但仍保留原来的散点式结构。
2. **完全重编主文档，保留资产**：重写 Markdown 和 HTML，保留已有图、文件名和入口链接。更符合“说明清楚”的目标，风险可控。
3. **拆成多份手册**：把安装、执行、排错、图示拆开。长期可维护性较好，但本次范围会扩大，且可能和 `一纸禅.md` 重叠。

选择方案 2：它直接改善主文档的可读性，同时避免无关的目录重构。

## Specification (SDD)

### Scope

**In scope:**
- 重写 `sop_documentation/SOP_Workflow_Guide.md`，以清晰解释 SOP 主链路为第一目标。
- 同步生成 `sop_documentation/SOP_Workflow_Guide.html`，确保浏览器版本与 Markdown 主文档一致。
- 在主文档中加入 CodeGraph 失败经验：区分 MCP 配置缺失、CLI 缺失、项目索引缺失、当前会话 MCP 未刷新。
- 审查并更新 `sop_documentation/01_*.png`、`02_*.png`、`03_*.png`、`04_*.png` 及其源文件，使图示与重编后的主文档一致。
- 新增本次工作 `design.md` / `plan.md` 沉淀，记录目标、任务和验证。

**Out of scope:**
- 不改 SOP 技能实现逻辑、安装脚本或 hook 行为。
- 不改变 `README.md` / `一纸禅.md` 的推广说明。

### Requirements

- **REQ-001 MUST** 重编主 SOP 文档，使其按“核心模型 → 执行链路 → 关键机制 → 排错经验 → 速查清单”的阅读路径组织。
- **REQ-002 MUST** 明确说明 Path、平台 Todo、`design.md`、`plan.md`、Memory、Verification、Artifact gate 的职责边界。
- **REQ-003 MUST** 总结 CodeGraph 失败经验，避免把“MCP 已配置但项目未索引”误判为“必须等待用户确认跳过”。
- **REQ-004 MUST** 同步 HTML 产物，避免 Markdown 与 HTML 内容漂移。
- **REQ-005 MUST** 审查现有图片资产是否仍匹配新文档；若过时，MUST 重绘或替换对应图源和导出图片。
- **REQ-006 SHOULD** 优先使用可维护的文本化/结构化图源，避免仅有不可编辑的位图资产。

### Acceptance criteria

- **AC-001 traces REQ-001:** `SOP_Workflow_Guide.md` 有清晰的目录化结构，首屏能说明读者应如何理解 SOP。
- **AC-002 traces REQ-002:** 文档中存在专门章节解释 Path / Todo / design / plan / gate 的关系。
- **AC-003 traces REQ-003:** 文档中存在 CodeGraph 排错表，并覆盖 CLI、MCP、项目索引、会话刷新四类情况。
- **AC-004 traces REQ-004:** `SOP_Workflow_Guide.html` 的正文内容与 Markdown 版本一致，可通过文件存在与标题/关键段落检查验证。
- **AC-005 traces REQ-005:** 每张主文档引用图片都能对应新文档中的章节语义；过时图片已更新，未更新图片有明确保留理由。
- **AC-006 traces REQ-006:** 更新后的图源可在仓库中编辑，且导出图片可被 Markdown 和 HTML 引用。

### Non-functional requirements

- 文档语言使用中文，关键技能名、文件名和状态 token 保持英文原文。
- 不引入需要额外安装的生成工具链；HTML 可用仓库已有环境或轻量脚本生成。

### Edge cases, constraints, assumptions

- 如果 Markdown 转 HTML 工具不可用，允许用小型本地脚本生成静态 HTML，但必须避免改写 Markdown 语义。
- 如果现有图与新文案局部不完全对应，优先改图；只有当差异不影响读者理解时才保留，并在执行记录中说明理由。
- `.codegraph/` 是项目索引产物，通常由其 `.gitignore` 控制，不作为文档交付物提交。

## Phase 2 — Technical approach

### File changes

- `sop_documentation/SOP_Workflow_Guide.md`：完整重编主文档。
- `sop_documentation/SOP_Workflow_Guide.html`：从新 Markdown 同步生成。
- `sop_documentation/01_overall_workflow.*`、`02_brainstorming_detail.*`、`03_execution_detail.*`、`04_layered_architecture.*`：审查后按需重绘/替换。
- `sop_documentation/2026-06/regenerate-sop-doc/backend/design.md`：本设计文档。
- `sop_documentation/2026-06/regenerate-sop-doc/backend/plan.md`：实施计划与执行清单。

### Implementation notes

1. 先写设计文档并自查 SDD。
2. 写计划文档，列出文档改写、HTML 生成、验证、记忆沉淀步骤。
3. 重写 Markdown 主文档，确定需要的图示集合。
4. 审查旧图；对过时图重绘结构化源文件并导出 PNG。
5. 生成 HTML，并检查标题、关键章节、图片引用和 CodeGraph 表格。
6. 运行 Markdown 关键字/链接级验证，确认没有未完成标记、断链或图文漂移。

### Interfaces and contracts

No external API, runtime, schema, or wire contract change. The contract is documentation-facing: existing users can continue opening `sop_documentation/SOP_Workflow_Guide.md` and `SOP_Workflow_Guide.html`.

## Decisions

- 采用“完全重编主文档，保留资产”的方式。
- 对图片资产采用“审查后保留或重绘”的方式；如果旧 drawio 与新结构不匹配，可以改用更可维护的结构化图源，但必须保留 Markdown/HTML 可引用的 PNG。
- CodeGraph 经验写入主文档的排错章节，并在本轮 Memory gate 再判断是否需要写入本地长期记忆。
- HTML 作为同步阅读产物保留，避免只更新 Markdown 造成交付不完整。

## Open questions

- None blocking.

## Supplement — Report-oriented visual version (2026-06-15)

### Phase 1 — Analysis

用户反馈当前版本“文字更多”，希望用于汇报，整体应“图更多，稍微偏向 PPT 格式”。这说明主交付物需要从手册阅读场景转向汇报讲述场景：每页表达一个观点，图示承担主要信息，正文只保留讲解锚点。

### Specification (SDD)

#### Scope

**In scope:**
- 将 `SOP_Workflow_Guide.md` 改成页式/汇报型结构，降低长段落密度。
- 增加或更新图示资产，使每个核心观点有对应可视化表达。
- 同步 `SOP_Workflow_Guide.html`。
- 新增 `SOP_Workflow_Guide.pptx`，用于直接汇报。

**Out of scope:**
- 不引入新的 SOP 行为规则。
- 不改安装脚本、hook 或技能源码。

#### Requirements

- **REQ-S1 MUST** 主文档 MUST 采用接近 PPT 的页式结构，每个主要章节以“讲述标题 + 图 + 少量要点”呈现。
- **REQ-S2 MUST** 文档 MUST 增加可视化密度，核心概念不能只依赖长段落说明。
- **REQ-S3 MUST** 生成可直接汇报的 PPTX 文件，且不能只是整页截图。
- **REQ-S4 MUST** HTML、Markdown、PPTX 三类交付在核心叙事上保持一致。

#### Acceptance criteria

- **AC-S1 traces REQ-S1:** `SOP_Workflow_Guide.md` 使用 slide/page 风格标题，并减少长段落。
- **AC-S2 traces REQ-S2:** 主文档引用不少于 7 张当前图示。
- **AC-S3 traces REQ-S3:** `SOP_Workflow_Guide.pptx` 存在且非空，包含可编辑文本/形状与图片。
- **AC-S4 traces REQ-S4:** Markdown、HTML、PPTX 均包含 CodeGraph 经验、三轨模型、生命周期和完成门禁。

### Phase 2 — Technical approach

- 追加 `05_gate_matrix.drawio/png`、`06_codegraph_diagnosis.drawio/png`、`07_report_summary.drawio/png` 等汇报型图示。
- 将 Markdown 重排为 8-10 个“页式”段落，使用图片和简短 bullet 作为主体。
- 使用 presentations runtime 生成 `SOP_Workflow_Guide.pptx`，采用可编辑文本、形状和图片组合。
- 用 `pandoc` 同步 HTML；用文件存在、关键词检索和 PPTX 渲染/导出检查验证。

### Decisions

- 汇报版保留 `SOP_Workflow_Guide.md` 文件名，避免入口链接变化。
- PPTX 作为新增交付物，不替代 Markdown/HTML。

## Supplement — Wide HTML and advantage comparison report (2026-06-15)

### Phase 1 — Analysis

用户进一步反馈两点：

1. 现有 HTML 宽度太窄，汇报浏览效果不好。
2. 希望在当前指南之外，新建一份更自由的汇报文档，用来分层讲清楚 Sangfor SOP 的优势，并与当前版本对比。

这次补充不应继续挤压 `SOP_Workflow_Guide.md`。当前文件承担“工作流讲解”职责；新文档应承担“价值与优势汇报”职责，用更清晰的层次表达：为什么要有 SOP、我们的机制优势在哪里、和普通 Agent 使用方式相比强在哪里、下一步如何推广。

### Specification (SDD)

#### Scope

**In scope:**
- 修复 `SOP_Workflow_Guide.html` 的默认 pandoc 窄版样式，使其适合宽屏浏览和投屏。
- 新增 `SOP_Advantage_Report.html`，作为自由度更高的优势汇报版；该文件可直接使用原生 HTML/CSS，不强制配套 Markdown。
- 新文档以分层优势表达为主，而不是重复 SOP 操作手册。

**Out of scope:**
- 不替换当前 `SOP_Workflow_Guide.md` 的职责。
- 不新增业务指标或未经验证的量化收益。
- 不改 SOP 技能行为。

#### Requirements

- **REQ-W1 MUST** `SOP_Workflow_Guide.html` MUST 使用宽屏布局，正文不再受 pandoc 默认 `max-width: 36em` 限制。
- **REQ-W2 MUST** 新增优势汇报 HTML，MUST 分层说明我们的优势，而不是只罗列技能名。
- **REQ-W3 MUST** 新文档 MUST 能与当前工作流指南形成对比：一个讲“怎么走”，一个讲“为什么强”。
- **REQ-W4 SHOULD** 新文档使用更多视觉化块、矩阵、对比表，减少长段落。

#### Acceptance criteria

- **AC-W1 traces REQ-W1:** `SOP_Workflow_Guide.html` 中不再保留 `max-width: 36em` 的窄版 body 样式，页面主体有宽屏容器。
- **AC-W2 traces REQ-W2:** `SOP_Advantage_Report.html` 存在，并包含至少 4 个优势层次。
- **AC-W3 traces REQ-W3:** 新文档明确区分“工作流指南”和“优势汇报”的使用场景。
- **AC-W4 traces REQ-W4:** 新文档包含对比表、分层矩阵或卡片式表达。

### Phase 2 — Technical approach

- 生成一个 pandoc 可复用 CSS：`sop_documentation/report-wide.css`。
- 用该 CSS 重新生成 `SOP_Workflow_Guide.html`。
- 新建 `SOP_Advantage_Report.html`，采用原生 HTML/CSS 的“汇报页 + 矩阵 + 对比表”结构。

### Decisions

- 不直接把优势叙事塞进现有指南，避免一个文档同时承担“操作说明”和“价值汇报”两个目标。
- 优势汇报版以 HTML 为主交付，不强制保留 Markdown 源。
- 宽屏 CSS 作为共享样式入库，后续同类汇报 HTML 可以复用。

## Supplement — Platform Todo final reconcile fix (2026-06-15)

### Phase 1 — Analysis

用户指出平台进度未完整更新。复盘后确认：现有 SOP 已要求“每步同步平台 Todo 和 `plan.md`”，但缺少完成前的最后一次硬性对账。长任务、侧聊、上下文压缩或恢复后，`plan.md` 可能已经全部勾选，而平台 Todo UI 仍停留在旧状态，导致用户看到的实时进度与审计文档不一致。

### Specification (SDD)

#### Scope

**In scope:**
- 修复 SOP 技能说明，新增完成前最终平台 Todo 对账门禁。
- 覆盖入口规则、compact hook、执行计划技能和完成前验证技能。
- 明确 `plan.md` 勾选完成但平台 Todo 未同步时，不允许声称完成。

**Out of scope:**
- 不改平台 Todo 工具实现。
- 不改已经生成的 SOP HTML/PPTX 文档。

#### Requirements

- **REQ-TODO-1 MUST** SOP cycle final response MUST re-read `plan.md` and call the platform Todo API before any done/fixed/complete wording.
- **REQ-TODO-2 MUST** Platform Todo state MUST match lifecycle and inner plan checkboxes, including L-Artifacts and N+2/N+3, before completion claims.
- **REQ-TODO-3 MUST** If platform Todo UI/API is stale while `plan.md` is checked, completion wording MUST be blocked or explicitly reported as unreconciled.

#### Acceptance criteria

- **AC-TODO-1 traces REQ-TODO-1:** `platform-todo-sync.md` contains a final reconcile gate.
- **AC-TODO-2 traces REQ-TODO-2:** executing and verification skills both require final Todo reconcile before completion wording.
- **AC-TODO-3 traces REQ-TODO-3:** compact hook / entry skill explicitly treats stale platform todos as incomplete.

### Phase 2 — Technical approach

- Patch platform Todo sync reference with a dedicated final reconcile section.
- Patch the compact lifecycle reminder so session-start injected context includes the final gate.
- Patch execution and verification skills so completion flow cannot bypass live progress reconciliation.

## Self-review gate

| Check | Result |
|---|---|
| `## Specification (SDD)` exists with Scope | Pass |
| Requirements use REQ ids and RFC 2119 keywords | Pass |
| Every MUST has at least one AC | Pass |
| No blocking placeholder markers | Pass |
| Edge cases or assumptions listed | Pass |
| Phase 2 matches REQ/AC | Pass |
| Diagram need assessed | Pass — diagrams are in scope; existing assets must be reviewed and updated when they no longer match the regenerated guide |
| Interfaces addressed | Pass — no external contract change |
