# Regenerate SOP Documentation Implementation Plan

> **For agentic workers:** Do **not** implement from this file without loading the execution skill on the **`Execute with:`** line below. Checkbox (`- [ ]`) syntax tracks progress in this file.

**Execute with (REQUIRED):** `sangfor-executing-plans`

**Design:** `sop_documentation/2026-06/regenerate-sop-doc/backend/design.md`
**SDD gate:** satisfied — REQ/AC + self-review per `sangfor-brainstorming/references/sdd-design-checklist.md` on 2026-06-15
**Approved:** yes — user requested regeneration and accepted scope expansion for outdated images on 2026-06-15
**Document language:** `zh-CN`
**Work type:** `other`

**Goal:** 重新生成 `sop_documentation` 主 SOP 指南，必要时重绘图片资产，并沉淀 CodeGraph 初始化误判经验。

**Architecture:** 以 `SOP_Workflow_Guide.md` 为主源，图片源文件和导出 PNG 作为辅助说明资产，`SOP_Workflow_Guide.html` 作为同步浏览版本。交付不改变 SOP 技能、脚本或 hook 行为。

**Tech Stack:** Markdown, draw.io CLI (`drawio`), static HTML, shell verification.

**TDD:** 文档/图示交付不修改生产代码；若后续触碰脚本或运行时代码，必须先加载 **`sangfor-test-driven-development`** 并补充任务。

**Test coverage:** 无生产代码创建或修改；本计划的验证对象为文档、图片引用、HTML 同步和 CodeGraph 状态证据。

**Test integrity (business logic):** 不修改 SOP 技能行为来迎合文档；若文档发现技能实现与预期不一致，本轮只记录差异，不改变行为。

**Code comments:** 文档使用必要说明，不堆叠重复解释；保留关键 token 原文。

**Integration Tests:** 不涉及运行时集成；验证见 `## Verification (pre-merge)`。

## Multi-perspective checklist (mandatory)

- [x] **CEO posture** — HOLD SCOPE。本轮只解决“说明清楚”的交付目标：主文档、HTML、图示一致性、CodeGraph 经验。不会扩展到 SOP 技能重构、安装脚本改造或 README 推广策略重写。
- [x] **Eng minimum** — 最小变更是重写 `SOP_Workflow_Guide.md`、同步 HTML、按需更新四组图源和 PNG、补齐本轮设计/计划沉淀。复用现有 `sop_documentation` 目录和 drawio 资产命名；若图完全过时，仍优先覆盖原文件名以避免链接迁移。预计触碰 6-10 个文档/资产文件，属于单一文档交付面，不拆分子项目。
- [x] **Design** — 本轮没有产品 UI，但有读者体验：文档必须从核心模型到操作清单递进，图示必须服务章节理解。残余风险是图过细导致维护成本上升；任务 2 要求图只表达关键关系，不复刻所有技能细节。
- [x] **DevEx** — 文档面向使用 SOP 的工程师，是开发者体验交付。第一成功路径是读者打开 Markdown/HTML 后能知道入口、路径锁定、Todo/plan 双轨、CodeGraph 排错和完成门禁。任务 1/3/4 分别覆盖正文、HTML 和可验证排错说明。
- [x] **Error & rescue / observability** — 主要失败模式：Markdown 与 HTML 漂移、图片链接断裂、旧图误导、CodeGraph 状态误判、占位符残留。验证通过 `rg`、文件存在检查、CodeGraph MCP status、HTML 关键段落检查和 drawio 导出命令输出提供可见信号。

## SOP lifecycle envelope (mandatory)

Full-workflow checklist — derived from `use-sangfor-sop` § Single workflow.  
**Progress:** one `[sop]` line on phase change — `references/sop-lifecycle-progress.md`.  
**Inner plan:** Tasks 1…N below remain the archived implementation checklist.

- [x] **L-Entry** — `use-sangfor-sop`: Path locked; CodeGraph available
- [x] **L-Design** — `design.md` committed + approved (`Design:` line)
- [x] **L-Plan** — this `plan.md` committed (multi-perspective + envelopes + Tasks 1…N)
- [x] **L-Implement** — Task 0 + Tasks 1…N; TDD not applicable unless production code is touched
- [x] **L-Review** — Task N+1 self/code review
- [x] **L-Verify** — Task N+2 (`sangfor-verification-before-completion`)
- [x] **L-Close** — Task N+3 branch finish / closeout
- [x] **L-Memory** — `sangfor-memory` capture-or-skip (Task N+3)
- [x] **L-Artifacts** — `design.md` / `plan.md` aligned with delivery; artifact gate satisfied

## SOP live-state checklist

- [x] Platform todos created
- [x] Platform todos reconciled with `plan.md`
- [x] Review gate done
- [x] Verification gate done
- [x] Memory gate done or skipped
- [x] Artifact gate done

## Pass gate (implementation tasks)

Applies to **every** implementation task (Tasks 1…N) unless a task declares **Pass gate: task-specific** below.

