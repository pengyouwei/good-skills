# Sangfor SOP skills for Codex

## 在 Codex 中直接输入

Tell Codex:

```text
Fetch and follow instructions from http://itgitlab.sangfor.com/10319/public_rules_for_rd/-/raw/zwd/.codex/INSTALL.md
```

## 本地安装（bash，可选）

Assume current directory is this repository root.

```bash
set -euo pipefail
REPO_ROOT="$(pwd)"
SRC="$REPO_ROOT/.claude/skills"
DST_ROOT="$HOME/.codex/skills"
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
$DstRoot = Join-Path $HOME ".codex/skills"
$Dst = Join-Path $DstRoot "sangfor-sop"

New-Item -ItemType Directory -Force -Path $DstRoot | Out-Null
if (Test-Path $Dst) { Remove-Item -Recurse -Force $Dst }
New-Item -ItemType SymbolicLink -Path $Dst -Target $Src | Out-Null
Write-Host "installed namespace: $Dst -> $Src"
```

## Codex hooks

Codex 支持 Sangfor command hooks。默认只安装轻量 hooks：

- `SessionStart`：注入 `use-sangfor-sop` + platform todo gate。
- `UserPromptSubmit`：在已有会话追加需求时注入 re-entry 提醒。

使用 `scripts/bash/sangfor-sop.sh`（mac/Linux）或 `scripts\cmd\sangfor-sop.cmd`（Windows）执行 **`install codex`** 时，会安装 `~/.codex/skills/sangfor-sop`，同步 `~/.codex/hooks/`，合并 `~/.codex/hooks.json`，并确保 `~/.codex/config.toml` 中 `features.hooks = true`。

安装后还需要在 Codex 中信任 hooks：重启/打开 Codex 后运行 **`/hooks`**，review 并 trust 新的 Sangfor hook。Codex 会按 hook 定义 hash 记录信任；未 trust 前，这些非托管 command hooks 会被跳过。

不会安装旧的 `PreToolUse` / `PostToolUse` / `Stop` / `SubagentStart` runtime gate hooks。

## Verify

- Start a new Codex session
- Ask it to use `use-sangfor-sop` (maintainers: upstream provenance is documented at repo root, outside skills)

## 卸载（bash）

```bash
set -euo pipefail
TARGET="$HOME/.codex/skills/sangfor-sop"
[ -L "$TARGET" ] || [ -d "$TARGET" ] && rm -rf "$TARGET"
echo "removed: $TARGET"
```

## 卸载（PowerShell）

```powershell
$Target = Join-Path $HOME ".codex/skills/sangfor-sop"
if (Test-Path $Target) {
  Remove-Item -Recurse -Force $Target
  Write-Host "removed: $Target"
}
```
