# CodeGraph usage by SOP phase

**Purpose:** Separate **session gate** (once) from **structural usage** (throughout the cycle). The gate in **`codegraph-optional-gate.md`** checks MCP registration and index health; **this file** defines **when** to call CodeGraph during substantive work.

**Relationship:**

| Layer | Doc | Frequency |
|-------|-----|-----------|
| **Gate** | `codegraph-optional-gate.md` | Once per conversation at **L-Entry** |
| **Usage** | This file | At phase triggers below while CodeGraph is **configured-indexed** |
| **Opt-out** | `codegraph-skip:` | User-confirmed session skip only |
| **Degraded** | `codegraph-fallback:` | Repair failed or user declined indexing — per phase |

---

## Status prerequisites

Before phase-triggered usage:

1. Complete **L-Entry** gate per `codegraph-optional-gate.md` — including the **mandatory health probe** (`codegraph_status` **or** allowed equivalents when status is absent from the MCP tool surface). MCP registration alone is **not** `configured-indexed`.
2. Prefer **`configured-indexed`** (successful L-Entry probe; then `codegraph sync` before later structural answers when required). **Never** combine with `codegraph-fallback:`.
3. Record session state in **Status** third line: `CodeGraph: configured-indexed | … | skip | fallback`.

**Do not** record `codegraph-skip:` when the issue is unindexed project, SQLite `unable to open database file`, unexpanded `${workspaceFolder}`, wrong workspace root, or **missing MCP tool name** — follow **Runtime project index errors** or **MCP tool-surface errors** in the gate doc first.

---

## Phase triggers (canonical)

| Phase | When (must / should) | Primary tools | Skip when |
|-------|----------------------|---------------|-----------|
| **L-Entry** | **Must** — registration + **mandatory health probe** (`codegraph_status` or allowed equivalent); same-turn Runtime index **or** MCP tool-surface repair on failure; then sync before structural use | `codegraph_status` (if present); else CLI status / `explore` / `search` / `node` | User `codegraph-skip:` or hard `codegraph-fallback:` after failed repair |
| **L-Design** | **Should** — before drafting technical approach: find similar features, existing list/API patterns | `codegraph_explore` | Pure greenfield with no in-repo analogue; `codegraph-skip:` |
| **L-Plan** | **Should** — before **File structure** / Tasks: shared functions, call chains, blast radius | `codegraph_explore`, `codegraph_impact` (if exposed) | Docs-only / config-only plan; `codegraph-skip:` |
| **L-Implement** | **Should** — start of each Task that touches cross-file or shared symbols; before refactoring a shared function; **re-apply flood guard** during the Task if structure Grep resumes | `codegraph_explore`, `codegraph_callers`, `codegraph_callees`, `codegraph_impact` (use whichever the MCP surface exposes; else `explore`/`search`/`node`) | Single-file local edit with no shared symbol; SQL/docs-only Task |
| **L-Review** | **Should** — on symbols changed in the diff | `codegraph_impact` (or `explore` if impact absent) | `codegraph-skip:` or `codegraph-fallback:` |
| **L-Verify / L-Close** | **May** — regression guard for cross-service callers | `codegraph_impact` (or `explore`) | Optional |

**Must** = blocking for claiming L-Entry done (gate only). **Should** = required unless an explicit skip row in the table applies.

---

## Per-Task structural probe (L-Plan → L-Implement)

When authoring **`plan.md`**, add an optional line on Tasks that touch shared or cross-file code:

```markdown
**Structural probe:** `codegraph_explore("<symbols>")` or `codegraph_impact("<symbol>")` — run before Step 1 when CodeGraph is indexed.
```

**Controller rule (`sangfor-subagent-driven-development`):** Before dispatching such a Task, run the probe (or confirm it is recorded **N/A** with reason). Pass symbol names and probe output in the implementer prompt when non-obvious.

**Executor rule:** If the Task lists a structural probe and CodeGraph is **configured-indexed**, run it **before** writing tests or production code for that Task.

---

## Anti-pattern guard (Grep / Read flood)

