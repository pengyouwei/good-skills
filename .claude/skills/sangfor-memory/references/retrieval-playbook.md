# Retrieval Playbook — Progressive Recall (L0 → L1 → L2)

Normative recall path for **`sangfor-memory`**. Start shallow; open full entries only when applying a rule.

## Levels

| Level | Read | Token budget (guide) |
|-------|------|----------------------|
| **L0** | `palace-map.md` + filtered `memory-index.md` rows | Scan only |
| **L1** | `rooms/<wing>/<room>/room-brief.md` for hit Rooms | ≤ 15 lines per room |
| **L2** | `entries/<ID>.md` or legacy `~/.sangfor-sop/memory/<ID>.md` | Full entry |

**STM** (`runtime-memory/`) is **not** in default cross-session recall. Promote to LTM before relying on it next session.

## L0 filters (index + map)

Apply in order:

1. `Status = active`
2. **Intent routing** (table below) → narrow `Wing` / `Layer`
3. `Tags` overlap with task (language, tool, domain)
4. Sort: `Vitality` high → medium → low; then `Confidence` high → medium → low

## Intent routing (no NLP — match task signals)

| Task signal | Prefer Wing | Prefer Layer |
|-------------|-------------|--------------|
| User habit, tone, author/date, language preference | `preference` | `preference` |
| SOP gate, TDD, verification, plan/design artifact | `process-sop` | `procedure`, `decision` |
| Language/framework/tool error or convention | `tooling` | `procedure`, `caveat` |
| Design tradeoff, boundary, abstraction | `architecture` | `decision`, `pattern` |
| “Last time we broke…”, regression, incident | `caveat` + relevant Wing | `caveat` |
| “How did we fix…”, replay prior fix | match Tag/tool Room | `caveat`, `procedure` |

## Cycle-close L0 (required before capture-or-skip)

When trigger = **SOP cycle close**:

1. Run L0 for **this workstream’s** Tags + Wing (from task type: feature → `architecture`/`tooling`; defect → `caveat`/`tooling`; other → `process-sop`).
2. If a hit’s **Rule** would have changed this cycle’s outcome, note `memory-recall-hit: <ID>` in the summary (optional but recommended).
3. Then run **Session Gate** (STM → LTM) and **capture-or-skip**.

## Output contract (`memory-recall` block)

When recall affects a decision, emit:

```markdown
memory-recall:
- MEM-YYYYMMDD-slug | wing/room | layer: caveat | vitality: high
  match: <trigger keyword or tag>
  rule: <imperative one-liner from entry>
```

Omit the block when L0/L1 found nothing relevant.

## Anti-patterns

- Full-text grep across all `MEM-*.md` before reading the index.
- Loading every entry in a Wing when one Room matches.
- Treating `archive/` or STM quarantine as active recall.
- Citing STM in cross-session work without Session Gate promotion.
