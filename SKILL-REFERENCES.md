# Skill 改造借鉴清单

## 文档状态

- 状态：active
- 本清单自身修订锚点（本版本发布时 `git rev-parse HEAD`）：`f0aab89166fc8f597853934426c5049726b494b8` — 若本文件后续单独提交/合并，请用**当时** `HEAD` 替换本行（不要用日历日期代替本仓库修订指针）。
- 目标：记录标准流程 / brainstorming / planning / execution 改造时参考的外部高质量内容

## 记录规则

- 不可丢失任何已采用或评估过的借鉴源（禁止静默删除历史来源）。
- **版本锚点禁止仅用日历日期**：日期无法唯一检出上游内容；Git 类来源必须写 **`commit` / `tag`（可检出 hash）**；非 Git 网页类须写 **存档快照的可解析标识**（例如 `web.archive.org` 的 snapshot id + 完整 URL），不得以「校验日期」「发布日期」单独充当版本记录。
- 每条记录至少包含：来源链接、借鉴点、不直接照搬原因。
- skill 逻辑映射不是本清单必填项，需要时单独维护。

## 正确性校验结论

- 借鉴清单仅用于“思路与约束启发”，不是执行真源。
- 本仓执行真源仅为 `.claude/skills/` 与其 `references/`。
- 当前命名与落盘约定已统一为 `design.md` + `plan.md`（无旧名路径）。
- 上游来源、许可证和基线对照以本清单为准。

## 当前校验记录

- 台账中的 **Git 默认分支 HEAD** 可通过 `git ls-remote <url> HEAD` 复核；表格内 `commit` 为当时记录的检出锚点（如需冻结旧版语义，应保留旧 commit 而非改用「某日看过」描述）。
- 优先采用高影响力或领域权威来源；星标仅作筛选信号，不作为直接照搬依据。`defect` Phase 1 执行真源见 `defect-analysis-lenses.md`。
- 已复核本仓落盘命名与主链路映射（`design.md` / `plan.md`；入口到执行链路一致）。
- 若后续新增借鉴来源，必须补充「来源链接 / **可检出或可存档解析的版本锚点** / 借鉴点 / 不直接照搬原因」。

## 借鉴源与版本台账（不可丢失）

> **版本锚点**：Git 托管须给 `commit` 或 `tag`（可 `git checkout`）；纯网页须给存档快照 **snapshot id + URL**（或其他可解析的内容指纹）。**禁止**用孤立日历日期代替上述锚点。

