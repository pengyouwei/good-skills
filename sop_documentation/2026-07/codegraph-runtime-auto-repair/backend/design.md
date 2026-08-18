# CodeGraph 运行时自动修复（消除假生效）
**Work type:** `defect`
**Document language:** `zh-CN`
**Date:** 2026-07-15
**Path context:** `sop_documentation` / `2026-07` / `codegraph-runtime-auto-repair` / `backend`
**Author:** 邹汶达43913

## Phase 1 — Analysis

### 目标与症状

SOP 可选 CodeGraph 门禁当前以「MCP 配置里有 `codegraph` 条目」判为 **configured**，但运行时常见 `Failed to open SQLite… Underlying error: unable to open database file`（常因 `${workspaceFolder}` 未展开、项目未 `init`、工作区根错误）。结果：会话 Status / L-Entry 像「用了 CodeGraph」，结构性探索实际失败后静默 Grep，形成**假生效**。

**期望：** L-Entry 必须以真实探测成功才可标 `configured-indexed`；失败则同轮自动修复并重试；仍败必须显式 `codegraph-fallback:`。Setup 全平台推荐配置不得再依赖未验证展开的路径变量。

### Defect analysis（摘要）

| Lens | 结论 |
|------|------|
| **Evidence** | CLI/`node:sqlite` 对字面量 `${workspaceFolder}/.codegraph/codegraph.db` 复现 `unable to open database file`；外层文案误导向 Node 版本；本机自包含安装 + 已索引项目可正常工作 |
| **Impact** | Agent 误判索引可用 → 探索质量下降、门禁形同虚设；用户看到反复「SQLite/Node」报错 |
| **Change surface** | `codegraph-optional-gate.md` Runtime repair 仅强调未 init；setup 文档仍推荐 Cursor `${workspaceFolder}` |
| **Hypothesis** | H1：路径变量未展开为主因；H2：未 init；H3：工作区非代码根 — 均须纳入同轮 repair，禁止「配置存在 = 可用」 |
| **Fix verification** | L-Entry 无成功 `codegraph_status` 不得写 `configured-indexed`；setup 示例不再把未验证变量当默认 |

### Product approaches

1. **仅补门禁文案** — 复发于配置层；不采用。  
2. **门禁强制探测 + 全平台 setup 配置加固（采用）** — 当次可修、复发下降；不默认静默改写用户全局 mcp。  
3. **再加 hooks 硬拦** — Cursor 难强制；过重；不采用。

**工程护栏：** 不改上游 CodeGraph 源码；不引入新运行时依赖脚本作为默认路径。

## Specification (SDD)

### Scope

**In scope:**
- `use-sangfor-sop` CodeGraph 可选门禁：L-Entry 强制 `codegraph_status` 探测与同轮 repair 清单（含 SQLite/路径/未 init）。
- 相关 Red Flags / phase usage：禁止把「MCP 已注册」当成「已索引用」。
- `sangfor-codegraph-setup` 与 `codegraph-mcp-by-platform.md`：全 Sangfor 平台（Cursor / Claude / Codex / Gemini / Copilot）MCP 推荐配置与排查表加固。

**Out of scope:**
- 修改上游 CodeGraph 二进制或安装脚本仓库。
- Agent 在探测失败时**无用户确认**静默改写 `~/.cursor/mcp.json` 等全局配置（须走 setup skill 明示步骤才可改）。
- 新增默认 hooks / 独立探测脚本作为硬门禁。
- 改变 CodeGraph 可选属性（仍非 completion hard gate）。

### Requirements

