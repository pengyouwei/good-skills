# Subagent 模型成本门（相对主会话）

**Work type:** `other`  
**Document language:** `zh-CN`  
**Date:** 2026-08-12  
**Path context:** `sop_documentation/2026-08/subagent-model-cost-gate/backend`  
**Dialogue:** `collapsed`  
**Rationale:** 用户明确要求 subagent 默认跟主会话或更便宜模型，更贵须授权；并回 `A` 选定「相对主会话」判定，无剩余人决策项。  
**Residual assumptions / open questions:** 无。  
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

### 问题与目标

派发 subagent 时，代理常显式指定比主会话更贵的模型，抬高成本。目标是在 SOP 中强制：**默认继承主会话或选用不贵于主会话的模型；任何更贵选型必须先获用户授权。**

### Product approaches

1. **仅软提示：** 文案建议 inherit，无契约测试；易被忽略。
2. **相对主会话硬门（采用）：** 允许 inherit/省略/同档或更便宜；升级须显式授权；用静态契约卡住关键 Skill 文案。
3. **固定档位表：** 维护绝对贵贱名单；跨平台改价成本高，且与用户选择 A 不符。

### 成功标准

- 调度/实现/审查相关 Skill 写明相对主会话成本门。
- Cursor 工具说明写明 Task `model` 默认 `inherit`。
- 契约测试能检出缺失门禁文案。
- 用户显式点名更贵模型或书面授权时仍可升级。

### Non-goals

- 不改平台计费、不硬编码厂商价目表。
- 不禁止用户授权后的更贵模型。
- 不改变「何时派发 subagent」的独立性门禁。

## Specification (SDD)

### Scope

**In scope:**

- `sangfor-dispatching-parallel-agents`、`sangfor-subagent-driven-development`、`sangfor-requesting-code-review` 的模型选型纪律。
- Cursor `Task` 的 `model` 参数说明（`cursor-tools.md`）。
- 静态契约测试断言关键 token。

**Out of scope:**

- Codex/Claude 等无显式 model 参数平台的运行时强制（仅保留「勿主动升级」语义）。
- 安装脚本之外的用户本机强制拦截。

### Requirements

- **REQ-001:** 派发 worker/reviewer 时，控制器 **MUST** 默认使用与主会话相同的模型（平台语义为 `inherit`、省略 `model`，或等价「跟父会话」）。
- **REQ-002:** 控制器 **MAY** 在未获额外授权时选择**不贵于**主会话的模型；判定 **MUST** 相对主会话当前模型，不得依赖固定绝对价目表。
- **REQ-003:** 控制器 **MUST NOT** 在未获用户显式授权时，为 subagent 指定**贵于**主会话的模型。
- **REQ-004:** 用户在本回合显式点名模型、或书面授权升级时，控制器 **MAY** 使用更贵模型，并 **SHOULD** 在派发说明中记录授权依据。
- **REQ-005:** 相关 Skill 与 Cursor 工具说明 **MUST** 含可扫描的成本门文案；契约测试 **MUST** 覆盖至少 dispatching 与 subagent-driven Skill。

### Acceptance criteria

- **AC-001 (REQ-001, REQ-002, REQ-003):** dispatching 与 subagent-driven Skill 正文含相对主会话默认/`inherit`、允许同档或更便宜、禁止未授权升级的规范句。
- **AC-002 (REQ-003, REQ-004):** 文案区分「未授权禁止升级」与「用户显式授权可升级」。
- **AC-003 (REQ-005):** `cursor-tools.md` 写明 Task `model` 默认 `inherit`；`scripts/test-compact-coordination-profile.sh` 对上述 token 有 `require_pattern`。
- **AC-004 (REQ-005):** 审查派发路径（`sangfor-requesting-code-review`）含同一成本门指针或等价句，避免审查 worker 单独升级。

### Non-functional requirements

- 文案增量短；不引入运行时依赖。
- 跨平台：有 `model` 参数则强制；无参数则「勿主动要求更贵模型」语义即可。

### Edge cases, constraints, assumptions

- 主会话已是顶配：`inherit` **MUST** 允许，无需再问。
- 平台无法获知主会话模型 slug：省略 `model` / `inherit` 视为合规。
- 「更便宜」存疑时：控制器 **MUST** 回退 `inherit`，不得赌升级。
- 无外部 API/schema 合同变更。

## Phase 2 — Technical approach

### Technical approaches

