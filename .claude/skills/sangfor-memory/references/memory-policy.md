# Memory Policy (Layer 1)

## Scope

This policy defines how SOP memory is managed in local global storage for local-only operation — **Memory Palace** model: short-term buffers, long-term indexed entries, progressive recall, two consolidation gates.

- **LTM (long-term):** `~/.sangfor-sop/memory/` — palace map, index, room briefs, entries.
- **STM (short-term):** `~/.sangfor-sop/runtime-memory/` — cycle/session buffers; not default cross-session recall.
- User memory is local-first and must not be committed as raw/runtime data.
- Memory exists to make SOP/skills increasingly aligned with user habits.

### LTM directory layout

```
~/.sangfor-sop/memory/
  palace-map.md              # L0 wing/room navigation
  memory-index.md            # L0 filtered lookup
  rooms/<wing>/<room>/
    room-brief.md            # L1 room summary (≤ 15 lines)
  entries/
    MEM-YYYYMMDD-<slug>.md   # L2 canonical entry path
  archive/                   # supersession provenance only
```

Legacy flat `memory/MEM-*.md` at repository root of the memory folder remains valid until migrated; new captures use `entries/`.

### Short-term memory (STM)

Path: `~/.sangfor-sop/runtime-memory/`

| Subtree | Role | Lifecycle |
|---------|------|-----------|
| `working-notes/` | Current-session working context | Merge into episode at cycle close or discard |
| `episode-buffer/` | Cycle summary drafts (“what happened / outcome”) | Session Gate input |
| `quarantine/` | Reuse candidates failing Reusability Gate or lacking evidence | Max **5** files or **1** cycle retention; then discard or promote |

STM content **must not** satisfy the SOP memory gate alone — only **LTM** Tier A capture or `memory-skip:` counts.

## Non-Automatic Rule Evolution

Memory entries MUST NOT automatically become mandatory SOP/skill rules.

## Capture-or-Skip Rule (SOP cycle close)

At each qualified engineering SOP completion/review cycle—artifact-backed, behavior/contract/deliverable-changing, or containing a verified reusable lesson—after invoking **`sangfor-memory`**:

Pure Q&A, writing, translation, acknowledgements, and read-only reports use **implicit skip**. They do not load the Memory Skill/policy merely to record `memory-skip:` and do not run Session Gate unless a reusable lesson/preferences update independently triggers Memory.

1. **L0 recall** per `retrieval-playbook.md` (cycle-close section).
2. **Session Gate** — drain STM (`working-notes` → `episode-buffer` → promote/discard/quarantine).
3. Then do **exactly one** of:

1. **Capture:** one **Tier A** entry that passes the skill’s **Reusability Gate** and avoids **Anti-patterns** (`SKILL.md`), **or**
2. **Skip:** record in the session summary one line:  
   `memory-skip: <one-sentence reason>`  
   (e.g. no verified outcome, nothing abstract enough to reuse, or capture would be an anti-pattern).

Do **not** invent filler entries to satisfy a quota. Optional: if the cycle produced a **durable negative learning** that still passes the Reusability Gate, capture it as **reflection** Tier A instead of skip.

Operational detail: **Pre-write checklist**, **Reusability Gate**, and **Anti-patterns** live in `sangfor-memory` `SKILL.md`.

## ID and filename convention (local entries)

- **ID pattern:** `MEM-YYYYMMDD-<kebab-slug>` — date is entry **creation** date (`YYYY-MM-DD`); `<kebab-slug>` is lowercase ASCII **semantic** words (tool/domain/concept), not a bare timestamp.
- **One file per entry:** filename **`MEM-YYYYMMDD-<kebab-slug>.md`** exactly matching the `ID` (no `.txt` / random prefixes).
- **Preferred path:** `~/.sangfor-sop/memory/entries/<ID>.md`.
- **Human-readable:** slug should allow scanning `ls` without opening the file (e.g. `MEM-20260511-go-import-path-ascii`, not `MEM-20260511-085903`).
- **Palace coordinates** on every LTM entry: `Wing`, `Room`, `Locus`, `Layer` (see `memory-index.md`).

