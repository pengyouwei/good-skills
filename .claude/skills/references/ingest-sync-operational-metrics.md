# Ingest / sync: operational metrics vs persisted state

**Purpose:** Generic SOP for MQ/Kafka/batch ingest, snapshot UPSERT, and ETL-style persistence. Prevents “upstream pushed N rows but DB only has M” false defects and doc drift after code-first delivery.

**When this applies:** Any feature where external systems report **message count**, **event count**, or **payload row count**, and the store holds **entity snapshots** keyed by a stable id (UPSERT/DELETE, not append-only event log).

---

## 1. Two metric families (MUST document in `design.md`)

| Family | Examples | What it measures |
|--------|----------|------------------|
| **Ingest volume** | MQ messages consumed, JSON array elements, `batch_done.rows`, bytes | How much traffic was **processed** |
| **Persisted entities** | `COUNT(*)`, `COUNT(DISTINCT natural_key)` | How many **distinct business keys** exist after dedupe + deletes |

**Rule:** These numbers are **not required to be equal**. Treating them as the same is a specification bug, not an implementation bug.

**Design (SDD) MUST include:**

- **REQ:** Define the **natural key** (e.g. primary key) and persistence mode (**snapshot UPSERT** vs **append-only log**).
- **REQ:** State what **`COUNT(table)`** represents (distinct entities vs events).
- **AC:** After a full ingest test, `COUNT(*) = COUNT(DISTINCT natural_key)` when the schema enforces uniqueness.
- **AC:** Reconciliation formula documented (see §2).

Optional: a short **`data-reconciliation.md`** (or SDD subsection) beside `design.md` when ops or upstream will compare numbers.

---

## 2. Reconciliation formula (checkable)

For snapshot ingest with upsert + delete:

```text
SUM(ingest_rows) ≈ SUM(upsert_candidates) + SUM(delete_candidates)   # processing accounting
COUNT(persisted)  = distinct entities after all ops                   # NOT equal to SUM(ingest_rows) when duplicates or deletes exist
```

Agent/human verification MUST use **both** sides. Passing ingest accounting but “wrong” `COUNT(*)` may still be **correct** if upstream compared event rows to entity count.

---

## 3. `plan.md` — optional body section

When ingest/sync scope applies, add **`## Operational metrics & reconciliation`** (once; tasks reference it). Template:

```markdown
## Operational metrics & reconciliation

| Metric | Source | Expected relationship |
|--------|--------|------------------------|
| Ingest rows | logs / queue depth / upstream | SUM per full test run |
| Upsert / delete | handler batch summary fields | upsert + delete = ingest rows (no silent drops) |
| Table count | SQL `COUNT(*)` | = DISTINCT natural key; **≠** ingest rows unless design says append-only |

### Verification commands
- Unit: …
- Integration: `go test -tags=integration` (or project equivalent) — **build tag required**
- SQL: `COUNT(*)`, `COUNT(DISTINCT …)`
```

Closing envelope **Task N+2** MUST run reconciliation when this section exists.

---

## 4. Integration tests and “Skip”

Build-tagged tests (`//go:build integration`) are **excluded** from default `go test ./...` — they are **not run**, not “skipped because PG is down.”

**Plan Verification §B MUST state:**

- Exact command including **tags** (or env gate).
- Prerequisites (YAML DSN, DDL applied) vs conditions that cause **`t.Skipf`** (ping fail, missing table).

Do not tell stakeholders “integration tests skip on CI” without distinguishing **tag omission** vs **infra Skip**.

---

## 5. Post-implementation doc sync (code-first recovery)

If implementation landed **before** `design.md` / `plan.md` matched reality (process deviation):

1. **Append** `design.md` supplement (Locked path addendum per `artifact-model.md`) with corrected REQ/AC/NFR.
2. **Extend** `plan.md` with dated **Addendum** + checked verification task; retire obsolete numbers (e.g. early sample `count=820` ≠ full load).
3. **One** migration path per schema change — no duplicate “plan B” SQL scripts for the same column set.
4. **Config templates** (`config.*.yaml`) treated as contract: changes appear in plan Addendum.

**Gate (before merge / “done”):** Agent diffs delivered behavior vs `design.md` MUST/AC; list mismatches fixed or explicitly deferred in **Open questions**.

---

## 6. Observability fields (DevEx)

Batch/handler summary logs SHOULD expose separable counters, e.g.:

- `rows` (parsed)
- `upsert_candidates` / `delete_candidates`
- `empty_key` / `build_err`
- `pg_*_err`

Enables log aggregation to match §2 without re-parsing payloads.

---

## 7. Skill cross-links

| Skill | Use |
|-------|-----|
| `sangfor-brainstorming` | REQ/AC in SDD §1 |
| `sangfor-writing-plans` | §3 plan section; Verification §B tags |
| `sangfor-verification-before-completion` | Evidence for both metric families |
| `sangfor-finishing-a-development-branch` | Doc sync gate before PR options |
| `use-sangfor-sop` | Artifact gate §5 |
