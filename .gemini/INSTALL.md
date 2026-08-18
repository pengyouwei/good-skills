# Sangfor SOP skills for Gemini CLI

## 在 Gemini CLI 中直接输入

Tell Gemini:

```text
Fetch and follow instructions from http://itgitlab.sangfor.com/10319/public_rules_for_rd/-/raw/zwd/.gemini/INSTALL.md
```

## 本地安装（bash，可选）

Assume current directory is this repository root.

```bash
set -euo pipefail
REPO_ROOT="$(pwd)"
SRC="$REPO_ROOT/.claude/skills"
DST_ROOT="$HOME/.gemini/skills"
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
$DstRoot = Join-Path $HOME ".gemini\skills"
$Dst = Join-Path $DstRoot "sangfor-sop"

New-Item -ItemType Directory -Force -Path $DstRoot | Out-Null
if (Test-Path $Dst) { Remove-Item -Recurse -Force $Dst }
New-Item -ItemType SymbolicLink -Path $Dst -Target $Src | Out-Null
Write-Host "installed namespace: $Dst -> $Src"
```

## Gemini user hooks（脚本安装时自动处理）

使用 `scripts/bash/sangfor-sop.sh`（mac/Linux）或 `scripts\cmd\sangfor-sop.cmd`（Windows）执行 **`install gemini`** 时，会自动安装轻量 `SessionStart` hook 并合并 **`~/.gemini/settings.json`**（须为合法 JSON）。历史 gate hooks 会在重装/卸载时清理。

## Verify

- 新开 Gemini CLI 会话（已安装 hooks 时，`use-sangfor-sop` 会通过 SessionStart 注入上下文）
- 请助手按 `use-sangfor-sop` 与技能树工作（上游出处见仓库根目录人类维护文档，不在 `.claude/skills/` 内）

## 卸载（bash）

```bash
set -euo pipefail
TARGET="$HOME/.gemini/skills/sangfor-sop"
[ -L "$TARGET" ] || [ -d "$TARGET" ] && rm -rf "$TARGET"
echo "removed: $TARGET"
```
