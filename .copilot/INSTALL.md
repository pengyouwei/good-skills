# Sangfor SOP skills for GitHub Copilot CLI

## 在 Copilot CLI 中直接输入

Tell Copilot:

```text
Fetch and follow instructions from http://itgitlab.sangfor.com/10319/public_rules_for_rd/-/raw/zwd/.copilot/INSTALL.md
```

## 本地安装（bash，可选）

Assume current directory is this repository root.

```bash
set -euo pipefail
REPO_ROOT="$(pwd)"
SRC="$REPO_ROOT/.claude/skills"
DST_ROOT="$HOME/.copilot/skills"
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
$DstRoot = Join-Path $HOME ".copilot\skills"
$Dst = Join-Path $DstRoot "sangfor-sop"

New-Item -ItemType Directory -Force -Path $DstRoot | Out-Null
if (Test-Path $Dst) { Remove-Item -Recurse -Force $Dst }
New-Item -ItemType SymbolicLink -Path $Dst -Target $Src | Out-Null
Write-Host "installed namespace: $Dst -> $Src"
```

## Copilot 自动上下文（脚本安装时自动处理）

GitHub Copilot CLI 的 **`sessionStart` 命令型 hook 不会把 stdout 当作模型上下文**（官方 hooks reference：*Output processed* 为 **No**）。因此本仓库的 **`install copilot`** 会写入 **`~/.copilot/instructions/sangfor-sop-entry.instructions.md`**，由 Copilot 在每条会话加载，效果接近 Cursor 的 sessionStart 注入。历史 Sangfor hook 脚本会在重装/卸载时清理。

由安装脚本自动调用合并工具安装 instructions（mac/Linux: `merge-sangfor-hooks.sh`；Windows: `merge-sangfor-hooks.ps1`）。

手动安装：`bash hooks/merge-sangfor-hooks.sh install copilot`（Unix）或 `powershell hooks\merge-sangfor-hooks.ps1 install -Platform copilot`（Windows）

## Verify

- 新开 `copilot` 会话，确认系统提示或行为中已体现 SOP 入口说明
- 使用 **`skill`** 工具加载 `use-sangfor-sop`（工具名映射见技能树 `references/copilot-tools.md`）

## 卸载（bash）

```bash
set -euo pipefail
TARGET="$HOME/.copilot/skills/sangfor-sop"
[ -L "$TARGET" ] || [ -d "$TARGET" ] && rm -rf "$TARGET"
echo "removed: $TARGET"
```

并执行 **`uninstall copilot`** 以移除 managed instructions 与 hooks 脚本。
