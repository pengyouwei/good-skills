# Hook 命名与冲突隔离

本套件在三个层面使用**不同强度**的标识，避免与公司内其它 `sangfor-*` 脚本混淆。

## 三层标识

| 层 | 标识 | 强度 | 用途 |
|----|------|------|------|
| **套件（推荐 SSOT）** | `suiteId`：`sangfor-sop` | 强 | JSON `name`、Copilot 文件名、状态目录 `.sangfor-sop/` |
| **脚本内容** | `scriptDescriptorPrefix`：`@sangfor-sop-suite:sangfor-sop` | 强 | 判定磁盘上的文件是否由本安装器写入；**不用文件名 glob** |
| **JSON 命令** | `marker` + `hookScripts` 基名 + `configMarkers` | 中强 | 合并/卸载时剥离本套件在 `hooks.json` / `settings.json` 中的注册 |

## 文件名（套件前缀）

本套件 hook 可执行文件统一为 **`sangfor-sop-*`**（如 `sangfor-sop-session-start`），与公司内其它 `sangfor-*` 工具区分。

- **不要**用 `sangfor-*` 通配删除文件（已禁止）。
- 新增脚本请使用 `sangfor-sop-*` 命名，并写入 `scriptDescriptor` 注释。
- 升级时 `legacyConfigMarkers` 会剥离旧版 `sangfor-*`（无 `sop`）的 JSON 注册。

## JSON 注册（`configMarkers` 自动派生）

`read-config-markers.sh` / `Get-ConfigMarkers` 合并以下来源（去重）：

1. `marker` — 通常 `sangfor-sop-run-hook.cmd`（统一入口，当前所有事件命令均经此包装）
2. `suiteId` — `sangfor-sop`
3. `hookScripts` 中每个文件的**基名**（含各 gate 脚本）
4. `configMarkers` — 补充非 `hookScripts` 的 JSON 标识（若有）
5. `legacyConfigMarkers` — 旧版无前缀 hook 基名，供升级剥离

仅当 `command` / `name` 命中上述之一时才剥离；其它团队的 hook 不受影响。

## 运行时状态

- 周期状态：`.sangfor-sop/cycle-state.json`（项目内），与通用 `sangfor-*` 隔离。

## 维护者新增 hook 时

1. 在 `manifest.json` → `hookScripts` 登记路径  
2. 在脚本首行写入 `scriptDescriptor`  
3. 在 `platforms.*.events` 增加事件；命令经 `sangfor-sop-run-hook.cmd`  
4. 若有 JSON `name` 字段，使用 `sangfor-sop-*` 前缀并视需要加入 `configMarkers`  
5. 运行 `bash hooks/regenerate-dist-events.sh`