| ID | 来源 | URL | 版本记录 |
|----|------|-----|----------|
| 1 | obra/superpowers | https://github.com/obra/superpowers | commit: `b55764852ac78870e65c6565fb585b6cd8b3c5c9`（沿用既有对照基线；默认分支当前 HEAD 可能更新）；license: [MIT](https://github.com/obra/superpowers/blob/b55764852ac78870e65c6565fb585b6cd8b3c5c9/LICENSE) (Copyright (c) 2025 Jesse Vincent) |
| 2 | architecture-decision-record | https://github.com/joelparkerhenderson/architecture-decision-record | commit（默认分支 HEAD）: `8ada7402aa1c01ffcb2ee280d0d2d7e7cf060924` |
| 3 | arc42-template | https://github.com/arc42/arc42-template | commit（默认分支 HEAD）: `b29e08928644af7ae49f51d729d14313db0d934c` |
| 4 | awesome-code-review-checklists | https://github.com/mgreiler/awesome-code-review-checklists | commit（默认分支 HEAD）: `267cca213beddf9087ba973057b72466c7109f9d` |
| 5 | frontend-pull-request-checklist | https://github.com/sapegin/frontend-pull-request-checklist | commit（默认分支 HEAD）: `ea24de825d4387bbf6c60f8bf2035623b0af7bad` |
| 6 | microsoft/prompt-engineering | https://github.com/microsoft/prompt-engineering | commit（默认分支 HEAD）: `d50c71a44aef276181611068f7eda7b5a59d9a5f` |
| 7 | microsoft/api-guidelines | https://github.com/microsoft/api-guidelines | commit（默认分支 HEAD）: `577874dc49093ae8f6c4a5996a8f030d3ffbda7b` |
| 8 | kentcdodds/testing-workshop | https://github.com/kentcdodds/testing-workshop | commit（默认分支 HEAD）: `71e4ae28559be0a81500578ad9178e6a3e849a83` |
| 9 | kubernetes/enhancements | https://github.com/kubernetes/enhancements | commit（默认分支 HEAD）: `e2ddea8769ced7775d98da7ebcbb252a3a0f8023` |
| 10 | Atlassian PRD guidance | https://www.atlassian.com/agile/product-management/requirements | 非 Git：**须在存档站锁定 snapshot**（例：`https://web.archive.org/web/<snapshot_id>/https://www.atlassian.com/...`）；不得以单独日期代替 |
| 11 | Rust RFCs | https://github.com/rust-lang/rfcs | commit（默认分支 HEAD）: `efd2744b82ef44ce5359a293f346e4ba0a1a83c7` |
| 12 | Zalando RESTful API Guidelines | https://opensource.zalando.com/restful-api-guidelines/ | 非 Git：**须在存档站锁定 snapshot**；不得以单独日期代替 |
| 13 | OpenAPI Specification | https://github.com/OAI/OpenAPI-Specification | commit（默认分支 HEAD）: `12e4c66e91676e8a8a8280f62526c38e58ec4a38` |
| 14 | The A11Y Project Checklist | https://www.a11yproject.com/checklist/ | 非 Git：**须在存档站锁定 snapshot**；不得以单独日期代替 |
| 15 | web.dev Core Web Vitals | https://web.dev/vitals/ | 非 Git：**须在存档站锁定 snapshot**；不得以单独日期代替 |
| 16 | Test Pyramid (Fowler) | https://martinfowler.com/articles/practical-test-pyramid.html | 非 Git：**须在存档站锁定 snapshot**；不得以单独日期代替 |
| 17 | Google SRE PRR | https://sre.google/sre-book/production-readiness/ | 非 Git：**须在存档站锁定 snapshot**；不得以单独日期代替 |
| 18 | SRE postmortem culture | https://sre.google/sre-book/postmortem-culture/ | 非 Git：**须在存档站锁定 snapshot**；不得以单独日期代替 |
| 19 | x-central/front-workspace (v0) | git@itgitlab.sangfor.com:x-central/front-workspace.git | commit：**克隆后**用 `git rev-parse refs/remotes/origin/<branch>`（或已知 tag）写入此处；不得以单独日期代替（migration-reference only） |
| 20 | garrytan/gstack | https://github.com/garrytan/gstack | commit（默认分支 HEAD）: `c7aefc1abd57733848f24ee84b85d691b2973155`；license: [MIT](https://github.com/garrytan/gstack/blob/c7aefc1abd57733848f24ee84b85d691b2973155/LICENSE) |
| 21 | github/spec-kit | https://github.com/github/spec-kit | commit（`main`）: `688ca1b3c51046498274de80752db2dce11ec1c7`；license: [MIT](https://github.com/github/spec-kit/blob/main/LICENSE) |
| 22 | gotalab/cc-sdd | https://github.com/gotalab/cc-sdd | commit（`main`）: `29aee950f4addc36f9aeecb9881c46540e71ecc9`；license: [MIT](https://github.com/gotalab/cc-sdd/blob/main/LICENSE) |
| 23 | zhu1090093659/spec_driven_develop | https://github.com/zhu1090093659/spec_driven_develop | commit（`main`）: `9f19aa74306ac379868b09677e8e3b3550be04d7`；license: [MIT](https://github.com/zhu1090093659/spec_driven_develop/blob/main/LICENSE) |
| 24 | alirezarezvani/claude-skills（`engineering/spec-driven-workflow`） | https://github.com/alirezarezvani/claude-skills | commit（`main`，台账锚整个仓库；借鉴子路径见条目 21）: `aec188f925a3349d2176907192e0533db02e18f6` |
| 25 | colbymchenry/codegraph | https://github.com/colbymchenry/codegraph | commit（`main`，可选集成锚点；真源见 `sangfor-codegraph-setup`、`codegraph-optional-gate.md`、`codegraph-usage-by-phase.md`、`codegraph-mcp-by-platform.md`）：以 `git ls-remote` 或克隆后 `git rev-parse HEAD` 为准；license: MIT |

## 借鉴清单

### 1. 参考：上游技能集（研究用）

