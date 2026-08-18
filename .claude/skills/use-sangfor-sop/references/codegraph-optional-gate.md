# CodeGraph optional gate (Sangfor SOP)

### Purpose

Recommend **CodeGraph** MCP for structural code exploration. **Not** a hard completion gate — explicit session opt-out allowed.

**Two layers:**

| Layer | Doc | Scope |
|-------|-----|--------|
| **Gate** | This file | Once per conversation — MCP registration, **L-Entry health probe**, sync, index repair |
| **Usage** | **`codegraph-usage-by-phase.md`** | Phase-triggered probes (L-Design … L-Review) while indexed |

The gate answers *“may we use CodeGraph?”* Usage answers *“when must we prefer it over Grep floods?”*

**Anti–false-configured:** MCP registration alone is **not** proof the index works. Do **not** claim `configured-indexed` (or treat CodeGraph as active) until **L-Entry probe** succeeds. Silent Grep after a failed tool call while Status still looks “configured” is **forbidden**.

### When to run (gate only)

1. **Once per conversation** — after `use-sangfor-sop` is loaded and SOP may apply (not `<SUBAGENT-STOP>` workers).
2. **Do not re-prompt** after a valid **`codegraph-skip:`** (unless the user asks to install or re-check).
3. **Skip** for pure SOP-doc Q&A with no codebase work.
4. **Phase usage** — after gate passes, follow **`codegraph-usage-by-phase.md`** at L-Design, L-Plan, L-Implement, and L-Review triggers (not “one explore at entry then Grep forever”).

### Detection (MCP registration first)

1. Infer the **active** Sangfor-supported platform (`cursor` | `claude` | `codex` | `gemini` | `copilot`) — see **`references/codegraph-mcp-by-platform.md`**.
2. **Read** / **Grep** that platform’s config paths (in table order) for a **`codegraph`** MCP entry.
3. If the active platform is unknown, check **all** platform paths the user is likely using (per the same reference).
4. Do **not** check CLI on PATH, `.codegraph/` index, or shell scripts to decide whether MCP is **registered**. Project indexing and health are proven by **L-Entry probe** below.

| Result | Meaning |
|--------|---------|
| **configured** | CodeGraph MCP registered for the active (or checked) platform; project index **not yet proven** |
| **configured-indexed** | CodeGraph MCP registered **and** L-Entry **health probe** succeeds for the current project (see **L-Entry mandatory probe** — `codegraph_status` **or** allowed equivalents) |
| **configured-unindexed** | CodeGraph MCP registered, but runtime reports not initialized / missing `.codegraph/` / open-DB failure for the current project |
| **configured-stale** | CodeGraph MCP registered and previously probed, but `codegraph sync` has not yet reconciled local file hashes before the next structural use |
| **absent** | No `codegraph` MCP entry in applicable configs |

**Mutual exclusion:** `codegraph-fallback:` and Status **`configured-indexed`** MUST NOT appear together. Fallback means Grep/Read is primary; do not claim indexed.

Install skill: **`sangfor-codegraph-setup`**. Platform paths: **`references/codegraph-mcp-by-platform.md`**.

### If `absent`

1. One short line: CodeGraph MCP is not configured for the active platform.
2. Offer: **`sangfor-codegraph-setup`** (`codegraph install` + Copilot manual step if needed) **or** continue without it.
3. **Do not** start substantive SOP until MCP is configured (re-check) **or** a valid session opt-out exists (user confirm **or** compact-coordination non-structural auto-skip below).

**Compact-coordination exception:** When **`SOP coordination profile: compact`** is eligible and the change is **non-structural** (skills/docs/prose/examples, or documentation-only config by effect — see **`sangfor-writing-plans/references/compact-coordination-profile.md`**), record without waiting for a user click:

```text
codegraph-skip: compact-coordination — non-structural
```

Then continue. Structural compact-coordination edits (production behavior / shared symbols) still use the normal offer + explicit opt-out or setup.