## No calendar expiration (lifecycle)

- Memory entries **do not** auto-expire by date. Do **not** use `TTL`, “expire at”, or “archive because review date passed” as the primary retirement mechanism.
- Entries leave `active` recall only through:
  1. **Fusion / consolidation:** merge into a canonical entry, or mark **superseded** / **archived** when a newer rule replaces the old one.
  2. **Explicit discard:** human decides an entry has no reuse value after consolidation review.
  3. **Volume pressure:** when active count exceeds the soft targets in **Memory Volume Control**, **deprecate by priority** (see below)—not by age alone.

### Priority deprecation under volume caps

When consolidation cannot absorb growth and active entries exceed soft targets, archive or merge the **lowest-value** candidates first. Typical ranking signals (apply in context, no fixed formula):

- Superseded or overlapping rule already covered by a stronger canonical entry.
- Lowest confidence / weakest evidence / never reused when relevant.
- Most project-specific or chat-bound (violates reusability); prefer keeping abstract rules.
- **`caveat` layer** and **vitality: high** — deprecate only after other candidates exhausted.

Age **may** be one tie-breaker among equals; it must **not** be the sole or default eviction rule.

## Allowed Memory (local-only)

Memory entries are local-only (default under `~/.sangfor-sop/memory/` and `~/.sangfor-sop/runtime-memory/`).
Repository files under `.claude/skills/sangfor-memory/references/` are policy/templates only, not memory entry storage.

- Decision memory: stable design/process decisions with rationale.
- Procedure memory: repeatable playbooks/checklists.
- Reflection memory: short postmortems with evidence and corrective rule.

Each local memory item should be:

- Traceable (source task/session/doc path).
- Actionable (clear rule or trigger/response pattern).
- Complete with `Confidence` and `Sensitivity` (from the Layer 2 template), unless using Tier A quick capture. Calendar-based TTL is **not** used; optional dates in entries are documentation only and do **not** trigger automatic archive.
- Indexed in local memory index (for example `~/.sangfor-sop/memory/memory-index.md`).
- Labeled with user-habit relevance (why it helps personalization).

## Forbidden In-Repo Memory

Do not commit:

- Any memory entries (raw or curated) from local memory stores.
- Raw chat transcripts.
- Full tool logs or terminal dumps.
- Embeddings / vector index files / graph DB files.
- Unclassified personal or sensitive data.

## Retention and Size Control

- Keep entries concise and deduplicated.
- Merge repeated learnings into one canonical entry.
- Remove or archive stale entries when superseded.

### Archive retention after consolidation (local)

After moving superseded or low-value rows under a local **`archive/`** directory (or marking them `archived` in `memory-index.md`):

- **Keep** an archived file **only** when it carries **supersession provenance**: the active canonical entry documents **`Supersedes`** pointing at that file, **or** the index lists a non-empty **Successor (active)** for that archived row (lineage from old wording → new rule).
- **Discard** (**explicit discard**: delete the file and remove its index row) anything archived **without** such a successor link — e.g. one-time event logs, project-locked chatter with no abstract lift, anti-pattern captures, or disposable edits already irrelevant after consolidation.

The **`archive/`** subtree is **not** a second recall corpus; optional provenance only. Do not retain orphan archives “just in case” — that violates volume discipline and dilutes retrieval.

## Memory Volume Control (guided)

- Keep memory intentionally small; avoid accumulation without reuse value.
- Repository-wide active memory target: **<= 60** entries (**soft target**, not a hard blocker).
- Per tag/domain active memory target: **<= 12** entries (**soft target**, not a hard blocker).
- If a new entry exceeds a target, prefer consolidation first; add new entries when distinct reuse value is clear.
- Prefer updating an existing entry over creating a near-duplicate.
- During cleanup/review, reject entries that duplicate existing rules without stronger evidence.

