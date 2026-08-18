---
name: sangfor-subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

## Core contract

Assign each independently deliverable plan unit to one isolated worker. The assignment is a **task ownership transfer**: the worker owns investigation → implementation → tests → task-scope review → fixes → re-verification → terminal receipt.

Use this workflow only when delegation has a clear context or latency benefit. Lookup, short low-risk work, tightly coupled edits, and work requiring full session context stay inline with the controller.

## Preconditions

- The confirmed design/plan and platform Todo already exist.
- The plan selects this Skill and defines separable logical ownership.
- The controller can create a self-contained task packet with an authoritative source contract, provided test strategy, impact-closure rule, verification set, and pause conditions.
- Overlapping write ownership is resolved before dispatch.

Workers do not reopen `use-sangfor-sop`, Path/Status, platform Todo, planning, or Memory. The controller retains lifecycle state, integration, full verification, and delivery authorization.

## Model cost gate

Follow `sangfor-dispatching-parallel-agents` **Model cost gate**: default same model/`inherit`; any different model needs user authorization; one authorization covers the rest of the parent session.

## Context isolation

Every fresh implementer/reviewer uses Codex `fork_turns="none"` or the platform’s `fork_context=false`/isolated mode. Full parent history is never inherited. Quote only indispensable user wording in the packet.

Do not compensate for an unclear assignment with more history. If complete system/session context is genuinely required, keep the task inline.

## Ownership packet

Send the assignment once:

- outcome and included plan Tasks;
- logical ownership and known entry points/Git range;
- authoritative requirements/source contract and constraints;
- impact closure: callers/callees, reverse dependencies, siblings, tests, config, schemas/protocols/generated counterparts, runtime/deploy wiring, and docs as relevant;
- provided test strategy and exact task verification;
- review-risk triggers and permission to dispatch a reviewer in the worker’s own task tree;
- `attention_required` conditions;
- terminal receipt fields and commit authority.

Paths are discovery anchors, not a file allowlist. The worker may read and change any task-relevant surface needed for requirement-complete delivery. It pauses only for an ownership collision, missing human decision/authority/credential, changed outcome, or unrecoverable environment blocker.

## Worker-owned execution

The worker:

1. determines the complete impact closure;
2. executes the provided test strategy without reloading planning or TDD merely to reclassify it;
3. implements the complete owned outcome;
4. runs focused and task-level verification;
5. reviews specification, quality, scope, and diff;
6. when risk requires independence, dispatches one isolated reviewer in its own task tree, fixes Critical/Important findings, and rechecks affected dimensions;
7. returns only `attention_required` or a terminal receipt.

The worker may internally sequence multiple coupled plan Tasks in its owned unit. It does not stop for controller approval between them.

## Controller behavior

- Dispatch each ownership packet once.
- Do not poll commentary, ask for periodic status, or issue step-by-step continuation messages.
- Use one bounded terminal wait for one or several active workers.
- On `attention_required`, provide only the missing decision/context and let the same worker resume.
- Consume terminal `completed`, `failed`, or `blocked` receipts.
- A successful result means the controller must not redo investigation, implementation, tests, or task review before global integration/review.
- Controller takeover follows `failed`; for `blocked`, first resolve the blocker and let the worker resume when possible. Take over only when the original worker cannot continue.
- Cross-task findings discovered during whole-scope review belong to integration/global review, not retroactive controller duplication of successful local work.

## Terminal receipt

Require:

- `Status: completed | failed | blocked`
- owned outcome and impact closure examined
- changed behavior/files
- verification commands/results and test-order evidence when applicable
- self-review plus reviewer findings/fixes when applicable
- open risks or exact blocker
- commit SHA or `none`

A `completed` receipt must be sufficient for the controller to integrate and run the repository’s full verification without reading worker commentary history.

## Review routing

Default-risk work uses worker self-review. High-risk or explicitly required independent review is worker-owned: use `sangfor-requesting-code-review` with isolated context and `REPORT_MODE: minimal`. The worker closes findings before its terminal receipt.

The controller may run the single optional whole-scope review only after all delegated ownership units complete, when aggregate cross-task risk warrants it.

## Failure and takeover

- `attention_required`: missing decision/context/authority; not terminal.
- `failed`: worker exhausted its in-scope remedies and reports evidence; controller takeover is now allowed.
- `blocked`: external/environmental blocker; resume the same worker after resolution when possible.

Never silently ignore a failure, spawn duplicate implementers on the same ownership, or repair a successful worker’s task in parallel.

## Red flags

- `fork_turns` other than `"none"`
- Full plan/design/chat pasted into the packet
- Named paths treated as the complete scope
- Controller polling or approving internal steps
- Worker returning before required review/fixes/re-verification
- Controller redoing successful worker work before global review
- Independent workers editing overlapping ownership

## Conditional integrations

- `sangfor-using-git-worktrees`: only for user-requested isolation, dirty unrelated state, or documented collision risk.
- `sangfor-requesting-code-review`: worker-owned high-risk review or controller-owned single whole-scope review.
- `sangfor-finishing-a-development-branch`: controller closeout only; never a worker’s delegated delivery authority unless explicitly included.
