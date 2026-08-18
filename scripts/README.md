# Scripts

统一安装/卸载入口（私仓推荐）：

## Bash (macOS/Linux)

```bash
bash scripts/bash/sangfor-sop.sh
bash scripts/bash/sangfor-sop.sh install cursor
bash scripts/bash/sangfor-sop.sh uninstall claude
bash scripts/bash/sangfor-sop.sh --lang zh
```

## PowerShell (Windows)

```powershell
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1 install cursor
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1 uninstall claude
powershell -ExecutionPolicy Bypass -File scripts/powershell/sangfor-sop.ps1 --lang en
```

## CMD (Windows)

```cmd
scripts\cmd\sangfor-sop.cmd
scripts\cmd\sangfor-sop.cmd install cursor
scripts\cmd\sangfor-sop.cmd uninstall codex
```

说明：
- `install` / `uninstall` 不带工具参数时，会进入交互选择。
- 工具参数支持：`cursor`、`claude`、`codex`、`gemini`、`copilot`、`all`。
- 语言默认按系统自动识别；可用 `--lang zh|en` 强制覆盖。
- 安装目标均为：`<工具用户目录>/skills/sangfor-sop -> <仓库>/.claude/skills`。
- **安装入口：** macOS/Linux → `scripts/bash/sangfor-sop.sh`；Windows → `scripts\cmd\sangfor-sop.cmd`（转 PowerShell）。详见 `use-sangfor-sop/references/hooks-multi-platform.md`。
- **钩子：** Claude 安装轻量 `SessionStart` + `UserPromptSubmit`（与 Codex 同模式）；Gemini 默认只安装 `SessionStart`；Codex 同上；Copilot 安装 instructions；**Cursor 无 hook**（仅 User Rule）；**无 Python**；mac/Linux 用 `merge-sangfor-hooks.sh`（bash + awk），Windows 用 `merge-sangfor-hooks.ps1`。
- **`install cursor` / `uninstall cursor`：** 安装/移除 **User Rule** 正文，并清理 zwd/zwd2 历史 `hooks.json` 与 `~/.cursor/hooks/` 中的 Sangfor 条目（含 `sangfor-run-hook.cmd` 旧名）。
- **zwd → zwd2 升级：** 见 `.cursor/INSTALL.md` § 从 zwd 升级到 zwd2；可运行 `bash scripts/test-migrate-zwd-to-zwd2.sh` 做本地回归。
- **`install claude` / `uninstall claude`：** 同步 hooks 并合并 `settings.json` hooks 段。
- **`install codex` / `uninstall codex`：** 管理 `~/.codex/skills/sangfor-sop`、`~/.codex/hooks/`、`~/.codex/hooks.json`，并确保安装时 `~/.codex/config.toml` 启用 `features.hooks = true`。安装后需在 Codex 中运行 `/hooks`，review 并 trust 新的 Sangfor hook；未 trust 前 Codex 会跳过这些非托管 hooks。
- **`install gemini` / `uninstall gemini`：** 同上（`settings.json` 须为合法 JSON）。
- **`install copilot` / `uninstall copilot`：** 因 Copilot `sessionStart` 不处理命令 hook 的 stdout，只安装 **`~/.copilot/instructions/sangfor-sop-entry.instructions.md`** 并清理历史 hook 脚本；见 `hooks/merge-sangfor-hooks.ps1` 与模板 `hooks/copilot-sangfor-sop-entry.instructions.md`。
