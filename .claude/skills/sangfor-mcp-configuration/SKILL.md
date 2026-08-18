---
name: sangfor-mcp-configuration
description: Use when configuring, repairing, auditing, or verifying MCP servers for Sangfor-supported agents, especially database MCP such as PostgreSQL, across Codex, Cursor, Claude, Gemini, or Copilot
---

# Sangfor MCP Configuration

## Purpose

Configure and verify MCP servers consistently across Sangfor-supported agents: Codex, Cursor, Claude, Gemini, and Copilot. Use this for non-CodeGraph MCPs such as PostgreSQL, filesystem, browser, or internal tool servers. For CodeGraph specifically, prefer `sangfor-codegraph-setup`.

## Operating Rules

1. Identify the active agent and its MCP config file before editing.
2. Back up the target config file before writing.
3. Keep secrets out of committed skill files and repo docs. Use local config, env vars, or ignored files for DSNs and tokens.
4. Prefer read-only database MCP access for production or shared environments.
5. Verify in two layers:
   - config layer: the MCP block exists with the expected command/args/env
   - runtime layer: restart or reload the agent, then confirm tools are exposed
6. If runtime tools are not visible in the current session, say that a restart is required; do not claim the MCP is usable in-session.

## Platform Config Paths

| Agent | Primary config |
|-------|----------------|
| Codex | `~/.codex/config.toml` |
| Cursor | `~/.cursor/mcp.json` or project `.cursor/mcp.json` |
| Claude Code | `~/.claude.json` |
| Gemini CLI | `~/.gemini/settings.json` or project `.gemini/settings.json` |
| Copilot CLI | `~/.copilot/mcp-config.json` |

## PostgreSQL MCP

When configuring PostgreSQL MCP, read `references/postgres-mcp.md`.

Use PostgreSQL MCP for direct schema/table verification, row-count checks, migration confirmation, and read-only operational inspection. Do not use it for writes unless the user explicitly asks and the environment is safe. For exact column/nullability checks, prefer targeted `information_schema` queries over generated schema text.

## Focused Verification Checklist

- Config file backed up.
- MCP server entry added under the platform's expected key.
- Command is available (`npx`, `node`, binary path, or absolute script path).
- Secrets are not written to repository files.
- Examples use placeholders only; never include real IPs, hostnames, usernames, passwords, database names, DSNs, or tokens in committed skill files.
- Agent restart requirement is reported when applicable.
- A small read-only query or equivalent tool-list check verifies runtime after restart.

## Common Mistakes

| Mistake | Correction |
|---------|------------|
| Editing the wrong platform config | Identify the active agent first; inspect its primary config file. |
| Claiming success before tools appear | Separate "configured on disk" from "loaded by this session". |
| Committing DSNs or tokens | Store secrets only in local agent config or environment variables. |
| Using a DB MCP for destructive SQL by default | Default to read-only inspection; require explicit approval for writes. |
| Treating CodeGraph like a generic MCP | Use `sangfor-codegraph-setup` for CodeGraph install/index specifics. |
