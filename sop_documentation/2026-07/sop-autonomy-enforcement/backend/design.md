# SOP 自主推进与可验证门禁

**Work type:** `other`
**Document language:** `zh-CN`
**Date:** 2026-07-28
**Path context:** `sop_documentation / 2026-07 / sop-autonomy-enforcement / backend`
**Dialogue:** `collapsed`
**Rationale:** 用户已明确要求把先前发现的完整性、token 与自主性问题转为改进并推送；仓库现有规则明确“仅推送选择保留人工授权”。
**Residual assumptions / open questions:** 无。
**Design confirmation:** `self-reviewed — no human decision items`

## Phase 1 — Analysis

当前 SOP 已用 auto-execute、连续执行和 closeout menu 表达“默认自主”，但这套约束分散在规划、执行、hook 和收尾文件中；re-entry 未携带 entry revision 与完整收尾提醒；main/master 的规则会把未指定分支变成不必要的人为暂停；Visual Companion 也会制造与交付无关的等待。更根本的是 hook 未受信任时会被跳过，现行 SessionStart/UserPromptSubmit 只是提示，生命周期和 receipt 也只是 Markdown/待办约定；静态测试主要断言片段存在，尚未把“仅白名单原因可暂停、其余必须推进至可推送”作为可执行状态机契约。

### Product approaches

1. 继续增加散落的提醒语：改动小，但规则漂移和漏执行风险不变。
2. 只定义自主性契约：可减少等待，但不能拒绝违规工具动作。
3. 定义单一 policy manifest，生成入口提示；以机器可读 state/receipt 与本地 Git 门禁验证关键动作，并让 hook、执行/收尾规则和行为测试共同引用：推荐；可在不扩大 push 权限的前提下稳定推进路径。

## Specification (SDD)

### Scope

**In scope:** SOP entry/re-entry、计划/执行/收尾规则、canonical policy manifest 及生成器、机器可读 state/receipt、本地 Git 门禁、跨平台提示入口与 shell 行为测试。
**Out of scope:** 自动推送、自动 PR、自动部署、改变用户的外部授权边界，或为所有 Agent 提供不可绕过的云端 runtime service。

### Requirements

- **REQ-001:** 对已获计划执行授权的周期，SOP MUST 自主连续完成设计、计划、实现、task review、full verification、local commit 和收尾收据，直至 `push-ready`；不得在普通任务、review、验证或提交边界索要“继续”。
- **REQ-002:** 仅以下原因 MAY 暂停：用户明确的 checkpoint/cancel、会改变结果的未决决定、缺失的权限/凭证或未授权外部副作用、经有限自修仍无法恢复的环境阻塞、以及未获 push 授权的 closeout 选择。
- **REQ-003:** 在 `main`/`master` 时，未被用户禁止时 MUST 创建 `dev_` 前缀工作分支并继续；分支创建不得成为一般性人工决策。直接修改主分支仍需明确授权。
- **REQ-004:** Visual Companion 只有在用户明确请求视觉输出、或视觉取舍会改变范围/验收时才 MAY 阻塞；其他场景 MUST 继续文本设计。
- **REQ-005:** `UserPromptSubmit` 的 re-entry MUST 含 entry revision 与自主推进/暂停边界，并与 SessionStart 的收尾约束保持一致。
- **REQ-006:** 回归测试 MUST 验证自主性契约、分支与视觉暂停边界、re-entry 的 revision/closeout 信息，以及既有 token 上限；删除任一关键约束时测试失败。
- **REQ-007:** 一个 machine-readable `sop-state.json` MUST 记录 policy revision、当前 Git tree、生命周期、Todo snapshot、full-verify receipt 与 closeout authorization；任何受控写入或 Git 状态变化 MUST 使不再匹配的 receipt 失效。
- **REQ-008:** 本地受控 Git 门禁 MUST 拒绝没有有效 state/receipt 的 commit、push 和 PR 准备动作；push 还 MUST 要求当前周期的 explicit closeout authorization。门禁失败 MUST 给出可恢复的原因。
- **REQ-009:** SessionStart、UserPromptSubmit 与静态断言 MUST 从一个 canonical policy source 生成或校验；人工复制的关键策略文本不得成为漂移源。
- **REQ-010:** 行为测试 MUST 以临时 Git 仓库模拟缺 Todo、focused-only verification、无 push authorization、Git tree 失配和压缩恢复，并断言受控门禁拒绝或状态机返回下一 gate。

