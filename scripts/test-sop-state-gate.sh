#!/usr/bin/env bash
set -euo pipefail
root=$(git rev-parse --show-toplevel)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R "$root/tools" "$tmp/tools"
cp "$root/hooks/sangfor-sop-git-gate" "$tmp/gate"
cp "$root/tools/install-sop-git-gate.sh" "$tmp/tools/install-sop-git-gate.sh"
git -C "$tmp" init -q
git -C "$tmp" config user.email test@example.invalid
git -C "$tmp" config user.name test
printf x > "$tmp/a"; git -C "$tmp" add a
git -C "$tmp" commit -qm initial
(cd "$tmp" && ./tools/install-sop-git-gate.sh)
test -x "$tmp/.git/hooks/pre-commit" && test -x "$tmp/.git/hooks/pre-push"
(cd "$tmp" && if ./gate pre-commit >/dev/null 2>&1; then echo 'FAIL: missing state allowed' >&2; exit 1; fi)
(cd "$tmp" && ./tools/sop-state.sh init)
(cd "$tmp" && if ./gate pre-commit >/dev/null 2>&1; then echo 'FAIL: unverified state allowed' >&2; exit 1; fi)
(cd "$tmp" && ./tools/sop-state.sh record-verify && ./gate pre-commit)
(cd "$tmp" && if ./gate pre-push >/dev/null 2>&1; then echo 'FAIL: unauthorized push allowed' >&2; exit 1; fi)
(cd "$tmp" && ./tools/sop-state.sh authorize-push && ./gate pre-push)
printf y > "$tmp/b"; git -C "$tmp" add b
(cd "$tmp" && if ./gate pre-commit >/dev/null 2>&1; then echo 'FAIL: stale tree allowed' >&2; exit 1; fi)
echo 'PASS: state and Git gate scenarios'
