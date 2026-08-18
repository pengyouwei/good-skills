---
name: use-sangfor-sop
description: Use at the start of engineering work that may change repository files, runtime behavior, contracts, configuration, or delivery state
---

# SOP entry router

Load once when engineering SOP applies, then load only the active phase Skill or triggered reference. `UserPromptSubmit` supplies bounded re-entry.

## Trigger boundary

Engineering work includes repository/runtime/config/contract/test/build/delivery changes, commits, pushes, PR/MR, and ambiguous requests that could cause them. Non-engineering bypass applies only to explicit writing, translation, Q&A, acknowledgement, or read-only reports with no state change.

**Dynamic references:** load only the active phase or triggered reference; do not preload. Tool lookup → `references/resource-discipline.md`; incident → `references/incident-retrospectives.md`; Path/Todo → `references/platform-todo-sync.md`; artifact → `sangfor-brainstorming/references/artifact-model.md`; platform → matching tools reference.

## Entry and re-entry

1. Lock outcome, sibling surfaces, source-of-truth contracts, technical surfaces, `impact-scope`, and full ship/pre-merge set.
2. Choose `SOP coordination profile: compact | standard` via `sangfor-writing-plans/references/compact-coordination-profile.md`; use platform Todo for phases and `plan.md` for evidence.
3. Classify inline as steering/correction, addition, new scope/path, Q&A/status, or cancel. Clear classifications do not load mid-session addition gates. Steering resumes; additions update artifacts/Todo; new scope re-locks the envelope/profile.

Correction/new scope invalidates receipt; recover before edits.

Use `Path: context-only` for read-only exploration. Status at most once per user turn for active artifacts/edits.

**Capability priority:** Use authoritative/native tools first; generic scanning is confirmation/fallback. Structural code loads CodeGraph gate; indexed CodeGraph is primary. Repair/retry or record fallback/skip.

## Phase routing

Load only on entry:

- design/scope/contract → `sangfor-brainstorming`
- multi-step plan → `sangfor-writing-plans`
- Skill-policy/static contract → `sangfor-writing-skills`
- authorized inline plan → `sangfor-executing-plans`
- independent plan tasks with proven benefit → `sangfor-subagent-driven-development`
- unexpected bug/runtime behavior → `sangfor-systematic-debugging`
- production slice classified `test-first` → `sangfor-test-driven-development`
- risk-triggered review → `sangfor-requesting-code-review` / `sangfor-receiving-code-review`
- First closeout → `sangfor-finishing-a-development-branch`
- Missing or invalid full receipt → `sangfor-verification-before-completion`
- qualified close or relevant recall → `sangfor-memory`

## Engineering gates

Behavior, scope, contract, or deliverable changes require confirmed `design.md` and authorized `plan.md`; additions update both before edits. Classify each slice as `test-first`, `test-required`, or `verification-only` and verify every route.
For `test-first`, load `sangfor-test-driven-development`.

**Completion:** Before done/fixed/passed, commit, push, or PR/MR:

Compact: record full commands before Change and create the receipt before Verify; focused tests never replace it. If pending, say `implemented, closeout pending`, not 完成/已修复/通过.

1. Artifacts and platform Todo match the delivery.
2. A state-bound `full-verify` receipt covers the authoritative impact-scoped ship/pre-merge set and fails closed to full-repo when scope is unprovable; only canonical `evidence-only artifact reconciliation` may supplement it.
3. Destructive actions preserve required typed confirmation; authority never broadens implicitly.
4. Closeout ordering is fail-closed: after the valid receipt, **automatically present the finishing skill's exact three-option menu in the same turn** when the closeout choice is unresolved. This menu is the active next-step reminder, not a user prompt to restart the workflow and not authorization. Resolve the choice before deployment handoff; show deployment handoff (branch + services + scripts) only for closeout choice `1` or an equivalent structured, current-cycle push authorization; never treat plan execution authorization or a generic handoff requirement as the closeout choice.
5. Use `sangfor-memory` only for artifact close, behavior/contract/deliverable change, or a verified reusable lesson.

An unchanged authorized push retry validates branch, HEAD/tree, clean worktree, target, receipt, handoff, and Memory gate with no Skill reload; any mismatch returns to first closeout.

## Invariants

- User/AGENTS/CLAUDE instructions outrank this Skill.
- Coordination profile changes ceremony, never engineering scope or verification.
- No code-first artifact backfill, silent verification omission, focused-only completion, unsafe destruction, or unauthorized push.
- Inline is default; subagents require independent work with clear benefit.