- 链接：https://github.com/obra/superpowers
- 借鉴对象类型：完整技能组合工作法
- 当前可见借鉴点：
  - 以头脑风暴类阶段作为复杂任务强前置，先澄清目标、范围、方案和风险（本仓对应 `sangfor-brainstorming`）。
  - 通过 2-3 个候选方向做对比，避免模型直接跳到单一路径。
  - 用“决策卡片/确认问题”驱动从思考进入 planning。
  - 写计划类技能强调可执行任务拆分、依赖、验证和实施者可直接接手（本仓 `sangfor-writing-plans`）。
  - 执行类技能强调按计划执行、遇范围变化回退、不得越权收尾（本仓 `sangfor-executing-plans`）。
  - 子代理开发强调子任务小粒度、派发上下文最小化、规格符合性评审和质量评审分离（本仓 `sangfor-subagent-driven-development`）。
  - 请求/接收代码评审强调评审前最小上下文、反馈必须验证、不能表演式同意（本仓 `sangfor-requesting-code-review` / `sangfor-receiving-code-review`）。
  - 完成前验证强调 evidence before claims，禁止无验证完成声明（本仓 `sangfor-verification-before-completion`）。
  - 系统化调试强调先找根因，再实施修复，禁止症状式补丁（本仓 `sangfor-systematic-debugging`）。
  - TDD 技能强调失败用例、最小实现、真实行为验证（本仓 `sangfor-test-driven-development`）。
- 不直接照搬原因：
  - 我们需要统一为团队化 SOP
  - 我们要求更强的文档沉淀和门禁
  - 我们要求编码类强制补充集成测试
- 计划落位位置：
  - 标准流程的头脑风暴阶段
  - 思考方向组织方式
  - brainstorming 循环机制
  - `writing-plans` 的任务拆分、计划评审与对设计稿回链
  - `executing-plans` 的范围回退、计划内勾选回写与证据
  - 子代理路径 `subagent-driven-development` 与完成前 `verification-before-completion` 等门禁

### 2. joelparkerhenderson/architecture-decision-record

- 链接：https://github.com/joelparkerhenderson/architecture-decision-record
- 借鉴对象类型：决策记录与状态管理
- 当前可见借鉴点：
  - 决策要可追溯
  - 方案对比和最终结论要显式记录
  - 状态化记录适合映射到 `Decision-ID`
- 不直接照搬原因：
  - ADR 更偏长期架构决策，不完全适合所有 brainstorming 轮次
  - 我们需要更轻量、可嵌入 SOP 的决策写法
- 计划落位位置：
  - 决策卡片
  - `Decision-ID` 体系
  - 状态一致性约束

### 3. arc42/arc42-template

- 链接：https://github.com/arc42/arc42-template
- 借鉴对象类型：技术设计文档结构
- 当前可见借鉴点：
  - 设计文档章节稳定
  - 适合补研发设计视角和技术方案沉淀
  - 适合为需求编码和重构改造提供结构骨架
- 不直接照搬原因：
  - arc42 结构偏重，不能原样压到所有任务场景
  - 我们需要更短链路、更适配对话式推进的模板
- 计划落位位置：
  - 研发设计视角模板
  - 需求方案记录中的技术方案章节
  - 写计划前的方案沉淀骨架

### 4. mgreiler/awesome-code-review-checklists

- 链接：https://github.com/mgreiler/awesome-code-review-checklists
- 借鉴对象类型：代码评审检查项聚合
- 当前可见借鉴点：
  - 代码评审更适合采用“检查清单集合”的组织方式
  - 可按通用、语言、Pull Request、安全等维度拆分检查项
  - 说明了“评审”更像检查型能力，而不是主任务方向
- 不直接照搬原因：
  - 该仓库是聚合索引，不是可直接落地的统一模板
  - 我们需要适配标准流程和顶层独立检查类 skill 的分层体系
- 计划落位位置：
  - `代码评审` 顶层独立检查类 skill
  - `评审与整改` 专项场景包
  - 规范与约束中的评审检查项设计

### 5. sapegin/frontend-pull-request-checklist

- 链接：https://github.com/sapegin/frontend-pull-request-checklist
- 借鉴对象类型：PR 自检与评审前检查
- 当前可见借鉴点：
  - 自检应先于正式评审
  - 评审前需要有测试、文档、截图、依赖说明等最小信息
  - PR 检查更贴近“是否可合并”的简单判断型任务
