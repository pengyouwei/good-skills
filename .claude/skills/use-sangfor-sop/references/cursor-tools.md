# Cursor / IDE agent tool notes

Skills may reference Claude Code tool names. In **Cursor**, typical mappings:

| Skill reference | Cursor |
|-----------------|--------|
| `Read` / `Write` / `StrReplace` | Same or editor equivalents |
| `Bash` | **Shell** |
| `Skill` | **Read** `SKILL.md` (see `use-sangfor-sop` **How to Access Skills**) |
| `Task` | **Task** subagent |
| `TodoWrite` | **TodoWrite** — **mandatory** on both compact and standard coordination (see below) |

### Task `model` (cost gate)

When dispatching **Task**, set `model` to **`inherit`** (or omit it) unless the user authorized a different listed slug in this parent session. Any non-same model needs that authorization; one grant covers later Task dispatches in the same parent session. Full rule: `sangfor-dispatching-parallel-agents` **Model cost gate**.

## Shell & background

| Practice | Detail |
|----------|--------|
| **Default** | Foreground Shell with `block_until_ms` long enough for the command to finish |
| **Background** | `block_until_ms: 0` — **avoid** unless human asked or long run is unavoidable |
| **After background** | Poll with **Await** only as needed; **stop** the shell when done or on abandon |
| **End of turn** | No stray dev servers, watch modes, or duplicate full test runners |

Full policy: **`terminal-background-hygiene.md`**.

---

## TodoWrite (SOP mandatory)

**When:** Path **`locked`** and the thread runs an artifact-backed compact or standard coordination chain (not pure Q&A / read-only).
**Full sync rules:** **`platform-todo-sync.md`**. Compact ids: `Assess / Change / Verify`; standard lifecycle ids: **`sangfor-writing-plans/references/sop-lifecycle-envelope.md`**.

**Why User Rules, not hooks:** Cursor `sessionStart` `additional_context` may not reliably reach Agent; `beforeSubmitPrompt` cannot inject context. **`install cursor`** installs **`~/.cursor/instructions/sangfor-sop-entry.user-rule.md`** into **User Rules** (all projects, every message). This file + that user rule are the durable enforcement path; Cursor SessionStart hooks are **not** installed.

### API shape

| Parameter | Value |
|-----------|-------|
| Tool name | **`TodoWrite`** |
| `merge` | **`true`** for updates and Wave 2 adds; **`false`** only for first Wave 1 bootstrap |
| `todos[]` | `{ "id", "content", "status" }` per item |
| `status` | `pending` \| `in_progress` \| `completed` \| `cancelled` |

**Ids:** Use stable English ids — lifecycle **`L-Entry`…`L-Artifacts`**, inner **`task-0`…`task-N`**, **`task-N+1`…`task-N+3`**. Reuse ids across turns; never invent new ids for the same phase.

**Anti-patterns (forbidden):**

- `merge: false` after Wave 1 — wipes completed todos
- Chat-only progress without **TodoWrite**
- Plan mode UI only — does **not** replace Track A
- Only `plan.md` checkboxes without **TodoWrite** in the same turn

### Wave 1 — Lifecycle (same turn as Path locked)

Call **TodoWrite** with `merge: false` and **9 items**:

| id | content (short title) | initial status |
|----|----------------------|----------------|
| `L-Entry` | SOP entry: path locked + CodeGraph or skip | `in_progress` |
| `L-Design` | design.md committed + confirmation gate passed | `pending` |
| `L-Plan` | plan.md committed + envelopes | `pending` |
| `L-Implement` | Task 0 + Tasks 1…N + per-slice test strategy | `pending` |
| `L-Review` | Task N+1 code review | `pending` |
| `L-Verify` | Task N+2 verification | `pending` |
| `L-Close` | Task N+3 branch finish | `pending` |
| `L-Memory` | sangfor-memory capture-or-skip | `pending` |
| `L-Artifacts` | design/plan aligned with delivery | `pending` |

Complete **`L-Entry`** when path + CodeGraph gate (`configured-indexed`, `codegraph-skip:`, or `codegraph-fallback:`) are done. Phase usage: **`codegraph-usage-by-phase.md`**. Emit **`[sop]`** on each lifecycle transition (`sop-lifecycle-progress.md`).

### Wave 2 — Inner plan (start L-Implement / Task 0)