- **REQ-001:** 当活动平台 MCP **configured** 时，完成 **L-Entry** 前 MUST 在当前代码项目根成功执行一次 `codegraph_status`（MCP 优先；必要时 CLI 辅助诊断）。成功前 MUST NOT 将状态记为 `configured-indexed`。
- **REQ-002:** 若探测或结构性调用失败，且错误匹配未初始化、`unable to open database file`、字面量/未解析 `${workspaceFolder}`（或等价占位路径）、或工作区根错误，agent MUST 在**同一轮**执行 Runtime repair（见 Phase 2 清单），然后重试探测；MUST NOT 在未 repair 时降级为主要 Grep 探索并假装 CodeGraph 可用。
- **REQ-003:** 同轮 repair 后仍失败，或用户拒绝索引/修复时，MUST 记录 `codegraph-fallback: <reason>`；MUST NOT 使用 `codegraph-skip:` 掩盖可修复索引失败。
- **REQ-004:** 门禁/ SKILL 文案 MUST 区分 `configured`（仅注册）与 `configured-indexed`（探测成功）；禁止将前者表述为「已可用索引」。
- **REQ-005:** `sangfor-codegraph-setup` 与全平台 MCP 推荐片段 MUST 优先采用 **省略 `--path`（依赖 client rootUri）** 或 **绝对项目路径**；MUST NOT 将「未经验证可展开的 `${workspaceFolder}`」作为默认推荐。
- **REQ-006:** Setup 排查表 MUST 收录本缺陷类症状（外层 Node 文案 + Underlying `unable to open database file`）及对应动作（路径可解析性、`init -i`、重载 MCP）。
- **REQ-007:** Cursor / Claude / Codex / Gemini / Copilot 的路径说明或标准片段 MUST 与 REQ-005 对齐（Copilot 仍可手动块；字段要求如 `tools` 不变）。

### Acceptance criteria

- **AC-001 (REQ-001, REQ-004):** `codegraph-optional-gate.md`（及 `use-sangfor-sop` 相关摘要）写明 L-Entry 强制探测；未成功探测不得完成门禁为 `configured-indexed`。
- **AC-002 (REQ-002):** Runtime repair 节明确覆盖：未 init、`unable to open database file`、未展开路径变量、错误 cwd；步骤含 `init -i` / `sync` / 路径纠偏与重试。
- **AC-003 (REQ-003):** 文档禁止用 `codegraph-skip:` 代替可修复失败；要求 `codegraph-fallback:`。
- **AC-004 (REQ-005, REQ-007):** setup skill + `codegraph-mcp-by-platform.md` 中标准/推荐片段对五平台均不默认依赖未验证 `${workspaceFolder}`；给出 omit `--path` 或绝对路径写法。
- **AC-005 (REQ-006):** setup Troubleshooting 表含本缺陷一行及动作。
- **AC-006 (REQ-004):** Red Flags 或等价处含「MCP 有条目 ≠ configured-indexed」。

### Non-functional requirements

- **No new runtime deps:** 默认不新增 hook/独立探测脚本。
- **Optional tooling:** CodeGraph 仍为可选；completion hard gate 不因本变更改变。
- **Least privilege on user config:** 全局 mcp 文件仅在 setup 明示流程下修改。

### Edge cases, constraints, assumptions

- MCP 已索引但 agent 进程 cwd 非项目根 → 用 CLI `--`/`cd` 到仓库根或修 MCP path。
- 多根工作区：探测应对**当前任务代码根**；绝对路径优先于含糊变量。
- Upstream `codegraph install --print-config` 仍可能打印 `${workspaceFolder}`：SOP 文档 MUST 覆盖/纠正该推荐，不假设 upstream 已改。
- `node:sqlite` / Node 版本外层文案可能误导：repair 须先读 **Underlying error**。
- **Assumptions:** 自包含 `install.sh` 已装则 Node 版本通常足够；本缺陷主因路径/未 init。
- **Diagram:** N/A — 文档与门禁流程变更，无歧义架构图需求。
- **Interfaces:** 无外部 API 合约变更；仅 skill/参考文档与推荐 MCP JSON/TOML 形状。

### Open questions

- 无阻塞项。用户已确认：范围 = 门禁+全平台 setup；L-Entry 强制探测；不默认静默改全局 mcp。

