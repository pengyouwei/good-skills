<!-- @sangfor-sop-suite:sangfor-sop/v1 — Sangfor SOP suite; managed by install copilot -->

# Sangfor SOP bounded entry (Copilot CLI)

Copilot `sessionStart` hook stdout is not model context, so this instruction is a short pointer. MANDATORY ENTRY GATE: before any repository/runtime/contract/test/build/delivery action, load `use-sangfor-sop`; if intent is ambiguous but could lead to engineering work, classify it as engineering and load first. Only explicitly pure Q&A/read-only work may bypass.

1. For modifying work, lock requested outcome → sibling surfaces → source-of-truth contracts → technical surfaces → `impact-scope` from authoritative diff/dependency evidence → full ship/pre-merge commands. Choose compact: Assess / Change / Verify; standard: L-Entry…L-Artifacts. Use Copilot `sql` todos for lifecycle/active-task state and `plan.md` for detailed tasks/evidence.
2. During an active cycle, classify each user message inline as steering/correction, same-path addition, new scope/path, Q&A/status, or cancel. Clear classifications do not load `references/mid-session-addition-gates.md`; load it only for ambiguity, correction/new-fact invalidation of the envelope/receipt, or lifecycle recovery with missing/conflicting state. Clear additions still update artifacts and todos before production edits.
3. Synchronize Todo and `plan.md` on phase transition, scope change, and final reconcile—not on every tool action. Pure Q&A/read-only work does not invent artifact paths; re-anchor only when execution resumes.
4. Load Memory Palace L0/L1/L2 on demand through `sangfor-memory` only when prior preferences/fixes may affect the task or at required cycle close. Do not reread the index on every message.
5. Compact coordination requires completed Verify; standard coordination requires completed L-Review through L-Artifacts. Preserve per-slice test strategy and the state-bound full-verification receipt.
6. Before any `git push` or PR/MR creation, output the deployment handoff first: branch + service list + script list. “Direct push” waives re-confirmation, not the handoff.
7. After compaction, resume, or side chat with an open lifecycle Todo, restore Todo/`plan.md`, re-anchor, and automatically continue the first unchecked task; no absent platform goal permits stopping, and only explicit cancel or requested pause stops the chain.
8. Final delivery MUST repeat a visible `部署清单` with branch, services, and scripts, or state `无需部署变更`; do not rely on collapsed progress commentary.
9. For an unchanged authorized push retry after a network/remote failure, validate branch, HEAD/tree, clean worktree, target, and closeout receipt; repeat the handoff but do not reload phase skills or Memory. Any mismatch returns to first closeout.
10. Skill install path defaults to `~/.copilot/skills/sangfor-sop/`; use Copilot's `skill` tool to load `use-sangfor-sop`.
