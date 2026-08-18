---
name: sangfor-codegraph-setup
description: Use when installing or configuring CodeGraph MCP for Sangfor SOP across cursor, claude, codex, gemini, and copilot, when the optional CodeGraph gate reports absent MCP, or when the user asks to set up code knowledge graph indexing
---

# Sangfor CodeGraph Setup

## Purpose

Install **[CodeGraph](https://github.com/colbymchenry/codegraph)** and register its MCP server for **every agent target this repo supports**: **Cursor**, **Claude Code**, **Codex CLI**, **Gemini CLI**, and **GitHub Copilot CLI** (same set as `scripts/bash/sangfor-sop.sh install`).

**Platform MCP paths (gate detection):** `use-sangfor-sop/references/codegraph-mcp-by-platform.md`  
**Upstream:** https://github.com/colbymchenry/codegraph

## When to invoke

- User asks to install or fix CodeGraph.
- **`use-sangfor-sop`** optional gate reports CodeGraph MCP **absent**.
- User wants faster codebase exploration under SOP on any supported agent.

## Quick install

### 1. Install CLI (prefer standalone installer)

**macOS / Linux (recommended):** installs to `~/.codegraph/versions/` and links `~/.local/bin/codegraph`. May take several minutes on slow networks.

```bash
curl -fsSL https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.sh | sh
```

Ensure `~/.local/bin` is on **PATH** (installer prints `Linked …/.local/bin/codegraph`). In the same shell or a new terminal:

```bash
export PATH="$HOME/.local/bin:$PATH"
codegraph --version
```

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.ps1 | iex
```

**npm (only if standalone install is unavailable):** the global package is a launcher; it also needs the **platform optional package** (or a successful GitHub release download on first run).

```bash
# Official registry — required if your mirror omits @colbymchenry/codegraph-<platform>
npm i -g @colbymchenry/codegraph @colbymchenry/codegraph-darwin-arm64 --registry=https://registry.npmjs.org
# Intel Mac: @colbymchenry/codegraph-darwin-x64
# Linux x64: @colbymchenry/codegraph-linux-x64
```

If `codegraph --version` says *platform bundle missing* / *download failed*, use **`install.sh`** instead of npm.

### 2. Wire MCP — upstream-supported agents

```bash
export PATH="$HOME/.local/bin:$PATH"   # if you used install.sh
codegraph install --target=cursor,claude,codex,gemini --yes
```

Or interactive: `codegraph install` (auto-detects installed agents).

**Restart** each IDE/CLI you use (Cursor, Claude Code, Codex, Gemini) so MCP reloads. Cursor typically gets `mcpServers.codegraph` with `"command": "codegraph"` and `"args": ["serve","--mcp"]` in `~/.cursor/mcp.json`.

**Sangfor path rule (all platforms):** Prefer **`["serve", "--mcp"]` without `--path`** (client `rootUri`), or pass an **absolute** `--path`. Do **not** leave `${workspaceFolder}` in args unless you have verified the host expands it — unexpanded literals cause SQLite `unable to open database file` (often wrapped as a Node 22.5+ error). If upstream `print-config` still emits `${workspaceFolder}`, rewrite to omit `--path` or an absolute path before finishing setup.

Per-platform config dump if you edit by hand:

```bash
codegraph install --print-config cursor
codegraph install --print-config claude
codegraph install --print-config codex
codegraph install --print-config gemini
```

After dumping, apply the Sangfor path rule above.
### 3. Wire MCP — GitHub Copilot CLI (manual)

Upstream `codegraph install` does **not** list `copilot` as a target (`--print-config copilot` is invalid). Merge into existing `~/.copilot/mcp-config.json` (or project `.mcp.json` / `.vscode/mcp.json` / `.github/mcp.json`):

```json
{
  "mcpServers": {
    "codegraph": {
      "type": "local",
      "command": "codegraph",
      "args": ["serve", "--mcp"],
      "env": {},
      "tools": ["*"]
    }
  }
}
```

If Copilot cannot find `codegraph` on PATH, set `"command"` to the full path, e.g. `"$HOME/.local/bin/codegraph"` (expand `~` to your home directory in the JSON file).

Copilot requires the **`tools`** field. Restart Copilot CLI or use `/mcp show` to confirm the server loads.

### 4. Index each code project

```bash
export PATH="$HOME/.local/bin:$PATH"
cd /path/to/your-project
codegraph init -i
```

Creates `.codegraph/` (not required for the SOP **MCP gate**, but needed for CodeGraph tools to answer code questions).

### 5. Verify MCP (per platform)

1. Use **Read** / **Grep** on the paths in **`codegraph-mcp-by-platform.md`** for the user’s active agent. Confirm a `codegraph` entry exists (**configured**).
2. Confirm args omit unexpanded `${workspaceFolder}` (or use an absolute path).
3. From the **code project root**, confirm `codegraph_status` (MCP) or `codegraph status` (CLI) succeeds before claiming setup is done (**configured-indexed**). Registration without a probe is incomplete.

## Standard MCP snippet (Cursor / Claude-style JSON)

If a platform uses `mcpServers` + stdio (Cursor, Claude; compare with `print-config` output). **Preferred Sangfor default** (no `--path`):

```json
{
  "mcpServers": {
    "codegraph": {
      "type": "stdio",
      "command": "codegraph",
      "args": ["serve", "--mcp"]
    }
  }
}
```

Single-root absolute path when `rootUri` is unreliable:

```json
"args": ["serve", "--mcp", "--path", "/absolute/path/to/your-project"]
```

| Platform | Typical file |
|----------|----------------|
| Cursor | `~/.cursor/mcp.json` or `.cursor/mcp.json` |
| Claude Code | `~/.claude.json` |
| Codex | `~/.codex/config.toml` |
| Gemini CLI | `~/.gemini/settings.json` or `.gemini/settings.json` |
| Copilot CLI | `~/.copilot/mcp-config.json` (see §3) |

## Agent usage after setup

Prefer MCP tools for **structure / flow / impact** when available. **Gate** (once): **`codegraph-optional-gate.md`**. **Usage by SOP phase**: **`codegraph-usage-by-phase.md`** (L-Design … L-Review — not one-shot at entry).

| Tool | Use for |
|------|---------|
| `codegraph_explore` | Primary — how X works, flows, area survey |
| `codegraph_search` | Locate symbols by name |
| `codegraph_callers` / `codegraph_callees` | Call graph |
| `codegraph_impact` | Before edits |
| `codegraph_status` | Index health |

Before trusting CodeGraph for a structural answer, run `codegraph sync` in the current project root. Treat sync as the standard per-file hash reconciliation step; do not try to infer what changed. Retry `codegraph_status` or the original MCP query in the same turn before answering.

If an MCP tool fails (`not initialized`, SQLite `unable to open database file`, bad path), repair the **current code project** / MCP path binding before falling back — see **Runtime project index errors** in **`codegraph-optional-gate.md`**:

```bash
cd /path/to/your-project
codegraph init -i
```

Then retry `codegraph_status` or the original MCP query in the same turn. If CodeGraph says the project is already initialized but results are missing or stale, use `codegraph index` or `codegraph sync`, then retry the MCP query. Use `rg` / full-text search as the primary path only after indexing is unavailable, fails, the active agent cannot see the refreshed MCP state, or the user declines it; report that fallback reason explicitly (`codegraph-fallback:`).

## Uninstall / reset

```bash
codegraph uninstall
codegraph uninit    # per project, removes .codegraph/
```

## Troubleshooting

| Symptom | Action |
|---------|--------|
| `codegraph: command not found` | `export PATH="$HOME/.local/bin:$PATH"`; re-run `install.sh`; open new terminal |
| *platform bundle missing* / *download failed* after `npm i -g` | Install platform package from npmjs.org (see §1) **or** use `install.sh` |
| `install.sh` / npm hangs or ETIMEDOUT | Retry on stable network; `install.sh` can take 5+ minutes; avoid piped `curl \| sh` without `--max-time` in automation |
| MCP missing in one agent only | `codegraph install --target=<that-agent> --yes` or manual snippet + restart |
| Copilot: server not listed | Edit `mcp-config.json`; `"tools": ["*"]`; full path to binary if needed; `/mcp show` |
| Codex / Gemini: no tools | Check `~/.codex/config.toml` / `~/.gemini/settings.json`; `codegraph install --print-config codex` / `gemini` |
| Tools error at runtime / not initialized | `codegraph init -i` in the **code project** root; if already initialized, run `codegraph index` or `codegraph sync`, then retry MCP |
| `Failed to open SQLite…` / **Underlying** `unable to open database file` | Often **path**, not Node: remove unexpanded `${workspaceFolder}`; use omit `--path` or absolute path; `cd` repo root; `init -i`; reload MCP. Outer “Node 22.5+” text is frequently a wrapper. |
| MCP looks configured but explore always fails | Incomplete setup — run L-Entry `codegraph_status` probe; fix path/init; do not treat registration as `configured-indexed` |

## Relation to Sangfor SOP

- Optional — not a completion hard gate.
- Gate checks **MCP registration** then **L-Entry `codegraph_status` probe** per **`codegraph-optional-gate.md`** and **`codegraph-mcp-by-platform.md`**. Registration without a successful probe is **假生效** — forbidden.
- Session opt-out: `codegraph-skip: user confirmed CodeGraph not used this session`

## Further reading

- https://github.com/colbymchenry/codegraph/blob/main/README.md
- https://colbymchenry.github.io/codegraph/
