# SDD in `design.md` — recommended strictness

**Purpose:** Embed **Specification-Driven Development** in the **same** `design.md` as Phase 1 / Phase 2 (**no second artifact name**). This file is the **self-review** and **human-decision** gate for whether the spec is concrete enough to plan and implement.

**Canonical skeleton:** `artifact-model.md` → **Document skeleton (design.md)**.

## RFC 2119 language

Use **MUST**, **SHOULD**, **MAY** (capitalized) for normative requirements in **`## Specification (SDD)` → Requirements**. Plain prose is fine for analysis in Phase 1; **numbered requirements** (`REQ-001`, …) SHOULD use RFC 2119 prefixes so priorities are unambiguous. Prefer **observable outcomes**; avoid encoding a chosen build path (module names, scripts, topology) into REQ wording—that belongs in **Phase 2**.

## Traceability (recommended strictness)

- **Every MUST** maps to **at least one** **Acceptance criterion** (`AC-001`, …). The AC MUST be **checkable** (test, observable behavior, or explicit artifact).
- **SHOULD** items SHOULD either map to an AC or carry an explicit **deferral** note under **Open questions** or **Decisions** (why deferral is acceptable).
- **MAY** items MAY omit AC unless delivery depends on them.

## Scope

- **In scope** and **Out of scope** MUST be explicit (bullets or short paragraphs). “Everything else is out” is OK if **Out of scope** names the likely misunderstandings.

## Edge cases and assumptions

- List **edge cases** that affect behavior or APIs (empty input, duplicates, permission denied, partial failure, idempotency).
- List **assumptions** that are not yet proven; unresolved assumptions MUST appear in **Open questions** or carry explicit risk acceptance in **Decisions**.

## Ingest / sync / snapshot persistence (when applicable)

If the change **consumes messages or batches** and writes **entity rows** (UPSERT/DELETE by natural key, not append-only events):

- **MUST** document **ingest volume** vs **persisted entity count** per **`../references/ingest-sync-operational-metrics.md`** §1–2.
- **MUST** include AC that upstream/ops can verify without equating the two totals.
- **Edge cases:** duplicate natural key in one batch (last-wins), cross-batch upsert same key, delete-after-upsert, empty key skip.

## Non-functional requirements (NFRs)

When the change touches runtime, data, security, UX performance, or operations: include **NFR** bullets (latency budgets, retention, authz model, logging/metrics **SHOULD** be named where relevant). Trivial **other** work MAY use one NFR line (“no new SLO”) if true.

## Interfaces and contracts

When there are APIs, events, schemas, or wire formats: **Phase 2** (or **Interfaces and contracts**) MUST name **errors**, **versioning**, and **compatibility** at least at the level the implementer needs (even if “no breaking change to existing endpoint X”).

---

## Strictness by `Work type`

| Work type | Specification (SDD) depth |
|-----------|---------------------------|
| **`feature`** | Full: Scope, numbered REQ with RFC 2119, AC table/list with REQ traceability, edge cases, NFRs when applicable, interfaces when applicable. |
| **`defect`** | Full for **expected vs actual** and **fix verification**: REQ/AC focused on corrected behavior and regressions; root-cause summary lives in Phase 1 / defect lenses as today. |
| **`other`** | **Concise but not empty:** Scope In/Out (can be short), at least **one** MUST or explicit success statement, **one or more** AC lines that define “done,” and **Decisions** or **Open questions** if anything is informal. |

---

## Self-review gate (agent — item 8 in `sangfor-brainstorming`)

Before running the design confirmation gate, confirm **all** applicable rows:

| # | Check |
|---|--------|
| 1 | **`## Specification (SDD)`** exists with **Scope** (In/Out). |
| 2 | **Requirements** use **REQ-…** ids and **MUST/SHOULD/MAY** where normative. |
| 3 | **Every MUST** has **≥1** corresponding **AC-…** (or explicit MUST removal / downgrade with rationale in **Decisions**). |
| 4 | No **TBD/TODO** left for decisions that block implementation or acceptance. |
| 5 | **Edge cases** or explicit “none material” with one-line justification. |
| 6 | **Internal consistency:** Phase 2 approach matches REQ/AC; no contradictory MUSTs. |
| 7 | **Diagram:** Non-trivial or ambiguous designs per existing brainstorming rule; else N/A with one-line justification in spec or here. |
| 8 | **Interfaces:** If APIs/events/schemas exist, contracts subsection present; else explicit “no external contract change.” |

Fix gaps in `design.md` and commit. Then classify residual items: if there are **no human decision items**, record `Design confirmation: self-reviewed — no human decision items` and invoke **`sangfor-writing-plans`** in the same turn for either coordination profile.

---

## Human-decision gate (item 9)

Do **not** ask for a general document review after self-review. Stop only when the committed spec still contains a decision that changes delivery and cannot be safely resolved from the request, repository, or existing instructions, or when the user explicitly requested a review stop.

Human decision items include:

1. competing **Scope** In/Out outcomes;
2. materially different product/technical trade-offs;
3. residual-risk acceptance, missing authority/credential, or irreversible/external action.

Ask one focused question naming the decision and delivery impact. After the answer, update and re-run self-review. Standard coordination, document length, or a newly committed file are not decision items.

---

## Relationship to `plan.md`

**`sangfor-writing-plans`** assumes this gate passed: either human decision items were resolved, or the committed design carries the self-reviewed auto-advance audit line. The plan traces to **`design.md`**; do not duplicate REQ/AC tables in `plan.md` unless team policy requires a summary line.
