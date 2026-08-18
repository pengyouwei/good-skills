# SOP coordination profile — engineering envelope first

## Purpose

Choose how much coordination ceremony a task needs without classifying the engineering delivery as small, light, minimal, or fast. The profile changes artifacts, todos, checkpoints, and orchestration only.

## Canonical terms

- Stable field: `SOP coordination profile: compact | standard`
- User-facing Chinese: `SOP 编排：紧凑 | 标准`
- `compact`: compact plan, three live todos, inline default, auto-execute after write
- `standard`: full lifecycle, full plan, risk-selected inline or subagent execution

Do not describe the task, delivery, implementation, technical scope, or verification as `minimal`, `light`, `精简`, or `快速`. A human request such as “精简 SOP 快速处理” means reduce coordination waiting, not reduce the result.

Only an explicit MVP or product-scope reduction decision may reduce the requested delivery; a coordination profile never implies one.

## Engineering envelope lock — before profile selection

Do not choose `compact` or `standard` at entry. First lock the engineering envelope with evidence:

| Envelope item | Required evidence |
|---------------|-------------------|
| Requested outcome | Observable result and acceptance boundary |
| Sibling surfaces | Check same-name, same-domain, parallel frontend/backend, list/count/export, or other sibling consumers; record included/excluded siblings |
| Source-of-truth contracts | Name the authoritative schema, API, config, data model, or product rule; consumer code and tests do not redefine an unverified source contract |
| Technical surfaces | Bound all files/services/data/configuration needed for a requirement-complete solution; do not impose a file or layer limit |
| Full verification set | Resolve `impact-scope` from the authoritative diff baseline and repository ownership/dependency/build graph, then derive the complete affected ship/pre-merge set; fail closed to the repository whole-repo set when scope cannot be proven |

If a material item cannot be locked, ask only for the real human decision or continue evidence gathering. Do not use `compact` as a substitute for discovery.

## Profile selection

After the engineering envelope is locked, choose `compact` only when every row passes:

| Check | Compact requirement |
|-------|---------------------|
| Outcome | One coherent outcome; sibling surfaces and source-of-truth contracts are resolved |
| Blast radius | Consumers are bounded; no shared/public contract or cross-service critical path |
| Risk | Failure is low impact and immediately visible; no trigger below |
| Reversibility | A small revert restores the prior state; no migration, irreversible write, or manual repair |
| Execution | No unresolved material product, architecture, ownership, or deployment decision |

Choose `standard` when any trigger applies:

- Authentication, authorization, security/privacy, secrets, money, billing, or compliance
- Schema/data migration, irreversible or bulk writes, consistency/concurrency, or incident remediation
- Public API, protocol, persisted format, permission model, or compatibility contract changes
- Cross-service critical paths, deployment/rollout behavior, runtime infrastructure, or difficult rollback
- Unbounded shared-library consumers, more than one independently shippable outcome, or unresolved material correctness/scope/data-integrity risk
- User-visible workflow changes with an unresolved product, safety, accessibility, localization, or error-recovery trade-off

“Few files”, “small diff”, local UI, docs/config extensions, or short duration never override a trigger. Classify files by effect.

## Non-degradation invariants

Both profiles preserve the same:

- Requirements and acceptance criteria
- Sibling-surface and source-of-truth discovery
- Architecture, frontend/backend/data/configuration boundaries, implementation size, and file count
- Three-tier test strategy (`test-first | test-required | verification-only`) and test integrity
- 100% file-scoped coverage for every changed production file, with the selected `test-first | test-required | verification-only` route recorded independently
- Full ship/pre-merge verification for production source changes
- Artifact alignment, review-risk escalation, deployment authorization, and memory capture-or-skip

Focused tests are valid during implementation. They never replace the resolved full verification set at completion or push. A targeted test plus build must not be relabeled `full-verify` when any command in the full set is missing or failing.

## Correction invalidation gate

On every user correction or newly discovered fact, invalidate the prior compact assessment and any verification receipt when it exposes one of these failures:

- An omitted sibling surface or independently observable result
- A mistaken or unverified source-of-truth contract
- An invented data-model, API, permission, or product concept
- A narrowed frontend/backend/data/configuration surface inferred from coordination wording
- A reduced, substituted, or relabeled full verification set

Before the next production edit:

1. Re-open the engineering envelope.
2. Update `design.md`, `plan.md`, and platform todos when the scope changed.
3. Reassess `compact | standard`; choose `standard` if a trigger or material uncertainty remains.
4. Replace invalid tests that encoded the mistaken assumption; observe a new RED only when the corrected slice is classified `test-first`.
5. Re-run the entire full verification set on the final delivery state.

Do not call this a “minimal correction”. A correction is evidence that the earlier completeness assessment failed.

## Compact coordination behavior

When `compact` is eligible:

