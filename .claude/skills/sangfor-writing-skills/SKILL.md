---
name: sangfor-writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

# Writing Skills

## Core principle

Use **risk-scaled validation** for Skill changes. Every change is verified, but not every edit needs a failing baseline, subagent pressure scenario, or RED/GREEN ceremony.

Skill-policy/static contracts are owned here. Load `sangfor-test-driven-development` only when the same slice also changes software production behavior already classified `test-first`.

## Plan-review integration

When authoring `plan.md`, use `references/plan-review-perspectives-hub.md` for the mandatory work-type perspectives. This Skill does not duplicate that hub.

## Authoring contract

### Frontmatter

- `name`: letters, numbers, and hyphens only.
- `description`: starts with `Use when...`, states trigger conditions only, and does not summarize the workflow.
- Keep frontmatter under 1024 characters.

### Structure and token efficiency

- Put the decision and core contract early.
- Prefer in-place refinement over new sections.
- Keep frequently loaded Skill bodies short; move heavy references (roughly 100+ lines), templates, and reusable tools to focused files.
- Reference another Skill by name only when its trigger actually applies; never force-load broad background material.
- One precise example is better than several repetitive examples.
- Remove narratives, repeated global gates, obvious tool syntax, and redundant checklists.

Suggested budget: getting-started Skills under 200 words when practical; other frequently loaded Skills under 500 words; larger bodies require a clear routing reason.

## Validation selection

Choose the smallest method that can detect a wrong change:

| Change | Validation |
|---|---|
| Trigger/discipline/policy contract | Static assertion, focused scenario, or both |
| Reference/prose/metadata | Lint, link/readback, schema/frontmatter, and targeted content checks |
| Prompt/template | Representative input/output or contract-shape check |
| Script/tool shipped with the Skill | Execute focused functional tests plus syntax/lint |
| High-risk behavioral workflow | Scenario/pressure validation; use a subagent only when independence adds evidence |

A pre-change failing baseline is useful when proving an observed regression or preventing a subtle policy loophole. It is not mandatory for an obvious wording correction, contract alignment, metadata fix, or already-demonstrated session failure.

Do not manufacture a failure merely to label the work TDD. Verification after editing is valid when it directly exercises the changed contract.

## Editing workflow

1. State the intended observable behavior and affected Skill consumers.
2. Locate the narrow authoritative sections and existing verification.
3. Select and record the validation method.
4. Make the smallest requirement-complete edit.
5. Run focused validation.
6. Review discovery trigger, contradictions, token size, and cross-platform copies.
7. Run the repository’s required full verification before completion.

## Discovery quality

Descriptions answer only “when should this Skill load?”:

```yaml
# Good
description: Use when tests have race conditions, timing dependencies, or inconsistent results

# Bad: workflow summary encourages skipping the body
description: Use for async tests; wait for events, then retry three times
```

Use concrete user symptoms and domain terms. Avoid generic descriptions such as “helps with development.”

## Cross-references

- Required work: `**REQUIRED SUB-SKILL:** Use <skill-name>` only when its trigger is already satisfied.
- Optional/background material: plain name or focused reference pointer.
- Avoid `@` links that eagerly load large files.
- Do not restate another Skill’s full workflow.

## Quality checklist

- [ ] Trigger description is precise and does not summarize process.
- [ ] Main body contains the decision needed at load time.
- [ ] No duplicated global SOP/TDD/review/deployment prose.
- [ ] Validation method matches the change’s real risk.
- [ ] Focused validation passed with actual output.
- [ ] No new contradiction with entry, plan, worker, or platform rules.
- [ ] Token/line growth is justified; obsolete prose removed.
- [ ] Full repository verification passed.

## Deployment

For shared Skill or hook changes, use the repository installer for each active platform when it would change installed state, then compare copied pointer bodies/readbacks. A Skill symlink proves Skill-body freshness but does not prove Cursor/Copilot copied entry pointers are fresh.

Active platform installer/pointer verification is required whenever copied entry state changes.

Do not deploy unrelated dirty pointer/hook changes merely to refresh a symlinked Skill. Record the runtime readback and defer the copy step until the intended source state is isolated.

Commit/push only under the repository’s normal authorization and deployment-handoff rules.

## Red flags

- Mandatory subagent scenarios for every Skill edit
- Treating verification as optional because TDD was skipped
- Loading the production TDD Skill just to classify Skill documentation
- Copying complete plans, chats, or other Skills into the body
- Expanding the Skill because “more detail is safer”
- Updating the source while leaving active copied entry pointers stale