Do **not** start the next task until **all** items for the current task pass (procedures per header **Execute with:**).

- [x] TDD cycle complete for this task (red -> green -> refactor), or task explicitly documents no production-code change
- [x] This task’s verification passes (fresh command + output in session)
- [x] Checkpoint: summarize completed steps and evidence before continuing
- [x] This task’s implementation-step checkboxes in `plan.md` updated

## Verification (pre-merge)

### A. Plan-delta production files and coverage

No production code files are created or modified. File-scoped code coverage is not applicable because this plan only changes documentation and diagram assets.

### B. Documentation and asset checks

Run these from repository root:

```bash
rg -n "TBD|TODO|FIXME" sop_documentation/SOP_Workflow_Guide.md sop_documentation/2026-06/regenerate-sop-doc/backend/design.md
test -f sop_documentation/SOP_Workflow_Guide.html
test -f sop_documentation/01_overall_workflow.png
test -f sop_documentation/02_brainstorming_detail.png
test -f sop_documentation/03_execution_detail.png
test -f sop_documentation/04_layered_architecture.png
rg -n "CodeGraph|项目索引|Path|平台 Todo|Memory Gate|Artifact Gate" sop_documentation/SOP_Workflow_Guide.md
```

Expected:
- Placeholder scan has no blocking placeholders.
- HTML file exists.
- All referenced PNG files exist.
- Required key concepts appear in the regenerated guide.

### C. CodeGraph evidence

Run:

```bash
codegraph --version
```

Then verify MCP status through the available CodeGraph tool for `/Users/waylon/projectNew/public_rules_for_rd`.

Expected:
- CLI prints a version.
- MCP status reports indexed files/nodes/edges instead of “not initialized”.

## SOP execution envelope

### Task 0: Execution setup

- [x] **Step 1:** Load `sangfor-executing-plans` before implementation, or explicitly continue inline under this plan in the same SOP session.
- [x] **Step 2:** Isolated workspace considered; current workspace is acceptable because this is an in-place documentation rewrite.
- [x] **Step 3:** Read `plan.md` and `design.md` from disk.
- [x] **Step 4:** Confirm `## Multi-perspective checklist (mandatory)` is complete.
- [x] **Step 5:** Platform todos created for lifecycle phases.
- [x] **Step 6:** Mark L-Implement when starting Task 1; emit `[plan]` progress lines as tasks complete.

### Task 1: Rewrite the Markdown guide

**Files:**
- Modify: `sop_documentation/SOP_Workflow_Guide.md`

- [x] **Step 1:** Replace the old phase-list structure with a reader-first structure: purpose, core model, lifecycle, key mechanisms, CodeGraph lessons, troubleshooting, quick checklist.
- [x] **Step 2:** Include explicit explanations for Path, platform Todo, `design.md`, `plan.md`, Verification Gate, Memory Gate, and Artifact Gate.
- [x] **Step 3:** Add a CodeGraph failure table covering CLI missing, MCP missing, project index missing, and session refresh/stale tool state.
- [x] **Step 4:** Keep references to visual assets only where they clarify the adjacent section.
- [x] **Step 5:** Run `rg -n "CodeGraph|项目索引|平台 Todo|Artifact Gate|Memory Gate" sop_documentation/SOP_Workflow_Guide.md`.

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task 2: Refresh diagrams and exported images

**Files:**
- Modify: `sop_documentation/01_overall_workflow.drawio`
- Modify: `sop_documentation/01_overall_workflow.png`
- Modify: `sop_documentation/02_brainstorming_detail.drawio`
- Modify: `sop_documentation/02_brainstorming_detail.png`
- Modify: `sop_documentation/03_execution_detail.drawio`
- Modify: `sop_documentation/03_execution_detail.png`
- Modify: `sop_documentation/04_layered_architecture.drawio`
- Modify: `sop_documentation/04_layered_architecture.png`

- [x] **Step 1:** Review each old diagram against the rewritten guide and decide whether to update or replace it.
- [x] **Step 2:** Update source diagrams so they show current lifecycle gates, dual-track Todo/plan state, CodeGraph index/MCP distinction, and Memory/Artifact closeout.
- [x] **Step 3:** Export PNGs using `drawio` or an equivalent local export path.
- [x] **Step 4:** Verify each PNG exists and has non-zero size.

**Pass gate:** task-specific — default items **plus**:
- [x] Each Markdown image reference points to an updated or explicitly retained asset.

### Task 3: Regenerate HTML

**Files:**
- Modify: `sop_documentation/SOP_Workflow_Guide.html`

- [x] **Step 1:** Generate HTML from the final Markdown.
- [x] **Step 2:** Confirm the HTML contains the guide title, CodeGraph troubleshooting section, and image references.
- [x] **Step 3:** Ensure relative image paths remain browser-readable from `sop_documentation/`.

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task 4: Align artifacts and execution state

