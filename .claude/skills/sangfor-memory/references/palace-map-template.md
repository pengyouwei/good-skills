# Palace Map Template (local — `~/.sangfor-sop/memory/palace-map.md`)

Top-level navigation for long-term memory. Keep **≤ 40 lines**; detail lives in `rooms/` briefs and entry files.

## Purpose

- **L0 recall** starts here: scan Wings and Rooms before opening entries.
- One line per Room — enough to decide whether to drill into `rooms/<wing>/<room>/room-brief.md`.

## Default Wings

| Wing | Scope |
|------|--------|
| `preference` | User habits, communication style, authoring preferences |
| `process-sop` | TDD, verification, artifacts, review, branch finish |
| `tooling` | Languages, frameworks, CLI, editor, build tools |
| `architecture` | Cross-project design patterns and tradeoffs |
| `caveat` | “Never again” lessons — last to deprecate under volume pressure |

Add a Wing only when **≥ 3** active entries would share it; prefer an existing Wing.

## File skeleton

```markdown
# Memory Palace Map

> L0 navigation. Updated when a new Wing or Room is created. Do not duplicate full rules here.

## preference

| Room | One-line scope | Active entries |
|------|----------------|----------------|
| authoring | Doc language, commit style | MEM-… |

## process-sop

| Room | One-line scope | Active entries |
|------|----------------|----------------|
| tdd-gate | Test-first and waiver boundaries | MEM-… |

## tooling

| Room | One-line scope | Active entries |
|------|----------------|----------------|
| go-import-paths | Go module path and package dir constraints | MEM-… |

## architecture

| Room | One-line scope | Active entries |
|------|----------------|----------------|
| (room-slug) | … | … |

## caveat

| Room | One-line scope | Active entries |
|------|----------------|----------------|
| (room-slug) | … | … |
```

## Maintenance

- After **Session Gate** promotion or **Sleep Pass** merge: update the Room row (entry count / IDs if ≤ 5).
- Remove empty Rooms from the map; archive the `rooms/` subtree when the last entry leaves.
