# Resource discipline

Load this reference only when tool-intensive lookup, scanning, delegation, or workspace isolation is active.

- Locate before read with CodeGraph or `rg -l`/targeted ranges. Never bundle multiple complete Skills, plans, diffs, or logs in one call.
- Bound scans by authoritative scope, never an extension allowlist. Exclude vendor/generated/minified files only when proven unmodified and non-authoritative; modified or authoritative files stay scanned or use generator/build verification.
- Shell/read defaults to `max_output_tokens <= 8,000`; above 12,000 requires a stated correctness need. Prefer saved evidence and bounded summaries.
- Use CodeGraph for structural code questions. Non-structural work may record `codegraph-skip: compact-coordination — non-structural`.
- Prefer the clean workspace. Use a worktree only for user request, dirty unrelated state, or documented isolation risk through `sangfor-using-git-worktrees`.
- Inline is default for lookup, file reading, low-risk short work, and tightly coupled edits. Delegate only independent work with expected latency or context benefit through `sangfor-dispatching-parallel-agents`; do not repeatedly poll unchanged agents.
