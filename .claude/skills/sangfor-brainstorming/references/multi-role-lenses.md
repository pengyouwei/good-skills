# Multi-role lenses (requirements analysis, Phase 1)

## Purpose

During **Phase 1 — Analysis** for **`feature`** work, use **three lenses** to stress-test the requirements before locking **`## Specification (SDD)`** and **Phase 2 — Technical approach**. Each lens is a *stance*: ask what that role would challenge, answer or defer with explicit assumptions, and fold the result into the **single** `design.md` (no separate "side" spec file).

Phase 1 stays in a **product / PM voice**. Engineering participation in Phase 1 exists to **prevent over-complex product scope**, not to author technical design content here.

This reference is **self-contained** in the skills tree. It does not name or require any external product, plugin, or marketplace.

## When to apply

| Situation | Expectation |
|-----------|----------------|
| **Substantive `feature`** (multi-sprint, cross-team, new user-facing flow, material risk) | **Run all three lenses** in dialogue, then **summarize** in Phase 1 (see [Recording](#recording)). |
| **Small, localized `feature`** (single component, clear scope) | **Light pass**: at minimum, skim the lenses; if a lens has nothing to add, state **lens: N/A — (reason)** in Phase 1. |
| **`defect`** | Use **`defect-analysis-lenses.md`** for Phase 1, not this file. |
| **`other`** | Lenses are **not** the default; use the branch-specific questions in `work-types.md` instead. (You may borrow individual questions from multi-role or defect lenses if useful.) |

## The three lenses

### Lens A — Product / value

*Challenges: why this, for whom, and what “good” means.*

- What problem is solved, and for which **users or consumers**?
- What is **in scope** vs **explicitly out of scope** (non-goals)?
- What are **success criteria** that are observable or testable (avoid only vague adjectives)?
- What is the **smallest** valuable slice (MVP mental model) if delivery must be split?
- What would make us **not** build this (kill criteria)?
- Which **product approaches** (2–3 when meaningful) compete on value slice / journey / rollout framing—and which do we recommend?

### Lens B — Engineering / delivery (guardrail only)

*Challenges: will this product design force unjustified complexity or undeliverable scope — **without** writing the technical design.*

**Why engineering joins early:** to stop product from locking overly complex requirements—not to draft architecture in Phase 1.

Ask and record as **short guardrails** in business language:

- What **hard constraints** bound the product choice (timebox, team capacity, platform policy, data residency, compliance)—stated as limits on *what we may promise*, not as a build plan?
- Which product options are **too complex / too broad** for this slice, and what **simpler product shape** remains acceptable?
- What **dependencies or unknowns** would make a product promise unsafe until Spike / staged product rollout (still product-facing: “we cannot promise X until Y is known”)?
- What **debt or shortcuts** are explicitly deferred as product/ops follow-ups (owner), without naming modules or APIs?

**Forbidden in Phase 1 under this lens (move to Phase 2):** architecture, component maps, API/schema design, file paths, script/library selection, deployment topology diagrams as primary content, or “technical approaches” trade-offs.

### Lens C — Design / experience

*Challenges: will people understand and trust it; does it match how the product works today.*

- What is the **primary** user path; what are **error**, **empty**, and **loading** states (describe outcomes, not widgets/components)?
- What **accessibility, language, and consistency** expectations apply (within project norms)?
- If UI changes: what would a **confused** user do; how do we prevent silent failure?
- If no UI: what is the "experience" of **APIs, CLIs, or operations** (clarity, defaults, help)—still outcome language, not interface specs (those belong in Phase 2 / SDD contracts)?

## Dialogue vs document

- **In dialogue:** still prefer **one focused question at a time** (per `sangfor-brainstorming` / `SKILL.md`); you may **bundle** a lens into a few passes rather than 30 isolated turns.
- In **`design.md`:** do not paste raw Q&A. **Synthesize** decisions, open questions, and N/A for each lens. Keep Phase 1 free of implementation prose.

## Recording

Under **Phase 1 — Analysis** in `design.md`, you may add a short subsection (recommended for substantive features):

```markdown
### Product approaches

1. **…** — …
2. **…** — …
3. **…** — …
**Recommendation:** …

### Multi-role challenge (summary)

- **Product / value:** [decisions, trade-offs, non-goals]
- **Engineering / delivery (guardrails):** [complexity vetoes, hard limits on promises — no implementation]
- **Design / experience:** [UX/API experience expectations in outcome language]

**Lenses skipped or N/A:** [if any, with reason]
```

Trivial work may use one line: `Multi-role lenses: N/A (bounded scope, no new UX or cross-system risk).` and `Product approaches: N/A (single product shape already locked).`

## Consistency

- A single **`design.md`** file remains the **only** approved pre-plan artifact (`references/artifact-model.md`).
- Multi-role work **feeds** Phase 1; it does **not** replace **Phase 2** or the transition to `sangfor-writing-plans`.
- **Product approaches** live in Phase 1; **technical approaches** live in Phase 2 (`technical-lenses.md`) — complementary, not duplicate.
- **Phase 2** engineering depth uses **`technical-lenses.md`** (boundaries, data, operations, security) — do not dump that content into Phase 1 by renaming it “analysis.”