When executing committed `plan.md`, **TodoWrite** with `merge: true` — add inner items from plan headings:

- `task-0` … `task-N`, `task-N+1`, `task-N+2`, `task-N+3`
- Keep lifecycle todos until **L-Artifacts** is `completed`
- One `in_progress` implementation item at a time (lifecycle row may stay `in_progress` for whole L-Implement)

For an eligible compact coordination plan, do not create Wave 1/2 items. Use `Assess`, `Change`, and `Verify` per `compact-coordination-profile.md`; upgrade to Wave 1/2 if a trigger appears.

### Per-step sync (every advancing turn)

1. **TodoWrite** `merge: true` — set finished item `completed`, next `in_progress`
2. **StrReplace** matching `- [ ]` → `- [x]` in `plan.md` (when file exists)
3. Emit **`[sop]`** or **`[plan]`**

### Re-anchor (mid-session user message)

Cursor has **no** `UserPromptSubmit` hook. Its User Rule classifies every new message inline. Clear classifications do not load `mid-session-addition-gates.md`; load the full reference only for genuine ambiguity, correction/new-fact invalidation, or lifecycle recovery with missing/conflicting state.

1. **Classify** (steering | same-path addition | new scope | Q&A | cancel) → emit **`[sop↻]`** / **`[plan↻]`** — **default steering** if `in_progress` todo exists
2. For a work/state change, **read** `plan.md` / `design.md` from disk (if they exist); Q&A/status answers directly
3. **Steering only:** requirement-complete correction within the current task → **resume first open task** (no new Task unless scope widened)
4. **Addition:** update artifacts before any `app/**` / `internal/**` / `*.proto` edit
5. **TodoWrite** `merge: true` — reconcile compact `Assess / Change / Verify` or standard lifecycle + inner ids; **if session has 0 TodoWrite so far, bootstrap the selected profile now**
6. Then implement / commit

| Message type | Action |
|--------------|--------|
| **Steering / correction** | Fix current `in_progress`; **continue queue** — do not reset plan |
| Same locked path, more work | **New plan Task + design patch first**, then todos, then code |
| New scope/path | Re-lock Path; rebuild requested outcome → sibling surfaces → source-of-truth contracts → technical surfaces → `impact-scope` → full ship/pre-merge command set; choose profile; bootstrap compact `Assess / Change / Verify` or standard Wave 1 (`merge: false`) |
| Pure Q&A | Answer directly; preserve todos unchanged |
| User says 提交/push/done / 推送 | Compact `Verify` or standard `L-Verify` + todo/plan reconcile + **部署清单 in reply before** any `git commit` / `git push` Shell |

### Final reconcile (before done/complete/verified wording)

1. **Read** `plan.md`
2. **TodoWrite** `merge: true` — standard-profile lifecycle + N+2/N+3, or compact `Assess / Change / Verify`, match the file
3. **L-Artifacts** (standard coordination) or **Verify** (compact coordination) must be `completed` when claiming cycle complete

### Example — Wave 1 bootstrap

```json
{
  "merge": false,
  "todos": [
    { "id": "L-Entry", "content": "SOP entry: path locked + CodeGraph or skip", "status": "in_progress" },
    { "id": "L-Design", "content": "design.md committed + confirmation gate passed", "status": "pending" },
    { "id": "L-Plan", "content": "plan.md committed + envelopes", "status": "pending" },
    { "id": "L-Implement", "content": "Task 0 + Tasks 1…N + per-slice test strategy", "status": "pending" },
    { "id": "L-Review", "content": "Task N+1 code review", "status": "pending" },
    { "id": "L-Verify", "content": "Task N+2 verification", "status": "pending" },
    { "id": "L-Close", "content": "Task N+3 branch finish", "status": "pending" },
    { "id": "L-Memory", "content": "sangfor-memory capture-or-skip", "status": "pending" },
    { "id": "L-Artifacts", "content": "design/plan aligned with delivery", "status": "pending" }
  ]
}
```

### Example — Phase transition + plan step

```json
{
  "merge": true,
  "todos": [
    { "id": "L-Entry", "content": "SOP entry: path locked + CodeGraph or skip", "status": "completed" },
    { "id": "L-Design", "content": "design.md committed + confirmation gate passed", "status": "in_progress" }
  ]
}
```