### Acceptance criteria

- **AC-001:** 规划和执行文档都将推送前的连续自主推进定义为默认，且只列出有限暂停白名单。
- **AC-002:** 执行规则明确默认创建 `dev_` 工作分支，保留主分支直接修改和 push 的显式授权边界。
- **AC-003:** brainstorming 不再因一般“视觉问题”单独等待；仍在影响范围/验收的视觉取舍处要求决策。
- **AC-004:** SessionStart 与 UserPromptSubmit 输出均包含可识别 revision；re-entry 包含 closeout 必要 gate。
- **AC-005:** 新增 shell 场景测试和既有完整回归均通过，且 hook 输出保持既有 byte 限制。
- **AC-006:** state 工具能写入、读取并验证 tree/revision/receipt；候选状态改变后验证失败。
- **AC-007:** 临时 Git 仓库中，pre-commit/pre-push 门禁分别拒绝缺失或失效 state，且在完整 receipt + explicit push authorization 时放行。
- **AC-008:** 由 manifest 生成的 hook 输出和 committed 入口文件通过一致性检查。

### Non-functional requirements

新增提示必须保持短小，并把细节保留在按需加载的规则文件；不得使 SessionStart 超过 4,000 bytes 或 UserPromptSubmit 超过 1,600 bytes。state 文件不得包含凭证或用户数据；门禁必须对缺少 state fail closed，但安装本身保持显式和可卸载。

### Edge cases / assumptions

“可推送”表示本地 commit、有效 full-verify receipt、收尾 receipt 与部署清单信息已准备；它不表示已经 push。开发者可在用户已明确禁止建分支、工作树不安全或分支名冲突且无法安全解决时按 REQ-002 暂停。受控 Git 门禁覆盖安装它的仓库，不宣称能阻止用户绕过本地 hook；CI 可在后续作为远端强制层。

## Phase 2 — Technical approach

### Technical approaches

1. 单独修改执行技能：无法约束重进与视觉入口。
2. 使用散落的 state 检查：能阻止一部分行为，但不能防止策略漂移。
3. 在核心规则中增加简短自主性契约，以 canonical manifest 生成入口摘要；用无依赖 shell state/guard 工具和临时仓库测试锁住关键 Git 动作：推荐。

### Architecture

`tools/sop-policy.json` 是 revision、入口摘要与 gate 名称的唯一策略源；`tools/render-sop-hooks.sh` 生成 bash/PowerShell hook 的文本片段并可执行 drift check。`tools/sop-state.sh` 把 state/receipt 写入 `.sangfor-sop/sop-state.json`，并按 revision/Git tree/Todo/verification/closeout 字段验证。`hooks/sangfor-sop-git-gate` 作为 pre-commit/pre-push 共用检查器；安装脚本提供显式可选安装。`sangfor-writing-plans` 负责在授权后启动；`sangfor-executing-plans` 负责连续推进、分支默认与 stop 白名单；`sangfor-finishing-a-development-branch` 负责把自主推进止于 push choice；`sangfor-brainstorming` 移除非决策性等待。`scripts/test-sop-autonomy.sh` 和 `scripts/test-sop-state-gate.sh` 以临时 Git 仓库验证行为。

### Interfaces and contracts

不改变产品 API。工具接口为 `sop-state.sh init|advance|verify|authorize-push` 和 `sangfor-sop-git-gate pre-commit|pre-push`；对用户可见的外部行为仍是：执行自动到本地可推送，随后显示三选一；只有选中 push 才能执行网络推送。

## Decisions

- 采用标准编排与 inline：所有改动相互耦合，拆分代理不能降低风险。
- `codegraph-fallback: 当前会话未提供 CodeGraph MCP；改动对象为 SOP 文本和 shell tests，已用定向检索确认调用面。`
- 用本地 Git hooks 实现可部署的 action-level 防线；不把它误述为所有 IDE 编辑的不可绕过拦截，远端 CI 强制门禁留作后续基础设施工作。

## Open questions

无。
