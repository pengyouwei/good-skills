# Memory Index

Primary **L0** lookup before opening room briefs or entries. Local-only at `~/.sangfor-sop/memory/memory-index.md` — not committed to the repository.

**Recall order:** filter this table → `palace-map.md` Room → `rooms/<wing>/<room>/room-brief.md` (L1) → entry file (L2). See `retrieval-playbook.md`.

## Columns

| Column | Required | Notes |
|--------|----------|-------|
| ID | yes | `MEM-YYYYMMDD-<kebab-slug>` |
| Title | yes | One-line pattern-level title |
| Wing | yes | `preference` \| `process-sop` \| `tooling` \| `architecture` \| `caveat` |
| Room | yes | kebab slug under Wing |
| Locus | yes | Short anchor keyword inside Room (for scan) |
| Layer | yes | `preference` \| `procedure` \| `decision` \| `caveat` \| `pattern` |
| Type | Tier A+ | Legacy: `decision` \| `procedure` \| `reflection` — keep aligned with Layer |
| Tags | yes | **1–3** tags (language/tool/domain) |
| Confidence | Tier B | `high` \| `medium` \| `low` |
| Vitality | recommended | `high` \| `medium` \| `low` — reuse strength; **not** calendar TTL |
| Sensitivity | Tier B | `public` \| `internal` \| `restricted` |
| Owner | optional | |
| Status | yes | `active` \| `archived` |
| Successor | if archived | Active ID that supersedes this row |
| User-Habit Relevance | recommended | Why this helps personalization |
| Entry Path | yes | Prefer `~/.sangfor-sop/memory/entries/<ID>.md` |

Optional workflow flags: `merge_candidate` — flagged for Sleep Pass; not calendar-driven.

## Example row

| ID | Title | Wing | Room | Locus | Layer | Type | Tags | Confidence | Vitality | Sensitivity | Owner | Status | Successor | User-Habit Relevance | Entry Path |
|----|-------|------|------|-------|-------|------|------|------------|----------|-------------|-------|--------|-----------|----------------------|------------|
| MEM-20260101-go-import-ascii | Go package dirs ASCII-only | tooling | go-import-paths | ascii-paths | caveat | reflection | go,testing | medium | high | internal | @owner | active | | Prefers path fixes over workarounds | ~/.sangfor-sop/memory/entries/MEM-20260101-go-import-ascii.md |

## Status values

- `active`: L0–L2 recall eligible
- `archived`: provenance only when **Successor** or entry **Supersedes** links exist — else **explicit discard** after Sleep Pass (`memory-policy.md`)

## Vitality (not expiration)

- **high:** applied successfully ≥ 2 times when relevant, or `caveat` with strong evidence
- **medium:** default at capture; single successful reuse
- **low:** never reused when relevant, or weakened by conflicting outcomes — Sleep Pass merge/deprecation candidate

Do **not** archive solely because vitality is low; use fusion, supersession, or volume-priority rules.
