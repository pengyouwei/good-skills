# TDD exception allowlist — Design

**Work type:** `other`
**Document language:** `zh-CN`
**Dialogue:** `collapsed`
**Rationale:** 用户已在本线程批准封闭允许清单方案（选项 1）；需求边界与反绕过原则已对齐，无需重复 Phase 1 多轮问答。
**Residual assumptions / open questions:** 无

## Phase 1 — Analysis

收紧 `sangfor-test-driven-development` 中过宽的「Configuration files」例外，改为按 **effect** 判定的封闭允许清单，并强制 `tdd-skip:` 审计行，避免「免 TDD」成为默示漏洞。

**Product approaches:**（单一切片）只改流程技能与交叉引用，不改应用运行时。

## Specification (SDD)

### Scope

**In**
- 定义封闭 `tdd-skip` 允许 ID 与硬门禁
- 删除裸「Configuration files」例外
- 交叉同步 `use-sangfor-sop`（及必要时 writing-plans 指针）
- 补齐绕过借口反表

**Out**
- 不降低 feature / defect / 行为变更的 TDD 强制要求
- 不把 minimal plan 变成 TDD waiver

### REQ

| ID | Requirement |
|----|-------------|
| REQ-1 | TDD 技能 MUST 仅以封闭允许清单 + 显式用户/`AGENTS.md`/`CLAUDE.md`/会话 waiver 作为免完整红绿环依据 |
| REQ-2 | 每个允许跳过 MUST 落一行 `tdd-skip: <id> — <reason>`；默示跳过 MUST 视为违例 |
| REQ-3 | 分类 MUST 按 effect，不得仅按扩展名（yaml/json/toml）自证 |
| REQ-4 | 错误/校验/权限/AC 契约文案 MUST 仍走 TDD；纯展示文案可走 `content-only` / `i18n-value-only` |
| REQ-5 | 清单外借口（「只是配置」「minimal 就免」「小改」）MUST 被显式禁止 |

### AC

- AC-1: 技能中不再出现未加限定的 `Configuration files` 例外条目
- AC-2: 允许清单含 `content-only` | `i18n-value-only` | `docs-config-by-effect` | `generated-unchanged-pipeline` | `throwaway`，且每项有硬门禁
- AC-3: 存在反绕过表，覆盖 config / 字符串 / minimal / UI+逻辑混改
- AC-4: `use-sangfor-sop` 写明例外权威在 TDD 技能，并禁止无 `tdd-skip` 的默示豁免

## Phase 2 — Technical approach

**Selected:** 原位改写 TDD 技能 `When to Use` / 例外 / Rationalizations / Final Rule；入口技能只做指针与 Red Flag，避免双源。

**Skill pressure baseline (RED, pre-edit):**
1. 声称改 feature-flag YAML「是配置」免 TDD → 成功绕过
2. 改错误文案称「只是文案」免 TDD → 成功绕过
3. 静默跳过且无审计行 → 成功绕过

## Addendum — risk-proportional TDD routing (2026-07-22)

**Work type:** `other`
**Dialogue:** `collapsed`
**Rationale:** 用户明确要求进一步放宽小改动的 TDD 限制，并以既有 RBAC 声明式配置为具体样例；三组修改前压力场景确认当前闭集会对声明式配置、纯视觉样式和机械重构统一强制 RED→GREEN。
**Residual assumptions / open questions:** 无
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis

现行策略正确阻止了“只是配置”成为无限豁免，却把“改变实现规则”与“沿用既有规则实例化数据”合并处理，也要求行为中立的机械重构制造没有产品意义的 RED。新的目标是按风险和测试价值分流，而不是按文件类型或 diff 大小分流。

**Product approaches:**

1. 继续维持现行闭集：保护最强，但保留已证实的无效成本。
2. 推荐：保留强制 TDD 轨道，增加带共同硬门槛、命名 ID 和验证凭据的 verification-only 轨道。
3. 仅以行数或文件数判定“小改动”：容易拆分规避，拒绝采用。

### Specification (SDD)