## Phase 2 — Technical approach

### Technical approaches

1. **T1（采用）：** 扩 `codegraph-optional-gate.md` + 镜像/摘要到 `use-sangfor-sop/SKILL.md`、`codegraph-usage-by-phase.md` Red Flags；改 `sangfor-codegraph-setup` 与 `codegraph-mcp-by-platform.md`。  
2. **T2：** 另加 `scripts/` 强制探测 — 拒（跨沙箱/PATH）。  
3. **T3：** 仅 Cursor — 拒（与产品选择不符）。

### Implementation surface（仓库路径）

| 文件 | 变更意图 |
|------|----------|
| `.claude/skills/use-sangfor-sop/references/codegraph-optional-gate.md` | L-Entry 强制探测；扩展 Runtime repair；状态语义 |
| `.claude/skills/use-sangfor-sop/SKILL.md` | CodeGraph gate 摘要与 Red Flags 对齐 |
| `.claude/skills/use-sangfor-sop/references/codegraph-usage-by-phase.md` | 与假生效/禁止 skip 对齐 |
| `.claude/skills/use-sangfor-sop/references/codegraph-mcp-by-platform.md` | 全平台推荐片段与路径规则 |
| `.claude/skills/sangfor-codegraph-setup/SKILL.md` | 推荐配置、排查表、标准 snippet |

若本机 `~/.cursor/skills/sangfor-sop/` 为安装副本，执行阶段须与仓库 `.claude/skills` 保持同源策略（按本仓库安装脚本惯例；以仓库源为准）。

### Runtime repair checklist（normative for agents）

探测/调用失败时同轮按序尝试（可跳过已证明无关步骤）：

1. 确认 `codegraph` 在 PATH（`~/.local/bin`）；`codegraph --version`。  
2. `cd` 到**代码仓库根**；若无 `.codegraph/` → `codegraph init -i`；若有 → `codegraph sync`（或 `index`）。  
3. 读 Underlying error：若为 `unable to open database file` / 路径含字面 `${workspaceFolder}` → 按 setup 指引改为 omit `--path` 或绝对路径（**明示**修改配置并提示用户重载 MCP），勿静默乱改。  
4. 重试 `codegraph_status` / 原查询。  
5. 仍败 → `codegraph-fallback:` + 主路径 rg/Read。

### Decisions

- **D-001:** 产品 B + 技术 T1。  
- **D-002:** L-Entry 强制探测（用户选项 1）。  
- **D-003:** 全平台配置加固（用户选项 2）。  
- **D-004:** 不默认静默改全局 mcp；setup 明示才可改。

### Risks

- Upstream print-config 与 SOP 推荐不一致 → 文档必须写清「以 SOP 推荐为准」。  
- 用户拒绝重载 MCP → 只能 fallback，须在 Status 中可见。

---

## Supplement — 2026-07-16：探活等价 / 缺工具分轨 / Grep flood

**Work type:** `defect`（同 requirement 追加切片）  
**Date:** 2026-07-16  
**Author:** 邹汶达43913  
**Dialogue:** `collapsed`  
**Rationale:** 用户确认路径「历史扩充」；本会话审计已锁定三项改进（status 工具面缺失、缺工具 vs 索引失败、Grep flood）；无未决产品选择。  
**Residual assumptions / open questions:** （无）  
**Design confirmation:** `skipped — minimal-lane — no discussion items`

### Phase 1 — Analysis

**症状（审计证据）：** Cursor `user-codegraph` MCP 工具面常仅暴露 `explore`/`node`/`search`，无 `codegraph_status`。Agent 按旧门禁连调 status → 直接 `codegraph-fallback`，即使 explore 已成功；或自称 `configured-indexed` 后仍连续 ≥5 次结构 Grep。另：缺工具与「索引打不开」混在同一 repair 轨，导致误 fallback。

**期望：** 探活以「证明索引可用」为准，不唯 status 工具名；缺工具走 MCP 面 repair；索引错误走 Runtime index repair；`configured-indexed` 期间结构探查强制 flood 插针。