- Use `Assess`, `Change`, and `Verify` live todos.
- Default to `sangfor-executing-plans` inline in the same session.
- Auto-lock an unambiguous new artifact path; still ask once when real history/choices exist.
- Auto-execute after the compact plan is saved and self-reviewed; no plan-approval checkpoint.
- Skip a worktree when the clean current workspace is safe and isolation was not requested.
- Use the same push-oriented closeout choice as `standard` unless the human already authorized it.

The three todos mean fewer coordination rails, not fewer implementation tasks or engineering surfaces.

### Compact artifact budget

Compact artifacts contain task-specific facts and reference global gates instead of copying them. Recommended limits are `design.md` ≤ 120 lines and `plan.md` ≤ 100 lines. When either limit is exceeded, record why the content cannot be referenced or why a standard profile is now required; never delete requirements, risks, source contracts, test routes, or the full verification set merely to meet the guide.

Prefer a short pointer to canonical test-strategy, review, verification, Memory, Todo, and deployment rules. Do not repeat global gate prose, generic examples, default pass-gate checklists, or platform mappings inside each compact artifact.

## Compact `plan.md` template

```markdown
# <Change> — Compact Coordination Plan

**SOP coordination profile:** `compact`
**Execute with:** `sangfor-executing-plans`
**Execution mode:** `inline` (default) | `subagent — <explicit request or special requirement>`
**Goal:** <one observable outcome>
**Engineering envelope:** <outcome; sibling surfaces; source-of-truth; technical surfaces; full verification set>
**Files:** <exhaustive create/modify list>
**Design:** `not required — no behavior/scope/contract change` | `<confirmed design.md>`
**Test strategies (plan-time):** `<slice> = test-first — <reason>` | `test-required — <contract + automated tests>` | `verification-only — <no new behavior + exact evidence>` *(one entry per implementation slice; only test-first loads the full TDD Skill)*

## Assess

- **Profile evidence:** <why compact is eligible after the engineering envelope lock>
- **Compact perspectives:** value/scope, engineering impact, user/DevEx impact, and failure visibility checked

## Change

- [ ] Implement the requirement-complete solution using the declared strategies. `test-first` records RED → GREEN; `test-required` adds/runs automated tests; `verification-only` records and runs deterministic evidence.
- [ ] Self-review the complete diff for sibling surfaces, source contracts, accidental runtime/contract impact, and correction invalidation triggers.

## Verify

- **Impact scope:** `baseline=<...>; direct-modules=<...>; transitive-modules=<reverse dependency closure>; affected-services=<...>; global-gates=<...>; excluded-services=<service + proof>; fallback=none | full-repo — <reason>` *(use repository/CI affected metadata; no direct-import guesses)*
- **Full ship/pre-merge command set:** `<exact command 1>`; `<exact command 2>` *(resolved from repository policy/CI/scripts; no subset or placeholder at execution time)*
- **Plan-delta evidence:** `<each changed production file → 100% scoped coverage command/report → selected test strategy → exact evidence>` *(coverage does not replace required runtime, integration, deploy, or cross-service evidence)*
- [ ] Run the resolved project full ship/pre-merge set for production source changes; every command exits 0.
- [ ] Confirm no standard trigger or correction invalidation appeared.
- [ ] Record artifact alignment, state-bound receipt, and `sangfor-memory` capture-or-skip.
```

No placeholder may remain at execution time. Every concrete implementation slice must appear in **`Test strategies (plan-time)`** before execution. Load `sangfor-test-driven-development` only for `test-first`. `sangfor-verification-before-completion` resolves compact-plan commands from the `## Verify` impact-scope and **Full ship/pre-merge command set** fields. Documentation-only changes use relevant content/lint/link checks rather than invented code coverage.

## Legacy compatibility — read only

Read existing history without rewriting it:

- `Plan depth: minimal` → `compact`
- `Plan depth: standard` → `standard`
- `SOP mode: light` → `compact`
- `SOP mode: full` → `standard`
- `Light-Assess / Light-Change / Light-Verify` → `Assess / Change / Verify`
- `SOP coordination profile: compact` → `compact`
- `SOP coordination profile: standard` → `standard`
- `Assess / Change / Verify` → `Assess / Change / Verify`

Legacy wording never authorizes a scope cut. New plans and substantive Addenda use only the canonical coordination-profile field.

## Red flags

- Selecting a profile before sibling surfaces or the source-of-truth contract are checked
- “It is compact, so frontend only / no table / one file / targeted tests are enough”
- Writing a test from an unverified consumer assumption
- Calling a subset `full-verify`
- Resolving impact from direct imports only, or skipping a service without ownership/dependency proof
- Keeping a compact receipt after a user correction changes the engineering envelope
- Treating a profile upgrade as failure rather than risk control

Any red flag means stop, reopen the engineering envelope, and reassess before editing production paths.