#### Scope

**In**
- 为沿用既有契约的声明式配置、纯呈现修改、已有覆盖的机械重构、测试专用修改和非产品运行时维护提供免 RED→GREEN 入口。
- 每个免 TDD 切片 MUST 记录 `tdd-skip:`，并执行与风险匹配的确定性验证。
- 混合切片、缺陷修复、新增或修改逻辑/契约/算法、不可逆数据变更继续走 TDD。

**Out**
- 不以“改动小”“文件少”“工期短”作为独立豁免理由。
- 不允许缺少来源契约、无法确定验证方式或含语义不确定性的切片自行豁免。

#### Requirements

| ID | Requirement |
|----|-------------|
| REQ-A1 | TDD 技能 MUST 将工作分为 `TDD required` 与 `verification-only skip`，并以变更性质、风险和测试价值判定。 |
| REQ-A2 | verification-only skip MUST 同时满足：范围单一可逆、来源契约已确认、无新的实现语义、存在确定性验证、无混合高风险变化。 |
| REQ-A3 | 既有 RBAC schema/解析器/鉴权语义下新增节点或角色绑定 MAY 使用 `declarative-existing-contract`；验证 MUST 覆盖配置加载、目标授权结果和至少一个防误授权检查。 |
| REQ-A4 | 纯视觉样式 MAY 使用 `presentation-only`；条件渲染、状态、事件、请求、可访问性语义及契约文案变化 MUST 不得混入。 |
| REQ-A5 | 已有测试覆盖的私有符号重命名、移动或等价机械重构 MAY 使用 `mechanical-refactor-covered`；修改前后 MUST 运行同一覆盖集，不得伪造 RED。 |
| REQ-A6 | test-only 与不影响产品运行时的 tooling/build maintenance MAY 使用命名 skip，并以相应测试、构建、lint 或配置 readback 替代 RED→GREEN。 |
| REQ-A7 | bug fix、业务分支/算法、校验/错误/权限算法、schema/API/protocol、迁移/数据转换、安全边界实现或并发语义变化 MUST 继续 TDD。 |
| REQ-A8 | 任一 skip MUST 记录 `tdd-skip: <id> — <reason>; verify: <evidence>`；无验证凭据的 skip MUST 无效。 |

#### Acceptance criteria

- AC-A1: 上述三组修改前压力场景在新规则下分别得到 `declarative-existing-contract`、`presentation-only`、`mechanical-refactor-covered`，不再要求人为制造 RED。
- AC-A2: 同一 RBAC 场景若修改鉴权算法、继承规则或默认授权，必须回到 TDD required。
- AC-A3: 同一 UI 场景若加入条件渲染或交互，必须回到 TDD required。
- AC-A4: 同一 refactor 场景若缺少覆盖或改变签名/可见性/行为，必须回到 TDD required。
- AC-A5: `use-sangfor-sop` 与 planning 文案只引用 TDD 技能作为唯一判定权威，不维护第二份 allowlist。

### Phase 2 — Technical approach

**Selected:** 在 TDD 技能中原位改写默认策略、When to Use、allowlist、反绕过表、检查清单和 Final Rule；入口与 planning 仅同步“允许 verification-only skip”的指针。保留命名闭集，但通过共同硬门槛增加低风险类别，避免开放式“简单改动”豁免。

**Verification strategy:** 修改前的三个独立代理输出作为 RED 证据；修改后用相同原始场景复测，并增加三组反例（RBAC 算法、UI 交互、无覆盖 refactor）验证不会过度放宽。

## Addendum — plan-time per-task test routing (2026-07-22)

**Work type:** `other`
**Dialogue:** `collapsed`
**Rationale:** 用户指出执行 Todo 仍把整个 L-Implement 标成 “TDD 实现”。现有 plan 正文虽提供 verification-only 模板，但总览、Task 元数据和 lifecycle/Todo 标题没有把逐任务分类呈现为一等信息，导致执行视图继续暗示所有任务都必须 RED→GREEN。
**Residual assumptions / open questions:** 无
**Design confirmation:** `self-reviewed — no human decision items`

