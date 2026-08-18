# Plan execution progress (mandatory, compact)

**Applies:** `Execute with:` = `sangfor-executing-plans` | `sangfor-subagent-driven-development`, Task 0 → N+3.

**Pairs with:** **`sop-lifecycle-progress.md`** — **`[sop]`** = outer lifecycle phases; **`[plan]`** = inner Tasks/steps (this file).

**Goal:** Don’t lose the active plan after long runs or side chat — **low token** visibility.

---

## Mode

After Task 0: **`PLAN_EXECUTION`** until N+3 done or human stops in writing. Side chat ≠ cancel — **re-anchor** then continue.

**Non-blocking rule:** `[plan]` / `[sop]` lines report progress; they are not checkpoints. Emit the line and continue the next authorized action in the same turn. Do not end a turn only because an implementation task ended, Task N+1 begins, or Task N+2 verification begins.

---

## One-line progress (required)

**Exactly one line** per ping (no table, no heading). Prefer plan **`Document language:`** for the fixed prefix.

**Template:**

```text
[plan] T{n}/{N} s{m} | {checked}/{total}✓ | → {next action ≤12 words}
```

| Token | Meaning |
|-------|---------|
| `T{n}/{N}` | Current task index / implementation task count (envelope 0 / N+1…N+3 use same `T` label) |
| `s{m}` | Step index in this task (omit `s` if task has no numbered steps) |
| `{checked}/{total}✓` | `- [x]` / all `- [ ]` under Tasks 1…N in `plan.md` |
| `→` | Next plan step (short) |

**Re-anchor** (after unrelated user message or session resume — re-read `plan.md` from disk):

```text
[plan↻] T{n}/{N} s{m} | {checked}/{total}✓ | 续至N+3 → {next}
```

English plan: use `[plan↻] … | resume→N+3 · {next}` instead of `续至N+3`.

---

## When to emit (minimize repeats)

| When | Lines |
|------|-------|
| Task 0 done | 1 — opening |
| **End** of each plan step (`- [ ]` → checked) | 1 — after work + `plan.md` update |
| **Start** of task / subagent dispatch | 1 — optional if same reply already ends previous step |
| Command **>~30s** | 1 before run only (`→ running: …`) |
| After side chat | 1 re-anchor, then continue |
| Task N+1…N+3 closing | 1 per closing **task** (not per sub-bullet) |

**Do not** emit separate before+after lines for the same step. **Subagent implementer:** end report with `T{n} s{m} DONE|BLOCKED` — parent emits the one `[plan]` line.

**Mandatory:** sync **platform Todo API** (TodoWrite / update_plan / write_todos / Copilot sql todos) with each step — `use-sangfor-sop/references/platform-todo-sync.md`. Don’t duplicate full todo state in the line.

---

## Done wording

Only after **L-Artifacts + N+2 + N+3** for a standard coordination plan, or **Verify** with fresh evidence + memory capture-or-skip for a compact coordination plan: “SOP 周期完毕 / SOP cycle complete” (not merely “plan complete”). Else: `SOP 进行中` / `plan 执行中` or `[sop]` / `[plan]` lines only.