When CodeGraph is **`configured-indexed`** and the session has **not** recorded `codegraph-skip:` or `codegraph-fallback:`:

- If you are exploring **structure** (where is X, how does X work, who calls X, what breaks if X changes) and you have made **≥ 5** consecutive **Grep** or **SemanticSearch** calls **without** a CodeGraph probe in the same exploration thread → **stop** and run **`codegraph_explore`** (or `codegraph_search` + `codegraph_node` for a single symbol) **before** more Grep/Read.
- **L-Implement:** the same threshold applies **inside** a Task after the initial structural probe — do not “probe once at Task start, then Grep forever” on shared symbols.
- Count **consecutive** Grep/SemanticSearch tool calls in the exploration thread; a successful CodeGraph call **resets** the streak to 0.
- **Read** of a file CodeGraph already returned in the same turn does **not** count toward the flood — use Read only to confirm stale-index files listed in the CodeGraph banner.

This guard does **not** apply to: literal string/config searches, test output, docs paths, post-probe line-level edits, or sessions in **`codegraph-fallback:`** / **`codegraph-skip:`**.

**Forbidden:** Status `configured-indexed` while primary exploration is an unbroken Grep flood past the threshold.

---

## Recording in artifacts

### `plan.md` — L-Entry row

Use **one** of:

```markdown
- [x] **L-Entry** — Path locked; CodeGraph configured-indexed (`codegraph_status` **or** equivalent explore/search/node/cli-status probe OK)
- [x] **L-Entry** — Path locked; `codegraph-skip: user confirmed CodeGraph not used this session`
- [x] **L-Entry** — Path locked; `codegraph-fallback: <reason>` (e.g. init/path repair failed; MCP tool-surface repair failed; user declined index)
```

**Forbidden** on L-Entry:

```text
codegraph-skip: MCP project path not bound
```

```text
configured-indexed — MCP entry present (no probe)
```

```text
codegraph-fallback: MCP has no codegraph_status tool
```
*(without attempting equivalent probe / tool-surface repair)*

Path / SQLite / unexpanded `${workspaceFolder}` failures are **`configured-unindexed`** (or repair-in-progress) — repair per gate doc, not session skip. Missing status **tool name** alone is **MCP tool-surface**, not automatic fallback.

### `plan.md` — optional lifecycle note

After **L-Plan**, optionally add under lifecycle envelope:

```markdown
**CodeGraph probes:** L-Design explore ✓ | L-Plan impact ✓ | per-Task probes in Tasks N…M
```

### Session summary — `codegraph-fallback:`

When falling back to Grep/Read for a **phase** after failed repair:

```text
codegraph-fallback: L-Implement Task 3 — init -i failed (permission denied); used rg for searchTicketsForCTIList callers
```

Do **not** use `codegraph-fallback:` for a single failed query that succeeds on retry after `codegraph sync`.

---

## Tool selection (quick)

| Intent | Tool |
|--------|------|
| How does X work / survey an area | `codegraph_explore` |
| Locate symbol by name | `codegraph_search` |
| One symbol full source | `codegraph_node` |
| Who calls / what does it call | `codegraph_callers` / `codegraph_callees` (if exposed; else `explore`) |
| Blast radius before refactor | `codegraph_impact` (if exposed; else `explore`) |
| Directory listing | `codegraph_files` (if exposed) |
| Index health | `codegraph_status` (if exposed; else CLI `codegraph status` or equivalent structural probe) |

Prefer **one** `codegraph_explore` spanning the flow over many Grep+Read loops. If the MCP surface omits a tool, use the next best exposed CodeGraph tool — do not jump straight to Grep flood.

---

## Cross-references

- Gate: **`codegraph-optional-gate.md`**
- Platform paths: **`codegraph-mcp-by-platform.md`**
- Install: **`sangfor-codegraph-setup`**
- Lifecycle rows: **`sangfor-writing-plans/references/sop-lifecycle-envelope.md`**
- Task probe authoring: **`sangfor-writing-plans/references/plan-body-sections.md`**
- Controller dispatch: **`sangfor-subagent-driven-development/SKILL.md`**