### Session opt-out (`codegraph-skip:`)

Record after **explicit user confirmation** they do not want CodeGraph this session, **or** after the **compact-coordination non-structural** exception above:

```text
codegraph-skip: user confirmed CodeGraph not used this session
```

```text
codegraph-skip: compact-coordination — non-structural
```

**Forbidden as `codegraph-skip:`** (use repair or `codegraph-fallback:` instead):

| Situation | Correct action |
|-----------|----------------|
| MCP registered but project not initialized | **Runtime project index errors** — `codegraph init -i`, retry |
| SQLite / `unable to open database file` (often mistaken for Node version) | **Runtime project index errors** — path/init repair; read **Underlying error** |
| Unexpanded `${workspaceFolder}` or other literal placeholder path | Fix MCP path per **`sangfor-codegraph-setup`** (omit `--path` or absolute path); reload MCP; retry |
| Wrong workspace / path not bound | `cd` to code project root, `codegraph sync`, retry |
| First query failed before sync | **Stale index guard** — `codegraph sync`, retry |
| MCP tool missing / Unknown tool / `codegraph_status` not in descriptor (but other CodeGraph tools may work) | **MCP tool-surface errors** — list tools, CLI status or equivalent query, setup reload; **do not** treat as instant fallback |
| Repair failed or user declined index | `codegraph-fallback: <reason>` per phase — see **`codegraph-usage-by-phase.md`** |

Do **not** treat “called CodeGraph once then switched to Grep” as opt-out.

### Degraded mode (`codegraph-fallback:`)

When gate repair fails or the user declines indexing **after** a repair offer, record per phase or in `plan.md` L-Entry:

```text
codegraph-fallback: <phase or task> — <reason>; primary exploration via rg/Read
```

Session may continue; apply **Grep flood guard** only when status returns to **`configured-indexed`**.

### If `configured` — L-Entry mandatory probe (required)

Registration is only half the gate. Before completing **L-Entry** (and before marking Status `configured-indexed`):

**Probe order (normative):**

1. **List** CodeGraph MCP tools for the active server (e.g. Cursor `mcps/user-codegraph/tools/*.json`, or the platform’s tool catalog).
2. If **`codegraph_status` is available** → run it in the **current code project root** (MCP preferred).
3. If **`codegraph_status` is absent** from the tool list (common on some Cursor installs that only expose `explore` / `node` / `search`):
   - Run CLI `codegraph status` in that root for diagnosis, **and/or**
   - Run **one** successful MCP structural call: `codegraph_explore` **or** `codegraph_search` **or** `codegraph_node` (non-empty, non-error response).
   - **Forbidden:** record `codegraph-fallback:` **only** because the status **tool name** is missing, without attempting this equivalent probe.
4. On **success** of step 2 or 3 → Status **`configured-indexed`**; structural work follows **`codegraph-usage-by-phase.md`**.
5. On **failure**:
   - If the failure looks like **index / path / SQLite / not initialized** → **Runtime project index errors** (same turn); retry the probe.
   - If the failure looks like **Unknown tool / tool not in descriptor / MCP stale after install** → **MCP tool-surface errors** (same turn); retry.
6. If repair+retry still fails or the user declines → record **`codegraph-fallback:`**. **Do not** leave Status as a misleading “configured / using CodeGraph” while grepping as primary. **Do not** also claim `configured-indexed`.

**Forbidden:** Completing L-Entry as `configured-indexed` when no successful probe (status **or** allowed equivalent) occurred this session. **Forbidden:** Treating “MCP entry exists” as indexed/usable.

When a later structural call fails, the **first failed CodeGraph MCP call is evidence**, not permission to silently downgrade. Re-enter the matching repair track (Runtime index **or** MCP tool-surface) or Stale index guard before using `rg` as the primary path.

### Stale index guard

CodeGraph stores per-file content hashes in its local index; `codegraph sync` is the canonical hash reconciliation step. Before trusting CodeGraph for a structural answer **after** L-Entry, run `codegraph sync` in the current project root first when the gate doc or phase usage requires it. Do not try to infer whether files changed; let CodeGraph compare hashes.

After `codegraph sync`, retry `codegraph_status` or the original MCP query in the same turn. If sync succeeds, keep **`configured-indexed`**. If sync fails because the index is missing or the DB cannot open, use Runtime project index errors. If sync fails for another reason, report the fallback reason before using `rg`.

### MCP tool-surface errors

Separate from **Runtime project index errors**. Use this track when registration exists but the **tool catalog** is incomplete or stale — e.g. `codegraph_status` missing while `codegraph_explore` works, `Unknown tool`, or descriptor files under the MCP tools folder omit expected names.

**Same-turn checklist** (skip steps already proven irrelevant):

1. List available CodeGraph MCP tools (descriptor folder or platform catalog).
2. Prefer any available structural tool for the **equivalent probe** (`explore` / `search` / `node`) and/or CLI `codegraph status` in the code root.
3. If tools look stale vs a fresh install: follow **`sangfor-codegraph-setup`** — tell the user to **reload MCP** / restart the agent; retry listing + probe in the same turn when possible.
4. Do **not** rewrite global mcp files silently; use setup’s explicit steps only.
5. If equivalent probe succeeds → **`configured-indexed`** (note in Status if status tool was absent: e.g. `configured-indexed (explore probe)`).
6. If still no working CodeGraph call after reload offer / decline → **`codegraph-fallback:`** with reason `MCP tool-surface` — **not** `codegraph-skip:`.

**Forbidden:** Treating “no `codegraph_status` tool” alone as proof the project is unindexed.

### Runtime project index errors

The MCP registration check is config-only. After CodeGraph is **configured**, if a CodeGraph MCP tool / L-Entry probe fails for initialization, open-database, or path binding, do **not** immediately downgrade to `rg` / full-text search and do **not** pretend CodeGraph is active. Treat it as a repairable gap.

**Trigger examples (non-exhaustive):**

- `CodeGraph not initialized` / missing `.codegraph/`
- `Failed to open SQLite…` with **Underlying error:** `unable to open database file`
- Args or cwd resolving to a literal `${workspaceFolder}` (or other unexpanded placeholder)
- Wrong project root / multi-root ambiguity

**Same-turn repair checklist** (skip steps already proven irrelevant):

1. Check `codegraph --version` / PATH (`~/.local/bin` when using the standalone installer).
2. `cd` to the **code repository root**. If no `.codegraph/` → `codegraph init -i`. If present but stale → `codegraph index` or `codegraph sync`.
3. If Underlying error is `unable to open database file` or paths look like unexpanded `${workspaceFolder}`: apply **`sangfor-codegraph-setup`** path rules — prefer **omit `--path`** (client `rootUri`) or an **absolute** project path. Edit MCP config only via that skill’s **explicit** steps; tell the user to **reload MCP** / restart the agent. Do **not** silently rewrite global mcp files without that flow.
4. Retry `codegraph_status` / an allowed equivalent probe / the original MCP query in the **same turn**.
5. If retry succeeds → **`configured-indexed`**. If repair fails, the agent cannot see refreshed MCP state, or the user declines → **`codegraph-fallback:`** and use local Git / `rg` as primary (report the reason).

**Note on Node messaging:** The outer SQLite error text often mentions Node 22.5+. Prefer reading **Underlying error** first; path/init failures are far more common when the self-contained install is present.

### Status (optional third line)

After Path/Mode: `- **CodeGraph:** configured | configured-indexed | configured-unindexed | configured-stale | absent | skip | fallback`

When indexed via equivalent probe (no status tool), prefer: `- **CodeGraph:** configured-indexed (explore|search|node|cli-status probe)`.
