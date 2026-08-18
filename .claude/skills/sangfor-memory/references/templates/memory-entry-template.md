# Memory Entry Template (Layer 2)

Preferred path: `~/.sangfor-sop/memory/entries/<ID>.md`  
Legacy path `~/.sangfor-sop/memory/<ID>.md` remains valid.

## Title

One-line reusable learning (pattern-level; avoid embedding a single repo path).

## ID

`MEM-YYYYMMDD-<kebab-slug>` — must match filename and index row.

## Palace coordinates (Tier A required)

| Field | Example |
|-------|---------|
| **Wing** | `tooling` |
| **Room** | `go-import-paths` |
| **Locus** | `ascii-paths` |

## Layer (Tier A required — pick exactly one)

`preference` | `procedure` | `decision` | `caveat` | `pattern`

## Tags

**1–3** tags (`language`, `tool`, `domain`). Prefer abstraction over project codenames.

## Type (legacy index column)

`decision` | `procedure` | `reflection` — align with Layer (`reflection` → `caveat` or `pattern`).

## Vitality

`high` | `medium` | `low` — reuse strength; updated after applied outcomes. Not a calendar expiry.

## Confidence

`high` | `medium` | `low` — Tier B required; optional on Tier A.

## Sensitivity

`public` | `internal` | `restricted` — Tier B required.

## User-Habit Relevance

How this entry improves alignment with user preferences or work style.

## Trigger / Context

When this memory should be recalled — a **class** of situations.

**Good:** Putting Go packages under **any** directory segment that contains non-ASCII characters.

**Bad:** Putting `main` under `docs/消息延迟/repro/go` in module `github.com/org/repo/v3`.

## Rule

Exact imperative behavior — **must read correctly when excerpted alone**.

## Evidence

Project-specific facts **here only**: source path, command output, error text, stable URL.

## Application

- Scope: where this rule applies
- Non-scope: where this rule should not be used

## Lifecycle

- Owner:
- Created:
- Supersedes (optional): ID of entry this row replaced during consolidation

Calendar-based expiry is **not** used.

## Optional notes

Consolidation hints (e.g. “candidate merge with MEM-xxx”). Not a schedule or TTL.

## Fusion / Evolution Decision

**Tier A required** — record before saving.

- Action: `merge` | `update` | `new` | `archive old`
- Related Entry IDs:
- Notes:
