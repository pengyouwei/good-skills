# Technical lenses (Phase 2 — Technical approach)

## Purpose

During **Phase 2 — Technical approach**, use **four engineering lenses** to make the design explicit enough for planning and review: boundaries, data, operations, and security. Output stays in the **single** `design.md` (under **Decisions** and Phase 2 prose). This file is **self-contained**; it does not require external tools, brands, or diagramming stacks.

**Prerequisite:** Phase 1 has locked the **product** slice (including **product approaches**). Phase 2 starts with **technical approaches** (how to build that slice)—do not re-litigate product scope here; if a build option forces a bigger product promise, return to Phase 1.

## When to apply

| Work type / situation | Expectation |
|------------------------|------------|
| **`feature`** (substantive) | **Technical approaches** (2–3 when meaningful) + **all four lenses** in dialogue or in the written Phase 2, then **summarize**; diagrams optional (Mermaid, ASCII, or links). |
| **`feature`** (small / localized) | **Light pass**; for any lens with nothing material, one line: `Technical lens: N/A — (reason)` under Phase 2 or in a short summary block. Technical approaches may be one line or N/A. |
| **`defect`** | Focus lenses on **fix scope**, **blast radius**, **data/migration** if any, **regression/verification**; skip pure product UX unless the bug is UX. |
| **`other`** (refactor, tooling, ops) | Emphasize **Boundaries**, **Data**, and **Ops**; **Security** when relevant. |

## Technical approaches (Phase 2)

Before or alongside the four lenses, propose **2–3 technical approaches** when meaningful:

- Compare **build** options (reuse vs new component, sync vs async, decomposition), not product MVP vs fuller scope (that belongs in Phase 1).
- Recommend one option with reasoning; record rejected options briefly.
- Under *collapsed dialogue*, include them in Phase 2 only if the user has seen/confirmed them.

```markdown
### Technical approaches

1. **…** — …
2. **…** — …
3. **…** — …
**Recommendation:** …
```

Trivial work: `Technical approaches: N/A (single obvious build path under locked product slice).`

## The four lenses

### Lens 1 — Boundaries and interfaces

*What are the system edges, who calls whom, and what contracts apply.*

- **Scope in code:** modules, services, or packages touched; what is explicitly **out of scope**.
- **External systems:** APIs, events, queues, webhooks, third-party deps — **ownership** and **failure** of each hop.
- **Interface shape:** if APIs or public surfaces change, name **versioning or compatibility** expectations (not full spec here unless small).
- **Decomposition fit:** does this match the chosen **technical approach**; which boundaries stay stable for testing?

### Lens 2 — Data and consistency

*What state exists, who writes it, and what consistency the user/operator can rely on.*

- **Data stores** touched (DB, cache, object store, file); **read/write** paths and **migrations** if any.
- **Consistency model:** strong vs eventual; **idempotency** and **duplicates** for retried work.
- **Backfill or dual-write** phases if the change spans releases.

### Lens 3 — Operations and observability

*How to deploy, see problems, and roll back.*

- **Deploy / release** cadence: feature flag, canary, or all-at-once; **rollback** path.
- **Observability:** metrics, logs, traces, alerts — what proves the change is **healthy** in production.
- **Runbooks** or on-call: only as much as the change demands (one paragraph often enough).

### Lens 4 — Security and compliance

*Trust boundaries, authz, and sensitive data.*

- **AuthN/AuthZ** changes: who can trigger what; **principle of least privilege**.
- **Data classification:** PII, secrets, audit logs; **encryption in transit/rest** if relevant.
- **Threat posture:** only **high-signal** items for the stack (e.g. injection, SSRF, confused deputy) — not a full ad-hoc audit template.

## Dialogue vs document

- Synthesize in Phase 2: **prose** first; add **one diagram** only if it prevents ambiguity.
- **Decisions** in `design.md` should list **D1, D2, …** with **status** (see `sangfor-brainstorming` / `SKILL.md`); link trade-offs to lenses when helpful.

## Recording

Under **Phase 2 — Technical approach** in `design.md`, for non-trivial work, you may add:

```markdown
### Technical lens summary

- **Boundaries / interfaces:** …
- **Data / consistency:** …
- **Operations / observability:** …
- **Security / compliance:** …

**Lenses N/A:** [with reason, if any]
```

## Consistency

- **Phase 1** for **`feature`**: **multi-role** lenses + **product approaches** (**why / what**). For **`defect`**: **defect-analysis** lenses in `defect-analysis-lenses.md` (**evidence, impact, hypothesis**). **Phase 2** (this file) is **technical approaches** + **how** at engineering depth. They must **not** contradict; if they conflict, resolve in dialogue before committing `design.md`.
- Do **not** put technical approaches or architecture prose into Phase 1. Engineering’s early Phase 1 role is **guardrail only** (`multi-role-lenses.md` Lens B).
- A single `design.md` remains the only pre-plan artifact for this path (`artifact-model.md`).
