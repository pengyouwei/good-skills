# Defect analysis lenses (Phase 1 — `defect` work type)

## Purpose

During **Phase 1 — Analysis** for **`defect`** work (bugs, regressions, behavior that does not meet agreed expectations), use **five analysis lenses** to structure evidence, scope, and testable hypotheses before **Phase 2 — Technical approach** (fix design). Output stays in the **single** `design.md`.

This reference is **self-contained** in the skills tree. It does not name or require any external product or commercial tool.

## Relationship to `sangfor-systematic-debugging`

| | **defect-analysis-lenses** (this file) | **`sangfor-systematic-debugging`** |
|---|----------------------------------------|-------------------------------------|
| Role | What to **record** in Phase 1 of `design.md` | How to **execute** investigation in the workspace (repro, evidence, no fix before root-cause discipline) |
| When | While shaping the **written** analysis for approval | When **doing** hands-on debugging, tracing, and focused experiments |

Use **both** for non-trivial defects: run investigation per **systematic-debugging**, and **synthesize** into Phase 1 using the lenses below. Trivial defects may use a **short** Phase 1 with explicit N/A lines.

**`feature`** work uses **`multi-role-lenses.md`** for Phase 1, not this file. **`other`** uses `work-types.md` depth; borrow individual questions from this file only if helpful.

## The five lenses

### Lens 1 — Evidence and reproduction

*What we see, how we trigger it, and what proves it is real.*

- **Observed** vs **expected** behavior; **steps** to reproduce (or: intermittent — what is known about frequency and conditions).
- **Artifacts:** error messages, stack traces, log lines, metrics, request/correlation IDs, screenshots — enough for someone else to **verify** the same failure mode.
- **Environments** where it occurs (local, CI, staging, production) and **first known** occurrence if known.

### Lens 2 — Impact and blast radius

*Who and what is hurt, and how bad.*

- **Users, systems, or data** affected; **scope** of wrong behavior (one path vs widespread).
- **Severity signals:** data loss or corruption, **security** or **compliance** exposure, availability, financial or SLA impact — as applicable.
- For **production-impacting** issues, a **short timeline** (when detected, trend, mitigations in place) when facts exist; otherwise state **unknown** and the next step to learn.

### Lens 3 — Change surface and narrowing

*What changed, and how we shrink the search space.*

- **Recent** changes: deploys, config, dependencies, feature flags, migrations, infra.
- **Narrowing strategy:** which **subsystem or layer** the evidence points to; how to bisect (by time, commit, or component) **in principle** — without mandating a specific VCS command.

### Lens 4 — Root-cause hypothesis and disproof

*Falsifiable statements, not slogans.*

- One or more **clear** hypotheses: “We believe the cause is X because Y.”
- For each, what **evidence** would **disprove** it; what is already observed that **supports** or **weakens** the hypothesis.
- Separate **symptom**, **contributing factors**, and where possible a single **root cause** statement.

### Lens 5 — Verification and regression intent

*How we will know the bug is really dead.*

- **Pre-fix:** what **check** or **failing test** demonstrates the bug (or will be added).
- **Post-fix:** what must **pass** in test or staging/prod to accept the change.
- **Regression lock:** what automated or manual check prevents the same class of failure from returning (align with `sangfor-test-driven-development` / plan tasks later).

## When to lighten

| Situation | Expectation |
|-----------|-------------|
| **High-impact** production or data-integrity defect | **Cover all five** in substance in Phase 1. |
| **Small, local defect** (obvious one-line fix after quick repro) | **Short** Phase 1; per-lens **N/A** with reason is acceptable. |

## Recording

Under **Phase 1 — Analysis** in `design.md`, add a summary block (recommended for substantive defects):

```markdown
### Defect analysis (summary)

- **Evidence / repro:** …
- **Impact / blast:** …
- **Change surface / narrowing:** …
- **Hypothesis / disproof:** …
- **Verification / regression intent:** …
```

## Consistency

- Phase 1 (**defect analysis** lenses) is **what went wrong and what we think**; Phase 2 (**`technical-lenses.md`**) is **how we fix and operate** safely.
- A single `design.md` remains the only pre-plan artifact (`references/artifact-model.md`).
