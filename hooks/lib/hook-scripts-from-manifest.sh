#!/usr/bin/env bash
# Print hookScripts from hooks/manifest.json (one path per line). POSIX sed only.
set -euo pipefail
LIB_DIR="$(cd "$(dirname "$0")" && pwd)"
MANIFEST="${1:-${LIB_DIR}/../manifest.json}"
sed -n '/"hookScripts"/,/]/p' "$MANIFEST" \
  | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p' \
  | grep -v '^hookScripts$' || true
