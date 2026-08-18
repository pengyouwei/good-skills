#!/usr/bin/env bash
set -euo pipefail
root=$(git rev-parse --show-toplevel)
revision=$(sed -n 's/.*"revision": "\([^"]*\)".*/\1/p' "$root/tools/sop-policy.json")
for hook in "$root/hooks/sangfor-sop-session-start" "$root/hooks/sangfor-sop-session-start.ps1"; do
  grep -q "entry-revision: $revision" "$hook" || { echo "policy drift: $hook" >&2; exit 1; }
done
echo "PASS: hook policy revision $revision"
