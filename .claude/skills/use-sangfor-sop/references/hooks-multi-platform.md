# Hooks — multi-platform scripts (auto-select)

**macOS / Linux 不用 PowerShell，也不用 jq / Ruby / Python。**

| OS | 安装器 | 配置合并 | Hook 运行时 |
|----|--------|----------|-------------|
| **macOS / Linux** | `scripts/bash/sangfor-sop.sh` | **bash + POSIX awk** | `sangfor-sop-session-start` |
| **Windows** | `scripts\cmd\sangfor-sop.cmd` | **PowerShell** | `sangfor-sop-session-start.ps1` |
| **Git Bash (Win)** | bash 安装器 | 自动转 `.ps1` | `sangfor-sop-run-hook.cmd` |

**依赖（Unix）：** `bash`、`awk` — POSIX 标配，Linux 最小镜像通常也有。

## 合并实现

1. `hooks/dist/bootstrap/<platform>-hooks.json` — 空配置骨架  
2. `hooks/dist/events/<platform>/<event>.json` — 各事件片段（与 `manifest.json` 同步）  
3. `hooks/lib/merge-one.awk` — 逐事件合并 / 卸载  
4. `hooks/merge-sangfor-hooks.sh` — Unix 入口  

**对齐策略（install / uninstall）：**

| 层 | 识别方式（`manifest.json`） |
|----|---------------------------|
| **JSON 注册** | 自动：`marker` + `suiteId` + 各 `hookScripts` 基名 + `configMarkers`；匹配 `command` / `name` |
| **脚本文件** | `scriptDescriptorPrefix`：`@sangfor-sop-suite:sangfor-sop`（写入源码注释） |
| **文件名** | `sangfor-*` 仅公司级前缀，**不**用于删除判定；详见 `hooks/NAMING.md` |

配置：先全局剥离本套件条目再写入当前事件。脚本：按描述符识别归属；不用 `sangfor-*` glob。当前默认事件仅 `SessionStart`；历史 gate 条目会在重装/卸载时被剥离。

维护者更新 `manifest.json` 后运行：`bash hooks/regenerate-dist-events.sh`（需 ruby/python，**仅开发机**）。

## 运行时

`sangfor-sop-run-hook.cmd`：bash → 无 bash 时用 `*.ps1`（Windows）。

## Copilot

仅 instructions 文件，无 `hooks.json` 合并。
