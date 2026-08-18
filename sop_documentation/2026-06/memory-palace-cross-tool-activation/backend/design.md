# Memory Palace Cross-Tool Activation
**Work type:** `feature`
**Document language:** `zh-CN`
**Date:** 2026-06-15
**Path context:** `sop_documentation` / `2026-06` / `memory-palace-cross-tool-activation` / `backend`

**Dialogue:** `collapsed`
**Rationale:** 用户已明确目标是“在保证效果的情况下，减少脚本，避免兼容性问题，然后让记忆宫殿在所有已适配的AI工具下生效”，并补充“如果效果差异大，收益高，允许增加脚本”。前置审查已确认现状：hook 注入生效，但 Memory Palace LTM/STM 未进入日常 L0 recall 闭环；随后推荐并说明了单脚本增强方案。
**Residual assumptions / open questions:**
- 默认已适配工具范围为当前 `hooks/manifest.json` 中的 Cursor、Claude、Codex、Gemini、Copilot。
- “减少脚本”解释为默认不恢复 PreToolUse/PostToolUse/Stop/SubagentStart 等多事件门禁脚本，并尽量复用现有 `sangfor-sop-session-start` bash/PowerShell 脚本；若验证显示效果差异大且收益明确，可增加脚本，但必须记录收益证据和兼容风险。

## Phase 1 — Analysis

当前仓库已经把 hook 体系瘦身为默认 `SessionStart`，Codex 额外有 `UserPromptSubmit` re-entry 提醒。这个方向降低了平台兼容风险，但 Memory Palace 只存在于规则和本地文件系统中：模型会看到“必须使用 `sangfor-memory`”的文字，却不会自动获得 `~/.sangfor-sop/memory/` 的 L0 导航信息。因此实际效果停在“知道有制度”，没有稳定做到“看到可用记忆”。

目标不是恢复重型门禁，而是在保持少脚本的同时，让已适配工具在会话入口获得足够的 Memory Palace L0 信息。L0 信息应只包含索引级内容：palace map、active index rows、少量运行状态提示。它不应加载所有 entries，也不应读取 STM 作为跨会话记忆。完整 L1/L2 仍由 `sangfor-memory` skill 在任务相关时按 progressive recall 打开。

### Approaches considered

1. **单脚本增强 L0 注入（默认采用）**：在现有 bash/PowerShell `sangfor-sop-session-start` 中拼接 Memory L0 摘要。优点是脚本数量不增加、事件集不增加、所有 hook 型工具共享路径；缺点是 cycle close 仍依赖模型执行。
2. **新增 memory 专用脚本（条件采用）**：如果单脚本实现导致可维护性差、跨平台差异过大，或无法可靠覆盖缺失 store / bounded output / UserPromptSubmit 差异，则可以增加一个小型 memory L0 builder 脚本或共享库。采用条件是效果或维护收益明显高于脚本数量增加带来的兼容风险。
3. **恢复完整门禁体系（不采用，除非另行设计）**：约束最强，但会重新引入运行时状态文件、事件兼容和信任配置问题。

## Specification (SDD)

### Scope

**In scope:**
- 在现有 SessionStart 注入路径中增加 Memory Palace L0 摘要。
- 覆盖 manifest 中已适配的 Cursor、Claude、Codex、Gemini、Copilot。
- 保持默认 hook 事件集 slim：Cursor/Claude/Gemini 使用 SessionStart，Codex 使用 SessionStart + UserPromptSubmit，Copilot 使用 instructions 文件。
- 更新文档说明 Memory L0 的作用、边界和验证方式。
- 增加可在本机运行的轻量验证，证明 bash/PowerShell 输出包含预期 L0 块且缺失 memory store 时优雅降级。

**Out of scope:**
- 引入外部记忆服务、向量数据库或 MCP memory backend。
- 自动提升 STM 到 LTM。
- 读取所有 `entries/*.md` 作为默认上下文。
- 恢复 PreToolUse/PostToolUse/Stop/SubagentStart 默认 hook。

### Requirements

- **REQ-001:** SessionStart 注入 MUST 包含一个 bounded `Memory Palace L0` 块，当 `~/.sangfor-sop/memory/` 存在时展示 active L0 索引入口。
- **REQ-002:** L0 块 MUST NOT 默认读取完整 L2 entry 内容，必须只使用 `palace-map.md`、`memory-index.md` 的 active 行和少量状态说明。
- **REQ-003:** 缺失 `~/.sangfor-sop/memory/`、`palace-map.md` 或 `memory-index.md` 时，hook MUST 成功输出上下文，并给出 scaffold/skip 提示，不得失败中断会话。
- **REQ-004:** 实现 MUST 复用现有 bash 和 PowerShell SessionStart 脚本，不新增默认 hook 事件，不新增 Python、jq、node 等运行时依赖。
- **REQ-005:** Cursor、Claude、Codex、Gemini MUST 通过同一 SessionStart 逻辑获得 Memory L0；Codex UserPromptSubmit SHOULD 保持短提醒，但可包含 re-entry 场景下的 L0 提示。
- **REQ-006:** Copilot MUST 通过 instructions 文件获得等效操作指令，因为其 command `sessionStart` 不处理 hook stdout。
- **REQ-007:** 文档 MUST 明确 L0/L1/L2 边界和“STM 不作为默认跨会话 recall”的规则。
- **REQ-008:** 验证 MUST 覆盖 bash 和 PowerShell 入口在有 store、无 store 两类场景下的输出行为。
- **REQ-009:** 如果实现新增脚本，MUST 在 `plan.md` 和最终总结中记录新增脚本的收益证据、兼容风险、以及为什么单脚本方案不足。

### Acceptance criteria