1. **Skill 内嵌短门禁 + 契约扫描（采用）：** 在并行调度、subagent 执行、审查 Skill 与 `cursor-tools.md` 增加同一规则段；扩展现有 compact 契约脚本。
2. **独立 reference 文件：** 多处链接，但多一跳加载，compact 下过重。
3. **仅改 User Rule：** 覆盖面窄，Skill 派发路径仍会漏。

### 结构

- 权威句放在 `sangfor-dispatching-parallel-agents/SKILL.md`（调度入口）。
- `sangfor-subagent-driven-development/SKILL.md` 与 `sangfor-requesting-code-review/SKILL.md` 复述或交叉引用同一门禁。
- `use-sangfor-sop/references/cursor-tools.md` 写 Cursor Task `model: inherit` 默认。
- `scripts/test-compact-coordination-profile.sh` 增加 `require_pattern`。

### Decisions

- 「更贵」= 相对主会话；用户选择 A。
- 无独立价目表文件。

---

## Addendum — Cursor Auto Cost / Auto Balance（2026-08-12）

**Work type:** `other`  
**Dialogue:** `collapsed`  
**Rationale:** 用户追加：成本门须包含 Auto Cost 与 Auto Balance，且 Auto Cost 比 Auto Balance 更便宜。  
**Residual assumptions / open questions:** 无。  
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis

Cursor 会话常见「Auto Cost」「Auto Balance」。相对排序若不写明，代理无法判断从 Balance 降到 Cost 是否允许、或从 Cost 升到 Balance 是否须授权。

### Specification (SDD)

**In scope:** 在相对主会话门禁中增加这对 Cursor 模式的已知相对序。  
**Out of scope:** 仍不维护完整厂商价目表；其它模型无已知序时继续存疑→inherit。

- **REQ-006:** 成本门 **MUST** 显式包含 Cursor **Auto Cost** 与 **Auto Balance**。
- **REQ-007:** 相对序 **MUST** 为 **Auto Cost 比 Auto Balance 更便宜**（Auto Cost < Auto Balance）。因此：父会话为 Auto Balance 时，未授权可选 Auto Cost；父会话为 Auto Cost 时，未授权 **MUST NOT** 升到 Auto Balance。

**AC-005 (REQ-006, REQ-007):** dispatching Skill（及契约测试）含 `Auto Cost`、`Auto Balance` 与「Cost 更便宜 / Cost < Balance」可扫描表述。

### Phase 2 — Technical approach

在 `Model cost gate` 增加一条 Cursor 相对锚点；`cursor-tools.md` 与契约脚本同步；不新增独立价目文件。

---

## Addendum — 同模型优先 + 会话级授权（2026-08-12）

**Work type:** `other`  
**Dialogue:** `collapsed`  
**Rationale:** 用户确认无可靠运行时比价后，要求简化：优先同模型；否则须用户授权；单次授权覆盖整段主会话。本 addendum **取代** 相对贵贱与 Auto Cost/Balance 免授权降档规则。  
**Residual assumptions / open questions:** 无。  
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis

相对价目无法在代理侧科学执行。更简规则：只认「是否与主会话同一模型」。

### Specification (SDD)

**In scope:** 简化 Model cost gate；更新契约与 Memory。  
**Out of scope:** 维护价目表、Auto Cost/Balance 相对序免授权例外。

- **REQ-008:** 未获授权时，控制器 **MUST** 仅使用与主会话相同的模型（`inherit` / 省略 `model` / 等价同模）。
- **REQ-009:** 任何**不同于**主会话的模型 **MUST** 先获用户显式授权；**MUST NOT** 以「更便宜」为由免授权。
- **REQ-010:** 用户一次显式授权（点名模型或书面允许非同模）**MUST** 在**当前主会话**内持续有效，直至会话结束或用户撤回；**MUST NOT** 要求每个 worker 回合重复授权。
- **REQ-011:** 先前 REQ-002/006/007 的「更便宜免授权 / Auto Cost 降档免授权」**MUST** 视为废止。

**AC-006 (REQ-008–011):** dispatching Skill 写明 same-model default、different-model needs auth、session-scoped authorization；契约测试断言上述 token，且不再要求 Auto Cost 免授权降档文案。

### Phase 2 — Technical approach

重写 `Model cost gate` 短段；同步 subagent/review/`cursor-tools`；替换契约 `require_pattern`；更新 Memory 条目。
