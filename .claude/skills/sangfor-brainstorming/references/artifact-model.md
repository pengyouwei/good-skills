# Artifact model (single file, two phases)

## Decision (this repository)

- **One file per topic** (per `frontend` / `backend` area): **Phase 1 — Analysis**, **`Specification (SDD)`**, **Phase 2 — Technical approach** in the same document. Do **not** add a second parallel naming scheme in this repository.
- **Addendum (same `design.md`):** On a **Locked** path with a committed `design.md`, a new slice in the **same** requirement/area may be recorded as a **supplement** in that file (not a second parallel artifact name). **sangfor-writing-plans** is satisfied for the planned work when **Phase 1**, **`Specification (SDD)`**, and **Phase 2** cover that work (original and/or supplement). **Procedure and when to run a full new brainstorm:** see **Locked path: design and plan addendum** below.
- Every implementation topic uses the same `design.md` file shape, including work type **`other`**. For trivial chores, the file may be very short, but do **not** replace it with a thread-only summary when the work changes code, config behavior, runtime behavior, or delivery behavior.

## Locked path: design and plan addendum

Use this **instead of a full net-new** `sangfor-brainstorming` pass when **all** of the following hold:

- **Path** is **locked** (`doc_root` / `iteration` / `requirement` / `area` are fixed per **`use-sangfor-sop`**, not `pending`).
- A **`design.md`** exists at the canonical path and is **committed** (baseline for that requirement/area).
- The work is a **further slice** in the **same** requirement/area (e.g. performance, logging, a follow-on feature), not a different `requirement` folder—unless the user re-locks a **new** path.

**Then:**

1. **Append** a **supplement** section to the **same** `design.md` (clear title, date, **Work type** if it changes). Include **Phase 1 — Analysis**, **`Specification (SDD)`** (for the slice; depth per **`sdd-design-checklist.md`**), and **Phase 2 — Technical approach** for the **new slice** only. Do not replace the whole file unless the user approves a rewrite.
2. **Extend** the **same** `plan.md` with new task(s) / checkboxes. Keep the plan’s **Design:** line pointing at that `design.md`. Set **Design confirmation:** and dates per **sangfor-writing-plans**.
3. **Execute, verify, and** complete required design/plan updates the same way as the main SOP—**do not** treat addendum work as “docs optional.” If the slice changes **ingest volume vs persisted count** semantics, update SDD per **`../../references/ingest-sync-operational-metrics.md`**.

**When to run a full new** `sangfor-brainstorming` (new `design.md` in a new requirement, or full rewrite): new `requirement` segment, user explicitly asks for a new design, or the change is not a bounded add-on to the locked spec.

**Do not** invent a second official route that skips path confirmation or **Locked** / **pending** rules. If path is **not** **locked**, stay on **`Path: pending`** in **`use-sangfor-sop`** until it is **locked** before you commit addendum + code for that scope.

## Where files live (canonical)

**Entry contract:** The concrete values for `doc_root`, `iteration`, `requirement`, and area(s) are **locked in session** via **`use-sangfor-sop`** (see **Paths** and **Copy-paste** — **auto Locked** when no related history, else one **Ask** menu + **Locked**; if artifacts are not edited in a turn, use **context-only Locked** with canonical paths, never a Path of **`n/a`**). Downstream skills only use the agreed path—no silent defaults for missing segments.

All **business deliverables** for a requirement go under the **document repository** (or a folder inside the product repo) with this structure:

```text
{doc_root}/{iteration}/{requirement}/{frontend|backend}/<filename>.md
```

| Segment | Meaning |
|--------|--------|
| **doc_root** | Agreed in session: from `use-sangfor-sop` / `artifact_path`, an explicit user path, or `CLAUDE.md` / `AGENTS.md`. |
| **iteration** | Sprint or iteration folder (e.g. `2026-04-s1`). |
| **requirement** | One folder per requirement or work item (e.g. `order-batch-export`). |
| **frontend \| backend** | The area in scope. Full-stack: you may have both `.../frontend/design.md` and `.../backend/design.md`. Single-side: only that area. If work is not really split (e.g. shared infra), default to **`backend`** unless the team says otherwise. |
| **<filename>.md** | See file roles below. |

**Examples**

- `design.md` (single file, two phases): `.../order-export/backend/design.md`
- `plan.md`: `.../order-export/backend/plan.md`
- Same requirement, frontend in scope: `.../order-export/frontend/design.md` (frontend only; align with backend `design.md`)

**This skills tree** is under `.claude/skills/`. It does **not** host your team’s per-iteration design/plan **business** files—those live under the agreed `doc_root` (see **Localization** for optional non-English literals). **Code review** does not add a default file under that tree: use **`sangfor-requesting-code-review`** with the **`code-reviewer.md`** subagent template (checklist and output live there, upstream-style).

## File names (canonical in these skills)

| Role | Producing skill | File name |
|------|-----------------|-----------|
| **Design** (P1 + P2, one file) | `sangfor-brainstorming` | **`design.md`** |
| **Plan** (executable tasks) | `sangfor-writing-plans` | **`plan.md`** |
| **SOP lifecycle** (full workflow) | `use-sangfor-sop` + `sangfor-writing-plans` | **`## SOP lifecycle envelope`** inside **`plan.md`** — see `sangfor-writing-plans/references/sop-lifecycle-envelope.md` |
| Progress | `sangfor-executing-plans` | Checkboxes **inside** `plan.md` (lifecycle + inner tasks) — do not add a second “execution log” file unless the project requires it. Session todos mirror lifecycle before `plan.md` exists. |
| Code review (no default doc file) | `sangfor-requesting-code-review` | Subagent from **`sangfor-requesting-code-review/code-reviewer.md`**; not a separate checklist under `doc_root` unless the project requires one. |