- **AC-001 (REQ-001, REQ-002):** 运行 bash SessionStart hook 时，输出 JSON 中包含 `Memory Palace L0`，包含 active index 行，且不包含完整 entry 正文标题以外的大段 L2 内容。
- **AC-002 (REQ-001, REQ-002):** 运行 PowerShell SessionStart hook 时，输出 JSON 中包含同等 `Memory Palace L0` 信息。
- **AC-003 (REQ-003):** 临时空 HOME 或缺失 memory 文件时，bash/PowerShell hook 仍退出 0，并输出缺失 scaffold 的提示。
- **AC-004 (REQ-004):** `hooks/manifest.json` 默认事件数量不增加，`hookScripts` 不增加 memory 专用脚本。
- **AC-005 (REQ-005):** manifest 中 Cursor、Claude、Codex、Gemini 的 SessionStart 仍指向 `sangfor-sop-session-start`。
- **AC-006 (REQ-006):** Copilot instructions 明确要求执行 Memory Palace L0 recall，并说明 sessionStart hook stdout 不可用。
- **AC-007 (REQ-007):** `hooks/README.md` 或 skill references 明确记录 Memory L0 注入范围和边界。
- **AC-008 (REQ-008):** 验证命令在本地通过，并记录在 `plan.md` 或最终总结中。
- **AC-009 (REQ-009):** 若新增脚本，存在明确证据说明其提升效果或维护性；若未新增脚本，验证证明单脚本路径已满足 REQ-001 到 REQ-008。

### Non-functional requirements

- **Compatibility:** POSIX 路径继续只依赖 bash + awk/sed/grep/coreutils；Windows 路径继续只依赖 PowerShell 5.1。
- **Bounded context:** Memory L0 块应限制输出行数，避免把本地记忆库整体塞进上下文。
- **Local-only privacy:** 不提交 `~/.sangfor-sop/memory/` 原始数据，不把用户本地 memory store 写进仓库。
- **Fail-open:** memory 读取失败只影响 Memory L0 提示，不影响 SOP 基础注入。

### Edge cases, constraints, assumptions

- `memory-index.md` 可能只有表头或没有 active 行；此时输出“no active rows”提示。
- local store 可能包含非 ASCII 用户名或 owner 字段；hook 必须保持 UTF-8 输出。
- Copilot 不能依赖 command hook stdout，所以只能通过 instructions 和 skill 自律路径达成等效生效。
- Codex UserPromptSubmit 不应输出完整 `use-sangfor-sop`，避免每条消息上下文膨胀。

## Phase 2 — Technical approach

### Components

- **Memory L0 builder (bash path):** 默认在 `hooks/sangfor-sop-session-start` 中新增函数，读取 `${HOME}/.sangfor-sop/memory/palace-map.md` 和 `memory-index.md`，输出 markdown 块。若 inline 逻辑明显破坏可维护性，可改为一个 bash 共享 helper，但不得引入新默认 hook 事件。
- **Memory L0 builder (PowerShell path):** 默认在 `hooks/sangfor-sop-session-start.ps1` 中实现同等逻辑。若 Windows 复用收益明显，可新增 PowerShell helper，但必须保持 PowerShell 5.1 兼容。
- **Context composition:** SessionStart 的完整 SOP context 在 todo gate 之后插入 Memory L0；Codex UserPromptSubmit 的短提醒包含“re-run Memory L0 when task may use habits/prior fixes”的短块。
- **Copilot instructions:** 更新 `hooks/copilot-sangfor-sop-entry.instructions.md`，把 Memory L0 recall 加入启动/重入步骤。
- **Docs:** 更新 `hooks/README.md` 说明默认 hook 仍 slim，但 SessionStart 会附带 bounded Memory L0。
- **Verification:** 用临时 HOME 或临时 `.sangfor-sop` store 测试 bash/PowerShell 输出，避免污染真实本地记忆。

### Interfaces and contracts

- Hook command interface 不变：
  - `sangfor-sop-session-start <platform> [HookEvent]`
  - `sangfor-sop-session-start.ps1 <platform> [HookEvent]`
- Manifest default event contract 不变：
  - Cursor/Claude/Gemini: SessionStart
  - Codex: SessionStart + UserPromptSubmit
  - Copilot: instructions file
- Memory store contract 来自 `sangfor-memory`：
  - LTM: `~/.sangfor-sop/memory/`
  - STM: `~/.sangfor-sop/runtime-memory/`
  - 默认 recall 只从 L0 `palace-map.md` + `memory-index.md` 开始。

### Testing strategy

- Bash smoke: 使用临时 HOME 构造 active index，运行 hook，检查 `Memory Palace L0`、active 行、JSON 输出。
- Bash missing-store: 使用空 HOME，检查退出 0 和 scaffold 提示。
- PowerShell smoke: 若本机可用 `pwsh` 或 `powershell`，执行同等检查；不可用时记录跳过原因。
- Manifest invariant: 检查默认事件和 `hookScripts` 未新增 memory 专用脚本。
- Documentation grep: 检查 README 和 Copilot instructions 包含 Memory L0 边界说明。

## Decisions

- 默认采用单脚本增强，不增加 memory 专用 hook 脚本；如果验证中发现效果差异大且收益高，允许增加小型 helper 脚本，但不增加默认 hook 事件。
- L0 只注入 active index 和 map 摘要，不默认打开 L2 entries。
- Copilot 使用 instructions 达成等效行为，不伪装为 hook stdout 生效。
- 缺失 memory store 时 fail-open，并提示 scaffold，而不是阻塞会话。

## Open questions

- 暂无阻塞问题；实现阶段如发现某平台 hook JSON 字段不一致，以现有 manifest 和已运行工具行为为准。
