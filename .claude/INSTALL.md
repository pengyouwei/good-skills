# Sangfor SOP skills for Claude Code

## 在 Claude Code 中直接输入

```text
Fetch and follow instructions from http://itgitlab.sangfor.com/10319/public_rules_for_rd/-/raw/zwd/.claude/INSTALL.md
```

## 本地安装（bash，可选）

Assume current directory is this repository root.

```bash
set -euo pipefail
REPO_ROOT="$(pwd)"
SRC="$REPO_ROOT/.claude/skills"
DST_ROOT="$HOME/.claude/skills"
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
$DstRoot = Join-Path $HOME ".claude/skills"
$Dst = Join-Path $DstRoot "sangfor-sop"

New-Item -ItemType Directory -Force -Path $DstRoot | Out-Null
if (Test-Path $Dst) { Remove-Item -Recurse -Force $Dst }
New-Item -ItemType SymbolicLink -Path $Dst -Target $Src | Out-Null
Write-Host "installed namespace: $Dst -> $Src"
```

## Claude user hooks（脚本安装时自动处理）

使用 `scripts/bash/sangfor-sop.sh`（mac/Linux）或 `scripts\cmd\sangfor-sop.cmd`（Windows）执行 **`install claude`** 时，会自动安装轻量 **`SessionStart` + `UserPromptSubmit`** hook（与 Codex 同模式）并合并 **`~/.claude/settings.json`**。历史 gate hooks 会在重装/卸载时清理。

## Verify

- Start a new Claude Code session（若已安装 hooks，入口技能上下文会自动注入）
- Ask it to use `use-sangfor-sop` (maintainers: upstream provenance is documented at repo root, outside skills)

## 卸载（bash）

```bash
set -euo pipefail
TARGET="$HOME/.claude/skills/sangfor-sop"
[ -L "$TARGET" ] || [ -d "$TARGET" ] && rm -rf "$TARGET"
echo "removed: $TARGET"
```

## 卸载（PowerShell）

```powershell
$Target = Join-Path $HOME ".claude/skills/sangfor-sop"
if (Test-Path $Target) {
  Remove-Item -Recurse -Force $Target
  Write-Host "removed: $Target"
}
```
