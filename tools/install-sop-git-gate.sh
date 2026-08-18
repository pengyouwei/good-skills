#!/usr/bin/env bash
set -euo pipefail
root=$(git rev-parse --show-toplevel)
hooks_dir=$(git -C "$root" rev-parse --git-path hooks)
for name in pre-commit pre-push; do
  target="$hooks_dir/$name"
  marker='# sangfor-sop-git-gate'
  if [[ -e "$target" ]] && ! grep -qF "$marker" "$target"; then
    echo "refusing to overwrite existing $target" >&2; exit 1
  fi
  printf '#!/usr/bin/env bash\n%s\nexec "%s/hooks/sangfor-sop-git-gate" %s "$@"\n' "$marker" "$root" "$name" > "$target"
  chmod +x "$target"
done
echo "installed SOP Git gates in $hooks_dir"
