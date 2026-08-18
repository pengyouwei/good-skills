# Sangfor SOP skills for Cursor

## 在 Cursor 中直接输入

```text
Fetch and follow instructions from http://itgitlab.sangfor.com/10319/public_rules_for_rd/-/raw/zwd/.cursor/INSTALL.md
```

## 本地安装（bash，可选）

Assume current directory is this repository root.

```bash
set -euo pipefail
REPO_ROOT="$(pwd)"
SRC="$REPO_ROOT/.claude/skills"
DST_ROOT="$HOME/.cursor/skills"
DST="$DST_ROOT/sangfor-sop"

mkdir -p "$DST_ROOT"
rm -rf "$DST"
ln -s "$SRC" "$DST"
echo "installed namespace: $DST -> $SRC"
```

## 本地安装（PowerShell，可选）

```powershell
$RepoRoot = (Get-Location).Path
$Src = Join-Path $RepoRoot ".claude/skills"
$DstRoot = Join-Path $HOME ".cursor/skills"
$Dst = Join-Path $DstRoot "sangfor-sop"

New-Item -ItemType Directory -Force -Path $DstRoot | Out-Null
if (Test-Path $Dst) { Remove-Item -Recurse -Force $Dst }
New-Item -ItemType SymbolicLink -Path $Dst -Target $Src | Out-Null
Write-Host "installed namespace: $Dst -> $Src"
```

## Cursor user install（脚本，推荐）

使用仓库根目录的 `scripts/bash/sangfor-sop.sh`（mac/Linux）或 `scripts\cmd\sangfor-sop.cmd`（Windows）执行 **`install cursor`** 时，会：

| 组件 | 路径 | 作用 |
|------|------|------|
| **User Rule 正文** | `~/.cursor/instructions/sangfor-sop-entry.user-rule.md` | **全项目、每条消息** SOP 入口 + re-entry + TodoWrite（主轨） |
| **Skills** | `~/.cursor/skills/sangfor-sop` | 技能树 symlink |

**不再安装 Cursor `sessionStart` hook** — User Rule 已覆盖每条消息的强制轨；`install cursor` 会顺带清理历史 hook 配置与脚本。

**User Rule 同步（重要）：** `install cursor` 会写入 `~/.cursor/instructions/sangfor-sop-entry.user-rule.md`。写入 **Settings → User Rules** 需在 **Cursor Agent** 中说：**「同步 sangfor cursor user rule」**（`cursor_dialog` 添加独立条目，标题 **`Sangfor SOP (Cursor)`**）。

Settings 中应看到 **两条** User Rules：**Migrated User Rules**（你的通用偏好）与 **Sangfor SOP (Cursor)**（SOP 专用，勿合并）。

升级 skill 后请在 Agent 中说 **「同步 sangfor cursor user rule」** 以刷新 Settings 内规则正文（含中途追加硬门控）。

**不再使用仓库级 `.cursor/rules/*.mdc`** — SOP 强制轨已提升到用户级，任意业务仓库自动生效。

## 从 zwd 升级到 zwd2

在 **zwd2 仓库根目录**执行（无需先 `uninstall`）：

```bash
bash scripts/bash/sangfor-sop.sh install cursor   # 或 install all
```

脚本会自动：

| zwd 遗留 | zwd2 处理 |
|----------|-----------|
| `~/.cursor/hooks/sangfor-run-hook.cmd` + `sangfor-session-start` | 删除；`hooks.json` 剥离 `sangfor-run-hook.cmd` 条目 |
| Cursor `sessionStart` hook | 不再安装；仅 **User Rule** + skills |
| `~/.claude|codex|gemini/hooks/` 旧脚本名 | `legacyConfigMarkers` + 描述符清理后写入 `sangfor-sop-*` |
| Copilot `<!-- sangfor-sop-managed -->` instructions | `install copilot` 覆盖；`uninstall copilot` 识别旧标记并删除 |
| 业务仓库内复制的 `.cursor/rules/sangfor-sop-*.mdc` | **不**由脚本处理，请手动删除 |

升级后请在 Agent 中说 **「同步 sangfor cursor user rule」**（若 Settings 中尚无该条）。

TodoWrite API 细则：**`use-sangfor-sop/references/cursor-tools.md`** § TodoWrite。

**Gemini CLI / GitHub Copilot CLI：** 使用根目录脚本 **`install gemini`** / **`install copilot`**（见 `.gemini/INSTALL.md`、`.copilot/INSTALL.md`）。

## Verify

- 运行 `bash scripts/bash/sangfor-sop.sh install cursor` 后检查 `~/.cursor/instructions/sangfor-sop-entry.user-rule.md` 存在
- 在 **Cursor Settings → Rules** 确认 **User Rules** 中有 **Sangfor SOP (Cursor)**
- `~/.cursor/hooks.json` 中不应再有 Sangfor `sessionStart` 条目

## 卸载（bash）

```bash
set -euo pipefail
bash scripts/bash/sangfor-sop.sh uninstall cursor
TARGET="$HOME/.cursor/skills/sangfor-sop"
[ -L "$TARGET" ] || [ -d "$TARGET" ] && rm -rf "$TARGET"
echo "removed: $TARGET"
```

## 卸载（PowerShell）

```powershell
powershell -ExecutionPolicy Bypass -File scripts\powershell\sangfor-sop.ps1 uninstall cursor
$Target = Join-Path $HOME ".cursor/skills/sangfor-sop"
if (Test-Path $Target) { Remove-Item -Recurse -Force $Target }
Write-Host "removed: $Target"
```