**Files:**
- Modify: `sop_documentation/2026-06/regenerate-sop-doc/backend/plan.md`

- [x] **Step 1:** Check off completed implementation tasks in this plan.
- [x] **Step 2:** Ensure `design.md` still matches final delivered scope.
- [x] **Step 3:** Run the verification commands in `## Verification (pre-merge)`.

**Pass gate:** default — satisfy **Pass gate (implementation tasks)** above for this task.

### Task N+1: Whole-implementation review

- [x] Review the full changed scope: guide, HTML, diagrams, design, plan.
- [x] Fix Critical/Important issues before verification.

### Task N+2: Verification

- [x] Run `## Verification (pre-merge)` with fresh output.
- [x] Confirm no production semantics changed.
- [x] Confirm `design.md` / `plan.md` match delivered documentation.

### Task N+3: Close cycle

- [x] Finish branch or leave changes ready per user preference.
- [x] Invoke `sangfor-memory` and capture CodeGraph lesson or record `memory-skip:`.

## Supplement plan — Report-oriented visual version (2026-06-15)

### Supplement Task 1: Reframe guide into slide-report structure

**Files:**
- Modify: `sop_documentation/SOP_Workflow_Guide.md`

- [x] Reduce long explanatory sections into page-like sections.
- [x] Keep each section focused on one message, one visual, and short talking points.
- [x] Preserve CodeGraph diagnosis and completion gates.

### Supplement Task 2: Add visual assets

**Files:**
- Create: `sop_documentation/05_gate_matrix.drawio`
- Create: `sop_documentation/05_gate_matrix.png`
- Create: `sop_documentation/06_codegraph_diagnosis.drawio`
- Create: `sop_documentation/06_codegraph_diagnosis.png`
- Create: `sop_documentation/07_report_summary.drawio`
- Create: `sop_documentation/07_report_summary.png`

- [x] Add report-oriented diagrams for gates, CodeGraph diagnosis, and final summary.
- [x] Export PNGs and verify non-zero size.

### Supplement Task 3: Generate report deliverables

**Files:**
- Modify: `sop_documentation/SOP_Workflow_Guide.html`
- Create: `sop_documentation/SOP_Workflow_Guide.pptx`

- [x] Regenerate HTML from Markdown.
- [x] Generate editable PPTX with slide-style narrative and visual assets.
- [x] Verify Markdown/HTML/PPTX exist and contain the core story.

### Supplement Task 4: Verify and close addendum

- [x] Run placeholder and asset checks.
- [x] Render or inspect PPTX enough to prove it is readable.
- [x] Update this supplement checklist and commit changes.

## Supplement plan — Wide HTML and advantage comparison report (2026-06-15)

### Supplement Task 5: Fix existing HTML width

**Files:**
- Create: `sop_documentation/report-wide.css`
- Modify: `sop_documentation/SOP_Workflow_Guide.html`

- [x] Add wide-screen report CSS that removes the pandoc `max-width: 36em` constraint.
- [x] Regenerate `SOP_Workflow_Guide.html` with the shared CSS.
- [x] Verify the generated HTML references the wide stylesheet.

### Supplement Task 6: Create advantage comparison report

**Files:**
- Create: `sop_documentation/SOP_Advantage_Report.html`

- [x] Create a new HTML report focused on layered advantages, not operational steps.
- [x] Include comparison against ordinary agent usage.
- [x] Include visual report-style sections: cards, matrix, and summary.

### Supplement Task 7: Verify comparison deliverables

- [x] Verify both HTML files are non-empty and use wide CSS.
- [x] Verify advantage report contains layered advantages and comparison sections.
- [x] Commit the supplement.

## Supplement plan — Platform Todo final reconcile fix (2026-06-15)

### Supplement Task 8: Patch platform Todo rules

**Files:**
- Modify: `.claude/skills/use-sangfor-sop/references/platform-todo-sync.md`
- Modify: `.claude/skills/use-sangfor-sop/references/sop-lifecycle-todo-gate.md`
- Modify: `.claude/skills/use-sangfor-sop/SKILL.md`

- [x] Add final reconcile gate that requires re-reading `plan.md`.
- [x] Require a final platform Todo API call before done/fixed/complete wording.
- [x] Mark stale platform Todo UI/API as incomplete when `plan.md` is checked.

### Supplement Task 9: Patch execution and verification gates

**Files:**
- Modify: `.claude/skills/sangfor-executing-plans/SKILL.md`
- Modify: `.claude/skills/sangfor-verification-before-completion/SKILL.md`

- [x] Require final Todo reconcile after N+3 / memory closeout.
- [x] Require final Todo reconcile inside verification-before-completion gate.
- [x] Add stale platform Todo state as a verification red flag.

### Supplement Task 10: Verify and close Todo reconcile fix

- [x] Search skill files for the new final reconcile wording.
- [x] Confirm this `plan.md` has no unchecked items.
- [x] Reconcile the live platform progress before final response.
