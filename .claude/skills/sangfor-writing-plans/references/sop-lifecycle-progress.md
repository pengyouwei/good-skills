# SOP lifecycle progress (mandatory, compact)

**Applies:** Any thread on the **standard coordination chain** from **Path: locked** through **L-Artifacts**.

**Pairs with:** `plan-execution-progress.md` (`[plan]` = inner implementation steps). Emit **`[sop]`** on **lifecycle phase** changes; emit **`[plan]`** on **Task/step** completion during **L-Implement** and closing tasks.

**Goal:** Prevent “implemented Tasks 1…N but forgot review / verify / memory” — low token, cross-platform (no dependency on a single IDE Plan UI).

---

## Mode

**`SOP_CYCLE`** — from first lifecycle todo / **L-Entry** through **L-Artifacts** checked.  
Overlaps **`PLAN_EXECUTION`** during L-Implement…L-Memory. Side chat ≠ cancel — **re-anchor** (read `plan.md` if it exists) then continue.

---

## One-line progress (required on phase change)

**Exactly one `[sop]` line** when a lifecycle `- [ ]` becomes `- [x]` (or on re-anchor). Prefer **`Document language:`** for the arrow clause when `plan.md` exists.

**Template:**

```text
[sop] {phase_id} | {lifecycle_checked}/{lifecycle_total}✓ | → {next phase or action ≤12 words}
```

| Token | Meaning |
|-------|---------|
| `{phase_id}` | Current active phase: `L-Entry` … `L-Artifacts` |
| `{lifecycle_checked}/{lifecycle_total}✓` | Checked rows in **`## SOP lifecycle envelope`** (or session todos before plan exists) / **9** |
| `→` | Next lifecycle phase or concrete action |

**With inner plan active** (optional second line in the **same** reply only when ending an implementation step — do not duplicate on pure phase handoff):

```text
[plan] T{n}/{N} s{m} | {impl_checked}/{impl_total}✓ | → {next impl step ≤12 words}
```

**Re-anchor** (unrelated user message or session resume):

```text
[sop↻] {phase_id} | {lifecycle_checked}/9✓ | 续至L-Artifacts → {next}
```

English: `[sop↻] … | resume→L-Artifacts · {next}`.

Before `plan.md` exists, omit `[plan]` until L-Plan commits the file.

---

## When to emit

| When | Lines |
|------|-------|
| Path locked + lifecycle todos created | 1 — `[sop] L-Entry \| 0/9✓ \| → …` |
| Each lifecycle phase completed | 1 — `[sop]` |
| Each implementation step (L-Implement, N+1…N+3) | 1 — `[plan]` per `plan-execution-progress.md` |
| After side chat | 1 — `[sop↻]` (+ `[plan↻]` if in PLAN_EXECUTION) |
| **Done** wording | Standard coordination: **L-Artifacts** + N+2 evidence + memory gate; compact coordination: **Verify** + evidence + memory gate |

**Platform todos are mandatory** — update the native API **in the same turn** as lifecycle checkboxes (`use-sangfor-sop/references/platform-todo-sync.md`). Do not paste full checklist into chat.

---

## Done wording

Only after **L-Artifacts**, **L-Memory** (or `memory-skip:`), **L-Verify**, and inner **N+2** for a standard coordination plan; or **Verify** with evidence and capture-or-skip for a compact coordination plan: “SOP 周期完毕 / SOP cycle complete”.
Else: `SOP 进行中` or `[sop]` / `[plan]` lines only — not “完成”.