- 不直接照搬原因：
  - 该清单偏前端领域，不适合作为通用模板原样落地
  - 我们需要支持后端、全栈、非 UI 类型任务
- 计划落位位置：
  - `是否可合并评审` 顶层独立检查类 skill
  - 发布/合并前自检项
  - 统一产物中的验收与验证字段设计

### 6. microsoft/prompt-engineering

- 链接：https://github.com/microsoft/prompt-engineering
- 借鉴对象类型：提示结构与任务组织
- 当前可见借鉴点：
  - 不同任务类型应采用不同结构化模板
  - 模板和约束需要显式分离，便于复用
  - 适合支持“思考方向 / 视角模板 / 规范与约束”分层设计
- 不直接照搬原因：
  - 该仓库重点是通用提示工程，不是团队化开发 SOP
  - 我们需要与文档沉淀、门禁、回退机制联动
- 计划落位位置：
  - 视角模板组织方式
  - 规范与约束的模块拆分
  - brainstorming 模板设计

### 7. microsoft/api-guidelines

- 链接：https://github.com/microsoft/api-guidelines
- 借鉴对象类型：接口与契约规范
- 当前可见借鉴点：
  - 接口设计适合通过稳定的规范章节和一致性规则管理
  - 适合作为 `接口/数据` 视角模板和接口文档约束的参考
  - 能支持“需求编码”方向里接口变更场景的规范化检查
- 不直接照搬原因：
  - 该规范偏 REST API 体系，不覆盖所有内部模块、事件流或前后端协同场景
  - 我们需要缩短为适合团队内部 skill 使用的检查模板
- 计划落位位置：
  - `接口/数据` 视角模板
  - `接口文档.md` 骨架
  - 规范与约束中的接口契约规则

### 8. kentcdodds/testing-workshop

- 链接：https://github.com/kentcdodds/testing-workshop
- 借鉴对象类型：测试与回归验证实践
- 当前可见借鉴点：
  - 测试策略应覆盖不同层次，而不是只看单一测试类型
  - 适合支撑 `测试/QA` 视角模板和编码类任务的集成测试要求
  - 有助于把“验证策略”从泛泛而谈变成结构化内容
- 不直接照搬原因：
  - 该仓库偏 JavaScript 教学/workshop 场景
  - 我们需要抽象为语言无关、任务无关的验证模板
- 计划落位位置：
  - `测试/QA` 视角模板
  - 集成测试规范
  - 写计划中的验证策略章节

### 9. kubernetes/enhancements

- 链接：https://github.com/kubernetes/enhancements
- 借鉴对象类型：特性生命周期跟踪与发布前检查
- 当前可见借鉴点：
  - 复杂特性适合通过阶段化检查项跟踪，避免遗漏关键门禁
  - 检查内容可以跨设计、实现、测试、发布多个环节，而不是只看代码是否完成
  - 适合启发 `发布就绪检查` 和标准流程中阶段门禁的设计方式
- 不直接照搬原因：
  - Kubernetes 的增强项流程面向大型社区治理，粒度和角色分工都更重
  - 我们需要压缩成团队内部可执行的 skill 检查模板
- 计划落位位置：
  - `发布就绪检查` 顶层独立检查类 skill
  - 规范与约束中的阶段门禁设计
  - 标准流程的状态跟踪思路

### 10. Atlassian PRD / 产品需求模板

- 链接：https://www.atlassian.com/agile/product-management/requirements
- 借鉴对象类型：产品需求、范围、成功标准
- 当前可见借鉴点：
  - PRD 应明确目标、背景、用户、范围、假设、约束和验收。
  - 需求不应只写功能点，还要写不做什么和如何判断成功。
  - 产品和研发应共享一个可追踪的需求基线。
- 不直接照搬原因：
  - Atlassian 模板偏产品协作，不包含我们所需的技术门禁、验证、回滚和 skill 路由。
- 计划落位位置：
  - `PO/业务` 视角模板
  - `需求方案记录.md` 的业务目标、范围、验收和非目标字段

### 11. RFC / ADR 风格设计评审