**Product approaches：** 仅文档门禁补丁（采用） / 改上游 MCP 暴露 status（Out：不改上游） / hooks 硬拦 Grep（拒）。

### Specification (SDD)

**In scope:** `codegraph-optional-gate.md`、`codegraph-usage-by-phase.md`、`use-sangfor-sop/SKILL.md` Red Flags / gate 摘要。  
**Out of scope:** 改上游 CodeGraph；静默改全局 mcp；改变 CodeGraph 可选属性。

| ID | Requirement |
|----|-------------|
| **REQ-008** | L-Entry 探活 MUST 优先 MCP `codegraph_status`；若该工具**不在**当前 MCP tools 列表，MUST 同轮尝试 CLI `codegraph status`，或一次成功的 `codegraph_explore` / `codegraph_search` / `codegraph_node`（非空、非 error）作为探活等价；任一成功即可记 `configured-indexed`。 |
| **REQ-009** | MUST NOT 仅因「MCP 无 `codegraph_status` 工具名」在未做 REQ-008 等价探活与 **MCP tool-surface repair** 前就记 `codegraph-fallback:`。 |
| **REQ-010** | **MCP tool-surface errors**（Unknown tool / tool not in descriptor / status 调用失败但 explore 可用）MUST 与 **Runtime project index errors** 分轨：前者同轮列 tools、CLI status、setup 重载 MCP；后者仍走 init/sync/路径。 |
| **REQ-011** | 当 Status 为 `configured-indexed` 时，结构探查连续 ≥5 次 Grep/SemanticSearch 且其间无 CodeGraph 调用 → MUST 先 `codegraph_explore`（或 search+node）再继续；L-Implement 共享符号 Task 同样适用。 |
| **REQ-012** | 已记 `codegraph-fallback:` 时 MUST NOT 同时将 Status 标为 `configured-indexed`；flood guard 仅在 `configured-indexed` 生效（与现有一致，须写明禁双标）。 |

**Acceptance criteria:**

- **AC-007 (REQ-008,009):** gate 文档写明探活优先级与等价成功条件；禁止「无 status 工具名 → 直接 fallback」。
- **AC-008 (REQ-010):** gate 含 **MCP tool-surface errors** 与 Runtime index 分轨 checklist。
- **AC-009 (REQ-011):** usage-by-phase flood guard 写明 L-Implement / 结构意图；SKILL Red Flag 对齐。
- **AC-010 (REQ-012):** 明确 fallback 与 configured-indexed 互斥。

### Phase 2 — Technical approach

**T1（采用）：** 扩三处文档（gate / usage / SKILL 摘要+Red Flags）；仓库 `.claude/skills`（`~/.cursor/skills/sangfor-sop` 为 symlink，同源）。

**探活顺序（normative）：**

1. 列 MCP `user-codegraph`（或平台等价）tools。  
2. 若有 `codegraph_status` → 调用；成功 → `configured-indexed`。  
3. 若无 status 工具 → CLI `codegraph status`（代码根）；**或** 一次成功 MCP `explore`/`search`/`node`。  
4. 失败且像索引/路径 → Runtime project index repair → 重试。  
5. 失败且像缺工具/MCP 未刷新 → MCP tool-surface repair（明示 reload）→ 重试。  
6. 仍败 → `codegraph-fallback:`（不得标 configured-indexed）。

**Decisions:** D-005 探活等价；D-006 缺工具分轨；D-007 强化 flood（含 L-Implement）。

**Follow-up 2026-07-16（User Rule / hooks pointer）：** Cursor 无 SessionStart 灌全量 skill，在 `hooks/cursor-sangfor-sop-entry.user-rule.md` 增加 ⑦ CodeGraph 一行；Claude/Codex `UserPromptSubmit` 增加等价 pointer。不新增硬拦钩子（仍 Out of scope）。
