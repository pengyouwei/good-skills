#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${DATABASE_URL:-}" ]]; then
  echo "DATABASE_URL is required" >&2
  exit 1
fi

cache_dir="${SANGFOR_MCP_NPM_CACHE:-$HOME/.cache/sangfor-mcp/postgres-context-server}"
entry="$cache_dir/node_modules/@zeddotdev/postgres-context-server/index.mjs"

if [[ ! -f "$entry" ]]; then
  mkdir -p "$cache_dir"
  npm install --prefix "$cache_dir" --silent @zeddotdev/postgres-context-server@0.1.7
fi

exec node "$entry"