- 链接：https://github.com/rust-lang/rfcs
- 借鉴对象类型：方案提案、动机、缺点、替代方案、未解决问题
- 当前可见借鉴点：
  - 设计方案必须说明动机、详细设计、缺点、替代方案和未解决问题。
  - 未解决问题不能伪装成已确认结论。
  - 方案评审应记录为什么不选择其他路径。
- 不直接照搬原因：
  - RFC 流程适合语言/平台治理，团队开发任务需要更轻量的阶段产物。
- 计划落位位置：
  - `研发设计` 视角模板
  - `需求方案记录.md` 的方案对比、风险和待确认项

### 12. Zalando RESTful API Guidelines

- 链接：https://opensource.zalando.com/restful-api-guidelines/
- 借鉴对象类型：API 一致性、兼容、错误、分页、过滤、安全
- 当前可见借鉴点：
  - API 设计应明确资源、状态码、错误模型、兼容策略、分页过滤和安全。
  - 规范需要以 MUST/SHOULD/MAY 形式区分强制性。
  - 破坏性变更需要版本或迁移策略。
- 不直接照搬原因：
  - REST 规范不覆盖所有 RPC、事件、内部模块和非 HTTP 接口。
- 计划落位位置：
  - `接口/数据` 视角模板
  - 接口契约、错误语义、兼容策略和契约验证

### 13. OpenAPI Specification

- 链接：https://github.com/OAI/OpenAPI-Specification
- 借鉴对象类型：接口契约可机器读取、请求响应 schema、示例和错误模型
- 当前可见借鉴点：
  - 接口变更应能落到结构化契约、字段 schema、示例和响应。
  - 契约文档应支持测试、mock 和联调。
- 不直接照搬原因：
  - 我们不要求每个任务都生成 OpenAPI 文件，但要求接口语义可验证。
- 计划落位位置：
  - `接口/数据` 视角模板
  - `全栈协同` 的契约确认清单

### 14. The A11Y Project Checklist

- 链接：https://www.a11yproject.com/checklist/
- 借鉴对象类型：前端可访问性检查
- 当前可见借鉴点：
  - 前端设计必须覆盖键盘、语义、标签、颜色对比、焦点、错误提示。
  - 可访问性不是收尾装饰，应进入设计和验收标准。
- 不直接照搬原因：
  - 原清单面向 Web 通用可访问性，我们需要压缩成前端视角门禁。
- 计划落位位置：
  - `前端` 视角模板
  - 前端验收和测试检查项

### 15. web.dev / Core Web Vitals

- 链接：https://web.dev/vitals/
- 借鉴对象类型：前端性能与用户体验指标
- 当前可见借鉴点：
  - 前端性能需要用 LCP、INP、CLS 等用户体验指标表达。
  - 性能风险需要在方案阶段明确，而不是上线后再观察。
- 不直接照搬原因：
  - 指标体系偏 Web 性能，不覆盖全部业务体验和后端链路。
- 计划落位位置：
  - `前端` 视角模板
  - 发布前验证与观测

### 16. Martin Fowler Test Pyramid

- 链接：https://martinfowler.com/articles/practical-test-pyramid.html
- 借鉴对象类型：测试分层、测试组合和反馈速度
- 当前可见借鉴点：
  - 测试策略应分层，单元、集成、端到端各自承担不同风险。
  - 不能用单一 happy path 证明完整正确。
- 不直接照搬原因：
  - 测试金字塔是通用原则，我们需要转化为编码类 gate 和验收证据要求。
- 计划落位位置：
  - `测试/QA` 视角模板
  - `integration-testing` 与 `verification` 约束

### 17. Google SRE Production Readiness Review

- 链接：https://sre.google/sre-book/production-readiness/
- 借鉴对象类型：生产就绪、可观测性、容量、依赖、故障处理
- 当前可见借鉴点：
  - 发布/上线前应检查依赖、容量、告警、SLO、故障处理和回滚。
  - 运维风险需要前置到方案和执行计划。
- 不直接照搬原因：
  - SRE PRR 面向服务生产化，我们需要适配成运维变更和发布检查场景包。
- 计划落位位置：
  - `运维变更` 场景包
  - `发布就绪检查` 顶层独立检查类 skill
  - `risk-rollback` 和 `verification` 约束

### 18. 缺陷与事故分析（通用实践归纳）

