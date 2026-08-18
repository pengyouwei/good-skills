# Room Brief Template (local)

Path: `~/.sangfor-sop/memory/rooms/<wing>/<room>/room-brief.md`

**L1 recall** target — room-level summary before opening full entries.

## Constraints

- **≤ 15 lines** of prose (excluding tables).
- List only **active** entry IDs in this Room.
- No full **Rule** text — one-line trigger hint per entry max.

## File skeleton

```markdown
# Room: <wing> / <room>

**Scope:** <one sentence — what belongs in this room>

## Active entries

| ID | Layer | Locus | Trigger hint | Vitality |
|----|-------|-------|--------------|----------|
| MEM-YYYYMMDD-slug | procedure | ascii-paths | Non-ASCII Go package dirs | high |

## Non-scope

- <what this room does NOT cover — optional, 1–2 bullets>

## Last consolidated

- YYYY-MM-DD — <merge / new / archive summary, optional>
```

## Layer values (pick exactly one per entry)

| Layer | Use when |
|-------|----------|
| `preference` | User-specific habit (not generic industry practice) |
| `procedure` | Repeatable steps or checklist |
| `decision` | Stable design/process choice with rationale |
| `caveat` | Verified “do not repeat” failure mode |
| `pattern` | Abstracted pattern distilled from multiple procedures |

Legacy **Type** (`decision` | `procedure` | `reflection`) remains on the index row; **Layer** is the cognitive recall axis. Map `reflection` → `caveat` or `pattern` by intent.

## Maintenance

- Update on every LTM **new** / **merge** / **archive** affecting this Room.
- **Sleep Pass:** refresh trigger hints if Rules were tightened; drop archived IDs.