## Localization (optional, same structure)

If your org uses **non-English** directory or file **literals** (e.g. localized area folder names or other aliases), the **hierarchy is unchanged** — only the final path strings differ. Resolve them from `artifact_path`, `CLAUDE.md` / `AGENTS.md`, or your documentation policy. This tree uses **`design.md`** + **`plan.md`**.

**Artifact body language (human review):** Resolve locale per **`artifact-locale.md`**; record **`Document language:`** in `design.md` and `plan.md` headers. Localize reviewer-facing prose; keep mandatory **English section headings** and SOP field keys so skills can parse files.

## Document skeleton (design.md)

**Phase perspective (mandatory):**

| Section | Reader stance | Approaches | Engineering role |
|---------|---------------|------------|------------------|
| **Phase 1 — Analysis** | Product / value (PM) | **Product approaches** (scope, value slice, journey, MVP vs later) — see `work-types.md` | Early engineering joins as a **guardrail** against over-complex product scope — **not** to write implementation, architecture, modules, APIs, or file paths here (`multi-role-lenses.md` Lens B) |
| **Specification (SDD)** | Product↔engineering contract | — | Observable outcomes only; avoid encoding a chosen tech build path into REQ wording |
| **Phase 2 — Technical approach** | Engineering | **Technical approaches** (how to build the locked product slice) — see `technical-lenses.md` | Full depth: boundaries, data, ops, security |

Order: lock **product approaches** → write **SDD** → lock **technical approaches**. A technical choice must not silently widen product scope; if it would, return to Phase 1.

**Specification-Driven Development (SDD)** lives in the **same file**: after Phase 1 analysis, add **`## Specification (SDD)`** before Phase 2. Normative requirements use RFC **2119** keywords (**MUST** / **SHOULD** / **MAY**) with **`REQ-…`** ids; **`AC-…`** acceptance criteria trace to MUSTs. Recommended completeness and self-review: **`sdd-design-checklist.md`**.

```markdown
# <Title>
**Work type:** `feature` | `defect` | `other`
**Document language:** `zh-CN` | `en` | …  *(per `artifact-locale.md`)*
**Date:** YYYY-MM-DD
**Path context:** doc_root / iteration / requirement / frontend|backend  (for discoverability)

## Phase 1 — Analysis
<!-- Product/PM voice: goal, users, value, in/out, success criteria, non-goals -->
<!-- Product approaches (2–3) + recommendation — work-types.md -->
<!-- feature: Multi-role challenge (summary) — multi-role-lenses.md; Engineering = guardrails only -->
<!-- defect: Defect analysis (summary) — defect-analysis-lenses.md -->
<!-- Forbidden in Phase 1 body: modules, APIs, file paths, script/component selection, architecture diagrams as the main content -->

### Product approaches
<!-- 2–3 options: what/for whom/value slice — not how to build -->

## Specification (SDD)
<!-- Recommended strictness + REQ/AC traceability: sdd-design-checklist.md -->

### Scope
**In scope:** …
**Out of scope:** …

### Requirements
<!-- REQ-001: MUST … — REQ-002: SHOULD … — use RFC 2119 prefixes; observable outcomes, not build path -->

### Acceptance criteria
<!-- AC-001 … maps to REQ-… — each MUST has ≥1 AC -->

### Non-functional requirements
<!-- When applicable: performance, security, reliability, observability (observable language) -->

### Edge cases, constraints, assumptions
<!-- Or explicit "none material" + one-line why -->

## Phase 2 — Technical approach
<!-- Engineering voice; Technical approaches (2–3) + recommendation — technical-lenses.md -->
<!-- optional "Technical lens summary" per technical-lenses.md -->

### Technical approaches
<!-- 2–3 options: how to build the locked product slice — not re-litigating product scope -->

### Interfaces and contracts (when applicable)
<!-- APIs, events, schemas, errors, compatibility; or "No external contract change" -->

## Decisions

## Open questions
```

**`sangfor-writing-plans`** and **`sangfor-executing-plans`** require **Phase 1**, **`Specification (SDD)`**, and **Phase 2** in **`design.md`** for implementation work (depth scales by **`Work type`** — see **`sdd-design-checklist.md`**). **`feature`** and **`defect`** normally need full detail; **`other`** may be concise per the checklist but **not** empty of acceptance-shaped content. **`plan.md`** must include **`Design:`** pointing at that `design.md`.

## Plan document header

In `plan.md`, the `**Design:**` line must give the **absolute or repo-relative** path to `design.md` under the same iteration / requirement / area, or a clearly linked equivalent. **Design confirmation:** records either the resolved human decision basis or `self-reviewed — no human decision items` before planning.

**Execution binding:** `**Execute with (REQUIRED):**` and **`## Pass gate (implementation tasks)`** live in the plan header (once). **`## SOP execution envelope`** holds Task 0 + closing tasks. Implementation tasks reference the default Pass gate or declare **task-specific** extras only — per **`sangfor-writing-plans/references/plan-execution-envelope.md`**.
