---
name: sangfor-memory
description: Use when capturing, updating, cleaning, reviewing, or recalling user memory in local global storage for SOP alignment, including cycle-close memory gates and palace-indexed retrieval
---

# Sangfor Memory

## Purpose

Handle user memory as a **Memory Palace** — local-global SOP subsystem with short-term buffers, long-term indexed entries, progressive recall, and consolidation gates.

- **STM → LTM:** session/runtime notes promote only through **Session Gate** (Reusability Gate + fusion).
- **Recall:** L0 → L1 → L2 progressive load (`references/retrieval-playbook.md`).
- **Capture-or-skip** at each qualified engineering SOP cycle close after **L0 recall** (normative: `references/memory-policy.md`).
- Keep memory bounded via **Sleep Pass** consolidation — merge, supersede, volume-priority deprecation (**no calendar TTL**).

## Memory Palace layout (local)

| Store | Path | Role |
|-------|------|------|
| **LTM** | `~/.sangfor-sop/memory/` | Stable entries, palace map, room briefs, index |
| **STM** | `~/.sangfor-sop/runtime-memory/` | Session/cycle buffers — not default cross-session recall |

LTM canonical tree: `palace-map.md`, `memory-index.md`, `rooms/<wing>/<room>/room-brief.md`, `entries/<ID>.md`. Legacy flat `memory/<ID>.md` remains valid until migrated.

STM subtrees (`references/memory-policy.md` §Short-term memory): `working-notes/`, `episode-buffer/`, `quarantine/`.

## Pre-write checklist (Tier A — before creating an LTM entry)

Confirm **all** before writing; if any fails, use **capture-or-skip** or STM quarantine instead.

- [ ] **L0 recall:** scanned palace map + index for merge/update targets (`references/retrieval-playbook.md`).
- [ ] **Index:** `memory-index.md` row planned or updated.
- [ ] **Palace:** `Wing`, `Room`, `Locus`, `Layer` assigned; `room-brief.md` and `palace-map.md` updated if new room/wing.
- [ ] **Fusion:** **Fusion / Evolution Decision** chosen (`merge` | `update` | `new` | `archive old`).
- [ ] **Reusability:** §Reusability Gate — all three tests pass (or rewrite/skip).
- [ ] **Anti-patterns:** §Anti-patterns — none apply.
- [ ] **Naming:** `ID` = `MEM-YYYYMMDD-<kebab-slug>`; file = `entries/<ID>.md` (or legacy root path).

## Reusability Gate (hard — Tier A / LTM promotion)

Every LTM capture MUST pass. If any fails, **do not** promote — emit **`memory-skip:`** or keep in `quarantine/` only.

1. **Cross-project test.** **Rule** alone must apply in a **different** repository tomorrow.
2. **Pattern test.** **Trigger / Context** describes a **class** of situations, not one commit or chat.
3. **Standalone-rule test.** **Rule** is imperative and self-contained; repo names and paths belong in **Evidence**.

## Anti-patterns — do NOT capture as LTM

Put these in commit messages, PR text, project docs, or changelogs instead:

- One-time event logs, project-locked rules without lifted abstraction, transcript-only evidence.
- Restating canonical docs — link; don’t duplicate.
- Single-artifact metrics, quota filler.

## Consolidation gates

### Session Gate (once per qualified SOP cycle close)

1. **L0 recall** for this workstream (`references/retrieval-playbook.md` §Cycle-close L0).
2. Drain STM: merge `working-notes/` into `episode-buffer/` summary for the cycle.
3. For each episode/quarantine candidate: Reusability Gate → promote to LTM **or** discard **or** leave in `quarantine/` (cap per policy).
4. **Capture-or-skip:** one Tier A LTM row **or** `memory-skip: <reason>`.
5. Record `memory-gate: satisfied` in the cycle closeout receipt. Reuse that result for final reporting and unchanged push retries; do not rerun L0/policy/retrieval for the same cycle.

### Sleep Pass (scheduled consolidation)

Run when policy cadence or volume signals fire — not on calendar expiry of entries.

- Merge duplicates per Room; archive superseded with `Supersedes` / index **Successor**.
- Refresh `room-brief.md` and `palace-map.md`; discard orphan archives.
- **`caveat` layer** and **vitality: high** — last candidates for priority deprecation.
- Optional: distill **pattern** layer from repeated procedures after ≥ 3 verified reuses.

Full steps: `references/memory-policy.md` §Sleep Pass.

## Capture-or-skip (cycle close)

After Session Gate steps 1–3, **either** one Tier A LTM capture passing §Reusability Gate, **or**:

`memory-skip: <one-sentence reason>`

This decision runs once per qualified cycle. An existing valid `memory-gate: satisfied` is terminal evidence for that cycle, including after a remote push failure.

### Qualification boundary

Invoke this closeout only for an artifact-backed engineering cycle, a behavior/contract/deliverable change, or a verified reusable lesson/preferences update. Pure Q&A, writing, translation, acknowledgements, and read-only reports use **implicit skip**: do not load this Skill or Memory policy merely to emit a skip line. If the request later changes files or delivery state, it becomes a qualified engineering cycle.

## Storage Boundary (hard rule)

- User memory data is local-only — **do not** commit raw/runtime stores to this repository.
- Repository `references/` files are policy/templates only.

## Trigger Conditions

1. **Qualified engineering SOP cycle close** — artifact-backed or behavior/contract/deliverable change: L0 recall + Session Gate + capture-or-skip.
2. **Task start / reuse** — L0→L1→L2 recall when habits or prior fixes may apply.
3. **Update** — outcome changes confidence, scope, vitality, or palace coordinates.
4. **Sleep Pass** — duplicates, conflicts, volume over soft targets, or scheduled pass.

## Operating References

- `references/memory-policy.md`
- `references/memory-index.md`
- `references/retrieval-playbook.md`
- `references/palace-map-template.md`
- `references/room-brief-template.md`
- `references/templates/memory-entry-template.md`

## Process

1. Ensure LTM scaffold exists (`palace-map.md`, `memory-index.md`; create from templates if missing).
2. Determine trigger (recall / cycle close / update / Sleep Pass).
3. **Recall path:** L0 → L1 → L2 per playbook; emit `memory-recall:` block when a hit affects action.
4. **Cycle close:** Session Gate → capture-or-skip with §Pre-write checklist if capturing.
5. **Tier A** minimum fields + palace coordinates; **Tier B** full template when promoted after reuse.
6. Fusion against index; update room brief + map; archive orphans per policy.
7. Return §Output Contract summary.

## Output Contract

- Trigger type
- **Recall:** L0/L1 hits or `none` (+ optional `memory-recall:` block)
- **STM:** promoted / discarded / quarantined counts
- **Cycle outcome:** `captured` + `ID`, **or** `skipped` + `memory-skip:` line
- Items created/updated/archived; vitality/confidence changes
- Fusion actions (`merge` / `update` / `new` / `archive old`)
