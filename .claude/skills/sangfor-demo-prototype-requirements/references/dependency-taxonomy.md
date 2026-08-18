# Dependency Taxonomy

Split prototype requirements by implementation dependency, not screen order.

## Slice Order

| Slice | Use for | Depends on |
| --- | --- | --- |
| `P0-FOUNDATION` | Shell, roles, permissions, global context, navigation | External platform only |
| `P1-CORE` | Primary entities, list/detail views, status/progress | FOUNDATION |
| `P2-OPERATIONS` | State-changing actions, ownership, lifecycle, work records | CORE |
| `P3-COLLAB` | Comments, email, timeline, attachments, customer visibility | CORE + OPERATIONS |
| `P4-ADMIN` | Filters, sorting, pagination, table settings, preferences | FOUNDATION + relevant CORE view |

## ID Format

Use:

```text
P<order>-<SLICE>-<nn>
```

When the package uses a parent/child requirement tree, reserve `00` for the parent capability node. Parent IDs are real requirement IDs for traceability, for example `P1-CORE-00`; child `Parent` metadata must reference that exact ID. Parent nodes are not SOP execution units.

Examples:

- `P0-FOUNDATION-00` (parent capability)
- `P0-FOUNDATION-01`
- `P1-CORE-02`
- `P2-OPERATIONS-01`

File names:

```text
P1-CORE-00-parent.md
P1-CORE-02-ticket-detail.md
```

## Dependency Rules

- `Depends on` lists prerequisites needed before the requirement can be built or understood.
- `Blocks` lists later requirements relying on this requirement.
- Do not reference IDs that do not exist in the same requirement set.
- If a dependency is inferred, explain why in the document body.
- Prefer fewer strong dependencies over many weak dependencies.
- Group requirements with identical completed prerequisites into the same parallel group in the summary HTML.
- A later slice can sometimes run in parallel with another item if it depends only on already-completed IDs; explain any cross-slice parallelism in the plan row.
