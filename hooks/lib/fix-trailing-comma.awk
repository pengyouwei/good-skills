# Remove trailing comma before closing } in JSON-like config (POSIX awk).
{ lines[++n] = $0 }

END {
  for (i = 1; i <= n; i++) {
    if (lines[i] ~ /^[[:space:]]*\],$/ && i < n && lines[i + 1] ~ /^[[:space:]]*\}[[:space:]]*,?[[:space:]]*$/) {
      sub(/,$/, "", lines[i])
    }
    print lines[i]
  }
}
