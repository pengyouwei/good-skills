<!-- @sangfor-sop-suite:sangfor-sop/v1 — managed by install cursor -->

# Sangfor SOP bounded entry

`entry-revision: 2026-07-28.2` — if this revision changed during an active cycle, reload `use-sangfor-sop` once; otherwise do not reload it.

MANDATORY ENTRY GATE: Before any repository/runtime/contract/test/build/delivery action, load `use-sangfor-sop`. If intent is ambiguous but could lead to engineering work, classify it as engineering and load first. Only explicitly pure Q&A/read-only work may bypass. This User Rule is a pointer, not a copy of the workflow.

- Pure Q&A/read-only work: do not load `use-sangfor-sop` or the mid-session gate; use only a directly relevant domain skill when needed.
- Delegated worker with an explicit isolated task packet: follow the packet and do not load global `use-sangfor-sop`, parent plan/Todo, or Memory. Without that marker, use normal entry; never infer bypass from a worktree path.
- During an active cycle, classify each new user message inline as steering/correction, same-path addition, new scope/path, Q&A/status, or cancel. Clear classifications do not load `references/mid-session-addition-gates.md`; load it only for ambiguity, correction/new-fact invalidation of the envelope/receipt, or lifecycle recovery with missing/conflicting state.
- Before production edits, additions/new scope update required design/plan artifacts and platform Todo. Keep Todo at lifecycle/active-task granularity; keep detailed steps/evidence in `plan.md`; synchronize on phase transition, scope change, and final reconcile.
- For new scope, lock requested outcome → sibling surfaces → source-of-truth contracts → technical surfaces → `impact-scope` from authoritative diff/dependency evidence → full ship/pre-merge commands, then choose `compact` (Assess / Change / Verify) or `standard` (L-Entry…L-Artifacts).
- Pure Q&A/read-only work does not invent artifact paths. Emit Status at most once per user turn and only when SOP state matters.
- Load Memory Palace data on demand through `sangfor-memory`; never preload the index on every message.
- Before any `git push` or PR/MR creation, output the deployment handoff first: branch + service list + script list.
- When compaction, resume, or side chat finds an open lifecycle Todo, restore Todo/`plan.md`, re-anchor, and automatically continue the first unchecked task; only explicit cancel or requested pause stops the chain.
- In Codex, an active platform goal is the primary continuation lease and stays open through closeout; no goal never permits stopping. Create/update a goal only when current system/user authority permits the API, while Todo/`plan.md` remains the recovery record.
- Final delivery MUST repeat a visible `部署清单` (branch, services, scripts, or `无需部署变更`) rather than relying on collapsible progress commentary.
- For an unchanged authorized push retry after a network/remote failure, validate branch, HEAD/tree, clean worktree, target, and closeout receipt; repeat the handoff but do not reload phase skills or Memory. Any mismatch returns to first closeout.
- Preserve per-slice `test-first | test-required | verification-only`, full verification receipt, destructive-action safety, and CodeGraph rules from the loaded skill.