### Phase 1 — Analysis

目标不是进一步扩大 TDD 豁免，而是把既有的风险比例判定前移到计划编写阶段：每个具体实施 Task 在进入步骤前必须明确选择 `TDD-required` 或 `verification-only`；外围生命周期只表达“已分类并按所选路线执行”，不得用笼统 “TDD 实现” 覆盖全部任务。

### Specification (SDD)

#### Scope

**In**
- `sangfor-writing-plans` 的总览、标准计划头、Task 模板、自检规则。
- 标准 lifecycle 模板与 Cursor Todo 示例中 L-Implement 的中性措辞。
- compact plan 模板中按实施切片记录同样的 plan-time Test route，避免紧凑编排把分类推迟到执行时。
- 用相同场景验证低风险 Task 不再被标为 TDD，同时高风险/不确定 Task 仍回退 TDD。

**Out**
- 不复制或修改 TDD 技能的 verification-only allowlist。
- 不允许仅凭任务名、文件类型、改动大小自行免 TDD。
- 不改变执行器、coverage 或 full verification 门禁。

#### Requirements

| ID | Requirement |
|----|-------------|
| REQ-B1 | writing-plans MUST 在每个 Task 1…N 的步骤之前记录 `Test route: TDD-required` 或 `Test route: verification-only — <allowlist-id>`。 |
| REQ-B2 | 分类 MUST 以 `sangfor-test-driven-development` 为唯一权威；verification-only Task MUST 同时写完整 `tdd-skip: …; verify: …`。 |
| REQ-B3 | 混合 Task MUST 拆分为可独立分类的 Task/切片；无法拆分或分类不确定时 MUST 选择 TDD-required。 |
| REQ-B4 | 标准计划头 MUST 使用“逐 Task 测试路线”措辞，不得用全局 “TDD mandatory/implementation” 暗示所有 Task 都走 RED→GREEN。 |
| REQ-B5 | L-Implement lifecycle 与平台 Todo 标题 MUST 表达“per-task test route”，不得写 `+ TDD` 或 `TDD per …`。 |
| REQ-B6 | plan 自检 MUST 拒绝缺少 Test route、路线与步骤模板不一致、verification-only 缺少 allowlist ID/审计行的 Task。 |
| REQ-B7 | compact plan 没有 Task 1…N 元数据时，MUST 在 `Change` 前按具体实施切片记录等价的 `Test routes (plan-time)`；不得仅在执行 checkbox 中笼统写“分类”。 |

#### Acceptance criteria

- AC-B1: docs/content、声明式既有契约、纯展示等符合 allowlist 的示例 Task 被明确标为 verification-only，不生成 failing-test 步骤。
- AC-B2: 新鉴权算法、缺陷修复、schema/API/迁移或语义不确定示例 Task 被标为 TDD-required，并保留 RED→GREEN 步骤。
- AC-B3: lifecycle 和 Cursor Wave 1 示例不再出现 `L-Implement … + TDD` / `TDD per`。
- AC-B4: `sangfor-writing-plans` 的两个 Task 路线模板都包含显式 `Test route`，且 self-review 检查该字段与步骤一致性。
- AC-B5: compact plan 模板包含逐切片 `Test routes (plan-time)`，使用同一 TDD authority 与 mixed/uncertain fallback。

### Phase 2 — Technical approach

**Selected:** 在 writing-plans 现有章节原位收紧：将总览与 header 改为 per-task routing；新增一个短的 authoring gate；在 TDD 与 verification-only 模板共同位置加入 `Test route` 字段；同步 lifecycle 与 Cursor Todo 文案。allowlist 仍只存在于 TDD 技能。

**Skill pressure baseline (RED, pre-edit):** 给代理三个 Task（纯文档、沿用既有 schema 的 RBAC 数据、新鉴权算法），要求按当前 writing-plans 输出 lifecycle 与任务元数据；预期旧规则仍输出全局 L-Implement TDD，且 Task 元数据没有稳定的 `Test route` 字段。
