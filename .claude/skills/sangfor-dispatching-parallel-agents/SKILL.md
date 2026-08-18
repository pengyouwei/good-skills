---
name: sangfor-dispatching-parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
---

# Dispatching Parallel Agents

## Core contract

Delegate one independently deliverable problem domain per worker. Delegation is a **task ownership transfer**, not a stream of controller-directed steps.

Keep lookup inline, along with short low-risk work, tightly coupled edits, and tasks whose state cannot be separated. Dispatch only when independence plus latency/context benefit exceeds startup and coordination cost.

## Model cost gate

No runtime price comparison. Prefer the **same model** as the parent session:

- **Default (no authorization needed):** platform `inherit`, omit `model`, or equivalent “same as parent.”
- **Any different model** (cheaper, same-tier, or more expensive) **requires explicit user authorization** before dispatch.
- **Session scope:** one explicit authorization in the parent session covers later workers in that same parent session until the session ends or the user revokes it. Do not re-ask every dispatch once authorized.
- Record the authorization basis on the first non-inherit dispatch; later dispatches may cite that session authorization.
- Platforms without a `model` parameter: do not request a different model than the parent session without the same authorization rule.

## Isolation

Every new worker starts without parent history:

- Codex: `fork_turns="none"`.
- Equivalent platforms: `fork_context=false` or their isolated mode.
- Never use full-history inheritance. If exact user wording matters, quote only the necessary passage in the task packet.

The worker does not reload the parent SOP, plan, Todo, Memory, or general Skill stack. The packet names any role Skill it needs.

## Task packet

Send the complete assignment once:

- observable outcome and logical task ownership;
- authoritative source contract and constraints;
- worktree/repository plus known entry points or Git range;
- impact-closure rule;
- supplied test route and full task verification;
- review-risk rule and authority to create a reviewer in the worker’s own task tree;
- pause conditions;
- terminal receipt shape.

Do not paste full chat history, plans, designs, diffs, or logs. Point to authoritative files when the worker must read them.

### Relevant scope is an impact closure

Named files are entry points, not an allowlist. The worker may inspect and change every task-relevant surface required for completeness, including callers/callees, reverse dependencies, same-domain siblings, tests, configuration, schemas/protocols, generated counterparts, runtime/deployment wiring, and documentation.

Pause with `attention_required` only when expansion reaches another live task’s ownership, needs a human decision/credential/authority, or changes the confirmed outcome. Broad exploration with no bounded deliverable stays inline.

## Worker-owned lifecycle

The worker owns investigation → implementation → tests → task-scope review → fixes → re-verification → terminal receipt. If independent review is required, the worker dispatches that reviewer inside its own task tree and closes Critical/Important findings before returning.

The controller does not repeat the worker’s investigation, implementation, tests, or local review while ownership is active. It coordinates ownership conflicts and later performs integration/full verification.

## Coordination

- Dispatch all independent packets once.
- Wait for completion or `attention_required`; do not poll commentary or request periodic status.
- Consume only terminal `completed`, `failed`, or `blocked` receipts.
- One bounded wait may cover multiple workers. Wait calls should scale with delegated tasks, not progress messages.
- A successful receipt moves directly to integration. Controller takeover is allowed after `failed`, or after an unrecoverable `blocked` result; cross-task defects remain owned by the global review/integration phase.

## Terminal receipt

Require:

- status: `completed | failed | blocked`;
- owned outcome and impact closure examined;
- changed files/behavior;
- verification commands and results;
- task-scope review and reviewer findings/fixes when applicable;
- open risks or exact blocker;
- commit SHA when authorized.

## Red flags

- Parent-history inheritance
- Unauthorized worker model different from the parent session
- File allowlists that prevent impact closure
- Controller `CONTINUE` messages between internal worker steps
- Poll/wait loops for commentary
- Controller redoing successful worker work before global review
- Multiple workers editing overlapping ownership without coordination
- Returning success before review findings are fixed and verification reruns
