# 研发规则与技能（Sangfor SOP）

本仓库是团队统一的 SOP 与技能源，包含：

- `.claude/skills/`：SOP 主链路与专项技能
- `scripts/`：多终端安装与卸载脚本（Bash / PowerShell / CMD）
- `hooks/`：会话启动注入脚本与合并工具

快速说明可先看：[`一纸禅.md`](一纸禅.md)。

## 安装

### Bash（macOS/Linux）

```bash
bash scripts/bash/sangfor-sop.sh
bash scripts/bash/sangfor-sop.sh install cursor
bash scripts/bash/sangfor-sop.sh install claude
bash scripts/bash/sangfor-sop.sh install codex
bash scripts/bash/sangfor-sop.sh uninstall cursor
bash scripts/bash/sangfor-sop.sh --lang zh
```

### PowerShell（Windows）

```powershell
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1 install cursor
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1 uninstall codex
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1 --lang en
```

### CMD（Windows）

```cmd
scripts\cmd\sangfor-sop.cmd
scripts\cmd\sangfor-sop.cmd install cursor
scripts\cmd\sangfor-sop.cmd uninstall claude
```

### 安装结果

- `install` / `uninstall` 不带工具参数时进入交互选择。
- 支持工具参数：`cursor`、`claude`、`codex`、`all`。
- 支持语言参数：`--lang zh|en`。
- 安装目录：`<工具用户目录>/skills/sangfor-sop` 指向本仓库 `.claude/skills`。
- Cursor 仅安装 **User Rule** + skills（无 SessionStart hook）；Claude / Codex 安装轻量 `SessionStart` + `UserPromptSubmit` hook；Gemini 安装 `SessionStart` hook，并合并到用户配置（mac/Linux：bash + awk；Windows：PowerShell）。
- Codex hook 安装后还需在 Codex 中运行 `/hooks`，review 并 trust 新的 Sangfor hook；未 trust 前 Codex 会跳过这些非托管 hooks。
- Copilot 安装 `instructions` 入口并清理历史 hook 脚本（见 `hooks/README.md`）。

## 使用入口

统一入口技能：`/use-sangfor-sop`。  
入口策略摘要见：`.claude/skills/use-sangfor-sop/references/sop-priority.md`。

### CodeGraph（可选）

SOP 会话开始时会检测当前所用 Agent（**cursor / claude / codex / gemini / copilot**）的 MCP 是否已注册 [CodeGraph](https://github.com/colbymchenry/codegraph)。未配置时提示安装；也可本会话跳过并记录 `codegraph-skip:`（见门控与平台路径文档）。索引可用后按 SOP 阶段分次使用（非仅入口探一次）。

- 安装技能：`.claude/skills/sangfor-codegraph-setup/SKILL.md`
- 门控：`.claude/skills/use-sangfor-sop/references/codegraph-optional-gate.md`
- 分阶段使用：`.claude/skills/use-sangfor-sop/references/codegraph-usage-by-phase.md`
- 各平台 MCP 路径：`.claude/skills/use-sangfor-sop/references/codegraph-mcp-by-platform.md`

常用触发示例：

```text
/use-sangfor-sop

任务：在订单服务新增批量导出能力。
（任务类型与范围默认由 skill 自动识别，按需补充）
```

## 主链路（当前版本）

1. `use-sangfor-sop`：入口与路径确认
2. `sangfor-brainstorming`：设计收敛并产出 `design.md`
3. `sangfor-writing-plans`：编写可执行 `plan.md`
4. `sangfor-test-driven-development`：实现前测试先行
5. `sangfor-executing-plans` 或 `sangfor-subagent-driven-development`：执行计划并回写勾选
6. `sangfor-requesting-code-review` / `sangfor-receiving-code-review`：评审闭环（GitLab MR: `gitlab-mr-walkthrough.md`; 报告: `code-reviewer.md` full; 语言: `review-locale.md`）
7. `sangfor-finishing-a-development-branch` + `sangfor-verification-before-completion`：分支收尾与完成前验证

```text
use-sangfor-sop
  -> sangfor-brainstorming
  -> sangfor-writing-plans
  -> sangfor-test-driven-development
  -> sangfor-executing-plans / sangfor-subagent-driven-development
  -> code review
  -> finishing + verification
```

## 产物约定

- 设计与计划统一落盘路径：`{doc_root}/{iteration}/{requirement}/{frontend|backend}/`
- 设计文档：`design.md`（含 **Phase 1**、`Specification (SDD)`、**Phase 2**；自检见 `.claude/skills/sangfor-brainstorming/references/sdd-design-checklist.md`）
- 实施计划：`plan.md`（须含 **`SDD gate:`** 行，见 `sangfor-writing-plans` 模板）
- 工作类型：`feature` / `defect` / `other`（定义见 `sangfor-brainstorming/references/work-types.md`）

## 参考与台账

- 外部借鉴与版本台账：`SKILL-REFERENCES.md`
- 本仓执行真源：`.claude/skills/` 及各技能 `references/`

**维护人：** 邹汶达 43913  
**更新：** 2026-06-04