## Consolidation gates

### Session Gate (every SOP cycle close)

Runs inside **`sangfor-memory`** at cycle close — before capture-or-skip:

1. L0 recall (`retrieval-playbook.md`).
2. Consolidate `working-notes/` into the cycle’s `episode-buffer/` artifact (one file per cycle is enough).
3. Evaluate episode + quarantine items: promote to LTM (Tier A + Reusability Gate) or explicit discard.
4. Enforce quarantine cap (≤ 5 files); drop oldest without evidence.
5. Proceed to capture-or-skip for any **additional** net-new LTM lesson from the cycle.

### Sleep Pass (scheduled consolidation)

- Run at least once every **two weeks**, or earlier when quality signals appear (duplicate growth, conflicting rules, volume over soft targets, low-confidence drift).
- At each Sleep Pass:
  - Merge duplicates **within the same Room**; archive superseded sides with `Supersedes` / index **Successor**.
  - Refresh `rooms/<wing>/<room>/room-brief.md` and `palace-map.md`.
  - Apply **Archive retention after consolidation**: delete archived files (and index rows) with **no** successor link.
  - Downgrade confidence/vitality when outcomes regress.
  - If still above volume soft targets, apply **priority deprecation** (see **No calendar expiration**).
  - Optional: promote **`pattern`** layer entry when ≥ 3 verified reuses of the same procedure cluster.
  - Update index status (`active` / `archived`; optional `merge_candidate`).

## Two-Tier Capture Model (lightweight by default, local-only)

- **Tier A (local quick capture):** minimum fields: `ID`, `Title`, **`Wing` / `Room` / `Locus` / `Layer`**, `Tags` (**1–3**), `Trigger / Context`, `Rule`, `Evidence` (short pointer OK), **`Fusion / Evolution Decision`** (must include `Action:`). Optional **Vitality** (default `medium`). Optional free-text **Optional notes**; **no** calendar expiry.
- **Tier B (local curated):** promoted local entries should satisfy the full template fields in this policy.
- Move entries from Tier A to Tier B only after reuse evidence is observed; do not force full curation on first capture.

## Fusion and Second Evolution Rule (required)

- Each new capture must be compared with existing index candidates (same trigger, tag, or similar rule intent).
- Required decision per capture: `merge` | `update` | `new` | `archive old`.
- When outcomes conflict with an existing rule, adjust scope/non-scope and downgrade confidence before adding new variants.
- Prefer evolving one canonical entry over keeping many weakly different duplicates.

## Index Rule (avoid endless search)

- `palace-map.md` + `memory-index.md` are the **L0** entry points (`retrieval-playbook.md`).
- Every LTM entry must have one index record and a Room brief listing when active.
- Retrieval: L0 index/map → L1 `room-brief.md` → L2 entry file — not full-text scan across all entries.

## Self-Evolution Rule

Memory should evolve through a controlled loop:

1. Capture candidate memory from real work.
2. Enforce **capture-or-skip** each SOP cycle (Tier A capture passing Reusability Gate, or documented `memory-skip:`).
3. Gate with this policy (Tier A minimum for local quick capture; full template completeness for Tier B local curated entries).
4. Fuse with existing memory (`merge` / `update` / `new` / `archive old`).
5. Use in later tasks and collect outcome.
6. Re-score `Confidence` and update scope/non-scope.
7. Consolidate, merge, supersede, or priority-archive when caps or quality signals demand it—not on a calendar TTL.

## Layering Rule

- Layer 1 (this file): governance and boundaries.
- Layer 2 (`.claude/skills/sangfor-memory/references/`): templates — entry, palace map, room brief, retrieval playbook.
- Layer 3 LTM (`~/.sangfor-sop/memory/`): palace map, index, rooms, entries, archive.
- Layer 3 STM (`~/.sangfor-sop/runtime-memory/`): working-notes, episode-buffer, quarantine.
