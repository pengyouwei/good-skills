---
name: sangfor-test-driven-development
description: Use only when a production behavior slice has been classified test-first because failure-first evidence has material defect-discovery value; not for test-required, verification-only, or Skill-policy work
---

# Test-First Development

## Scope

Load this Skill only after the short SOP/plan classifier selects `test-first`. Do not load it merely to decide that TDD is unnecessary.

Every implementation slice uses one strategy:

| Strategy | Use when | Required evidence |
|---|---|---|
| `test-first` | A failure observed before implementation materially reduces ambiguity or regression risk | Failing behavior test → implementation → passing focused test |
| `test-required` | Product behavior changes, but the source contract and expected result are already explicit | Add/update automated tests and run them; failure-first is optional |
| `verification-only` | No new product behavior is introduced | Record and run deterministic lint/build/readback/visual/static verification |

`Verification-only` does not mean no verification. All strategies still run the task and full ship/pre-merge verification required by the plan.

## Select `test-first`

Use it for:

- a defect that needs a reproducing regression test;
- a new or unclear business branch, algorithm, validation/error behavior, or state transition;
- security, authorization, concurrency, consistency, migration, or data-transformation logic;
- a public compatibility contract whose intended behavior is not already pinned;
- a mixed or high-risk slice where the expected effect cannot be established confidently before implementation.

Do not require failure-first merely because a diff touches production, UI, configuration, or more than one file.

## Test-first loop

1. Write one focused behavior test from the confirmed requirement/source contract.
2. Run it and confirm it fails for the missing or defective behavior—not a typo or environment error.
3. Implement the smallest requirement-complete change.
4. Run the focused test and relevant nearby tests.
5. Refactor without changing behavior; keep tests green.

For a `test-first` slice, the test-path write precedes the first behavior-bearing production edit. If exploratory code already exists, treat it as a spike: do not present it as test-first evidence.

## `test-required`

Use when behavior changes but failure-first adds little information because the expected mapping is explicit, such as implementing a fully specified adapter, handler, serialization mapping, or existing-contract extension.

- Add or update automated tests that cover the changed behavior and important boundaries.
- Do not weaken assertions or change product behavior only to make tests pass.
- Run the affected tests and record actual output.
- No `tdd-skip`, deletion ritual, or mandatory observed RED is required.

## `verification-only`

Typical examples:

- Skill/process documentation and policy contracts;
- prose, comments, or i18n values with no behavior-bearing contract change;
- docs/config with no runtime effect;
- test-only changes that do not weaken assertions;
- generated-output synchronization;
- behavior-preserving mechanical refactors already covered by tests;
- presentation-only changes with no state, event, navigation, request, accessibility, or error semantics.

Record `Verification route: <exact command/readback/visual check>` before editing, then run it and record the result. File type alone never proves eligibility; classify by effect.

## Integrity and escalation

- A real behavior change always has automated tests unless the user explicitly accepts a named limitation.
- Unclear classification does not automatically force TDD: inspect the source contract and risk. Choose `test-first` only when failure-first adds material assurance; otherwise choose `test-required`.
- Explicit user/AGENTS/CLAUDE instructions may change test order, but never silently remove verification.
- Focused commands support iteration; they never replace the resolved full verification set.
- Existing failing tests, missing infrastructure, or unavailable runtime evidence are reported explicitly rather than relabeled as success.

## Completion receipt

Record:

- strategy and reason;
- changed behavior or proof of no new behavior;
- focused command(s) and result;
- test-first failure evidence only when that strategy was selected;
- full verification pointer/result.
