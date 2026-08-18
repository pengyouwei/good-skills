# CodeGraph MCP — Sangfor-supported platforms

Canonical MCP paths and install notes for every agent target in `scripts/bash/sangfor-sop.sh` (`cursor`, `claude`, `codex`, `gemini`, `copilot`).

**Gate rule:** **configured** = a `codegraph` server entry (or `codegraph` + `serve` + `--mcp` in command/args) appears in the config file for the **active** platform below. **`configured-indexed`** still requires a successful L-Entry `codegraph_status` probe per **`codegraph-optional-gate.md`**.

**Path binding (all platforms):** Prefer **omit `--path` / project path args** so the MCP client supplies `rootUri`, **or** set an **absolute** project path. Do **not** rely on unexpanded placeholders such as `${workspaceFolder}` — if the host does not expand them, CodeGraph tries a literal path and fails with SQLite `unable to open database file` (often wrapped in a misleading Node 22.5+ message).

**Upstream installer:** [colbymchenry/codegraph](https://github.com/colbymchenry/codegraph) — `codegraph install` auto-wires **cursor, claude, codex, gemini** (and others). **Copilot CLI** is not in upstream auto-targets; use **manual** config here. If upstream `print-config` still emits `${workspaceFolder}`, **prefer the Sangfor snippets below** over that default.

---

## Infer which platform is active

| Platform | Typical signal in this session |
|----------|--------------------------------|
| **Cursor** | Cursor rules / `Read` on workspace; `~/.cursor/` paths |
| **Claude Code** | `Skill` tool; `~/.claude/` |
| **Codex CLI** | Codex config / `~/.codex/`; see `references/codex-tools.md` |
| **Gemini CLI** | `activate_skill`; `~/.gemini/`; see `references/gemini-tools.md` |
| **Copilot CLI** | Copilot `skill` tool; `~/.copilot/`; see `references/copilot-tools.md` |

If unclear, check config files for **each** platform the user has installed (same order as install script).

---

## MCP config paths (try in order)

### Cursor

| Order | Path |
|-------|------|
| 1 | `{workspace}/.cursor/mcp.json` |
| 2 | `~/.cursor/mcp.json` |

Shape: top-level `mcpServers.codegraph` (stdio).

### Claude Code

| Order | Path |
|-------|------|
| 1 | `~/.claude.json` → `mcpServers` |

Project-level Claude MCP may also exist per user setup; check if the user cites a project config.

### Codex CLI

| Order | Path |
|-------|------|
| 1 | `~/.codex/config.toml` |

Look for `[mcp_servers.codegraph]` or equivalent MCP block. Snippet: `codegraph install --print-config codex`.

### Gemini CLI

| Order | Path |
|-------|------|
| 1 | `{workspace}/.gemini/settings.json` |
| 2 | `~/.gemini/settings.json` |

Shape: `mcpServers.codegraph`. Snippet: `codegraph install --print-config gemini` (if available).

### GitHub Copilot CLI

| Order | Path |
|-------|------|
| 1 | `{workspace}/.mcp.json` |
| 2 | `{workspace}/.vscode/mcp.json` |
| 3 | `{workspace}/.github/mcp.json` |
| 4 | `~/.copilot/mcp-config.json` |

Shape: `mcpServers` with `type`, `command`, `args`, **`tools`** (required for Copilot CLI). See manual block in `sangfor-codegraph-setup/SKILL.md`.

---

## Install / wire (all Sangfor tools)

```bash
# Prefer install.sh → ~/.local/bin/codegraph (see sangfor-codegraph-setup)
export PATH="$HOME/.local/bin:$PATH"
codegraph install --target=cursor,claude,codex,gemini --yes   # upstream-supported
# Copilot: manual merge into ~/.copilot/mcp-config.json (no `copilot` install target)
```

Restart **each** agent IDE/CLI after MCP changes.

---

## Non-interactive config dump

When editing by hand:

```bash
codegraph install --print-config cursor
codegraph install --print-config claude
codegraph install --print-config codex
codegraph install --print-config gemini
```

Use the printed snippet for that platform’s config file path above, then **strip unexpanded `${workspaceFolder}`** (or replace with an absolute path). Sangfor-recommended default for Cursor/Claude-style JSON:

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

Absolute-path variant (single-root / when `rootUri` is unreliable):

```json
"args": ["serve", "--mcp", "--path", "/absolute/path/to/repo"]
```

Copilot keeps `"tools": ["*"]` and the same omit-`--path` or absolute-path rule — see **`sangfor-codegraph-setup`**.