- 链接（示例，非唯一标准）：[SRE postmortem culture](https://sre.google/sre-book/postmortem-culture/)（讨论事后复盘与持续改进）；根因类方法在工业界有多种命名，本仓不绑定单一术语。
- 借鉴对象类型：缺陷/事故分析的结构化要素
- 当前可见借鉴点：
  - **时间线、影响面、发现路径** 有助于写清 `defect` 的 Phase 1。
  - **假设可证伪、先证据后结论** 与系统化调试一致，避免「症状式补丁」。
  - **防再发** 可落到回归用例与验证计划，与 Phase 2 / 执行计划衔接。
- 不直接照搬原因：
  - 完整「事故复盘」模板过重，不适合所有 bug；小缺陷需轻量记录。
  - 本仓以 `sangfor-brainstorming/references/defect-analysis-lenses.md` 为**执行真源**，本条目为外向背景。
- 计划落位位置：
  - `defect` 的 Phase 1 与 `sangfor-systematic-debugging` 分工（见 `defect-analysis-lenses.md` 内说明）
  - `两阶段设计稿` 落地映射行

### 19. x-central/front-workspace（v0 迁移参考）

- 链接：git@itgitlab.sangfor.com:x-central/front-workspace.git
- 借鉴对象类型：v0 到当前技能体系的迁移思路（brainstorming / planning / coding 的辅助增强）
- 当前可见借鉴点：
  - 在不改动主链路门禁前提下，为各阶段补充“更快收敛 + 更强证据”的轻量辅助模板。
  - 强调每个阶段都要有可验证输出（决策依据、执行证据、回退路径），避免只给抽象建议。
  - 保留“推荐而非强制”的辅助层，允许按任务复杂度裁剪，而不是一比一照搬历史模板。
- 不直接照搬原因：
  - `front-workspace` 的历史模式面向当时上下文，不能直接等同本仓 SOP 的当前门禁。
  - 本仓已有固定主链路（`design.md` / `plan.md` / 执行与验证闭环），必须保持稳定优先级。
  - 不同任务的复杂度和风险差异很大，强行统一模板会降低执行质量。
- 计划落位位置：
  - 附属包：`sangfor-v0-supplemental-kit`（按需动态加载）
  - `sangfor-brainstorming` 的 Optional V0 Supplemental Lens（仅保留触发与加载规则）
  - `sangfor-writing-plans` 的 Optional V0 Plan Enhancer（仅保留触发与加载规则）
  - `sangfor-executing-plans` / `sangfor-subagent-driven-development` 的 Optional V0 Coding Loop（仅保留触发与加载规则）

### 20. garrytan/gstack（多视角 plan review）

- 链接：https://github.com/garrytan/gstack
- 借鉴对象类型：Claude Code slash-command 工作流；与本仓对齐取用 **`/plan-ceo-review`、`/plan-eng-review`、`/plan-design-review`、`/plan-devex-review`** 所体现的 **多角色审视**（MIT）。
- 当前可见借鉴点：
  - CEO：**四模式**（SCOPE EXPANSION / SELECTIVE EXPANSION / HOLD SCOPE / SCOPE REDUCTION）与 **Prime Directives**（零静默失败、命名错误、可观测性等）。
  - Eng：**Step 0 Scope Challenge**（复用现有实现、最小改动、复杂度嗅觉、发行管线等）及分段 architecture / quality / tests / performance 审视。
  - Design：**七遍 0–10**（信息架构、交互状态、情感弧线、AI slop 风险、设计系统、a11y、未决设计决策等）。
  - DevEx：**三模式**（DX EXPANSION / POLISH / TRIAGE）与多 Pass（getting started、API/CLI/SDK、错误与调试、文档、迁移、环境工具链等）。
- 不直接照搬原因：
  - 上游绑定 **Claude Code + 该项目安装路径与交互工具**（如 `AskUserQuestion`、`~/.claude/skills/<vendor-bundle>` preamble）；本仓 skills 需保持 **IDE/平台中立**，故仅吸收 **Markdown 视角与检查清单语义**。
  - **Skills 层不写作者/项目品牌名**（避免模型联想跑偏）；**完整仓库名、URL、许可证、版本锚点仅以本条台账为准**；skills **内不出现**本清单文件名或 **台账 ID（含 20）** 的交叉引用 — 多视角审查语义以 **`plan-review-perspectives-hub.md`** 为执行真源。
  - Sangfor **主链路门禁**（`design.md` / `plan.md` / TDD / verification）优先级不变。
- 计划落位位置：
  - 枢纽：`.claude/skills/sangfor-writing-skills/references/plan-review-perspectives-hub.md`（**Mandatory by work type**：`feature` / `defect` / `other`）
  - **`plan.md` 内嵌** `## Multi-perspective checklist (mandatory)`（模板见 `sangfor-writing-plans/SKILL.md`）
  - 执行入口 **`sangfor-executing-plans` / `sangfor-subagent-driven-development`**：缺清单、未逐项实质填写、出现 **`N/A`/空白/弃权** 则退回补计划（见枢纽 **No skips**）
  - 各 skill：`references/plan-review-perspectives.md` + `SKILL.md` 内 **Multi-perspective plan review** 段落（**不**向模型暴露本条目 ID 或上游仓库名）

### 21. Spec-Driven Development（SDD）— 设计稿内规范与门禁

- **链接（多源，台账分行）**
  - **ID 21** [github/spec-kit](https://github.com/github/spec-kit) — Spec-Driven Development 工具包与社区实践（高影响力参考）。
  - **ID 22** [gotalab/cc-sdd](https://github.com/gotalab/cc-sdd) — 多 Agent 的 SDD 脚手架（requirements → design → tasks 与 steering）。
  - **ID 23** [zhu1090093659/spec_driven_develop](https://github.com/zhu1090093659/spec_driven_develop) — 单文件跨平台 `SKILL.md` 式文档化工作流。
  - **ID 24** [alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills) 内 **`engineering/spec-driven-workflow`** — 先规范后代码、RFC 2119、验收与契约章节结构的 skill 示例（版本锚点为仓库 **ID 24** commit；读文件时请用该 commit 检出子路径）。
- **借鉴对象类型**：规范先行、设计可验收、计划可追溯；与本仓既有 **`design.md` + `plan.md`** 单链路对齐。
- **当前可见借鉴点**：
  - 在**同一** `design.md` 内增加 **`## Specification (SDD)`**（Scope In/Out、REQ 编号、RFC 2119、AC 与 MUST 可追溯、边界与假设、NFR 与接口契约按适用性）。
  - **自检 + 人工门禁**：`sangfor-brainstorming/references/sdd-design-checklist.md`；**`plan.md`** 头 **`SDD gate:`** 行（见 **`sangfor-writing-plans`**）。
  - 主链路仍为 **`use-sangfor-sop`** → brainstorming → writing-plans → TDD → 执行；**不**引入第二套官方产物名或并行「仅 SDD」路线。
- **不直接照搬原因**：
  - 上游 **spec-kit / cc-sdd** 含 CLI、slash 命令或仓库模板，本仓以 **skills + 落盘约定** 为执行真源，不捆绑其安装方式。
  - **单文件 SKILL** 与本仓 **Phase 1 + SDD + Phase 2** 合并策略不同，仅吸收章节与严格度思想。
- **计划落位位置（执行真源）**：
  - **枢纽 / 自检**：`.claude/skills/sangfor-brainstorming/references/sdd-design-checklist.md`
  - **骨架**：`sangfor-brainstorming/references/artifact-model.md`（**Document skeleton**）
  - **流程**：`sangfor-brainstorming/SKILL.md`（清单步骤 6–9）、`sangfor-writing-plans/SKILL.md`（前提与 **`SDD gate:`**）、`use-sangfor-sop/SKILL.md`、`sangfor-executing-plans/SKILL.md`、`sangfor-subagent-driven-development/SKILL.md`
- **Skills 层约束（相对本条与台账表）**：skills **不出现**上游仓库名、第三方项目品牌，以及 **`SKILL-REFERENCES.md` 台账 ID（含 20–24）** 的交叉引用；SDD 与多视角审查的外部来源与版本锚点**仅以本清单为准**，执行语义分别以 **`sdd-design-checklist.md`** / **`plan-review-perspectives-hub.md`** 及 artifact-model 为真源。

## 后续候选来源

- 高质量测试策略 / 集成测试实践
- 高质量代码评审检查清单
- 高质量配置与运维变更检查清单
- 高质量需求分析 / PRD / RFC 模板
- 高质量前后端协同与接口契约模板
- 高质量发布就绪检查模板
