# SOP lifecycle envelope (mandatory, standard coordination workflow)

This nine-phase envelope applies to `SOP coordination profile: standard`. A change that passes every criterion in `compact-coordination-profile.md` uses the compact `Assess` / `Change` / `Verify` track instead. If risk or scope grows, upgrade before the next production edit and bootstrap this full envelope.

**Purpose:** One **outer** checklist that mirrors the **entire** Sangfor SOP chain in `use-sangfor-sop` § Single workflow — so agents do not forget design, planning, review, verification, memory, or artifact gates after long runs.

**Relationship to inner plan:**

| Layer | Section in `plan.md` | Scope | Archived |
|-------|----------------------|-------|----------|
| **Lifecycle (outer)** | `## SOP lifecycle envelope` | Entry → design → plan → implement → review → verify → close → memory → artifacts | **Yes** — committed in `plan.md` |
| **Implementation (inner)** | Tasks 1…N + `## SOP execution envelope` | Executable build steps, Task 0, N+1…N+3 | **Yes** — same `plan.md` |

**Dual track (both mandatory):**

| Track | Role |
|-------|------|
| **Platform Todo** | **Live execution rail** — must use native API every session (`platform-todo-sync.md`) |
| **`plan.md` checkboxes** | **Archived SSOT** — commit for 沉淀; must match todos each step |

Before `plan.md` exists, **only Track A** is available — still **required**, not optional.

**Auto-derive rule:** Do **not** invent phases. Copy rows from the table below into every new or extended `plan.md`. Wording may follow **`Document language:`**; **phase ids** (`L-Entry` … `L-Artifacts`) stay English for parsers and `[sop]` lines.

---

## Phase table (canonical — keep in sync with `use-sangfor-sop`)

| Phase id | SOP step | Skill(s) | Done when |
|----------|----------|----------|-----------|
| **L-Entry** | 1 — entry | `use-sangfor-sop` | Skill loaded; **Path: locked**; CodeGraph gate done (**configured-indexed**, **`codegraph-skip:`**, or **`codegraph-fallback:`**) per `codegraph-optional-gate.md` |
| **L-Design** | 2 — design | `sangfor-brainstorming` | **`design.md`** committed; design confirmation gate passed (resolved human decisions or self-reviewed with none); structural explore when indexed |
| **L-Plan** | 3 — plan | `sangfor-writing-plans` | **This `plan.md`** committed; multi-perspective checklist complete; lifecycle + execution envelopes present; file map informed by impact/explore when indexed |
| **L-Implement** | 4–5 — classify + execute | `sangfor-test-driven-development` + header **`Execute with:`** | Tasks **1…N** checked; each production slice has RED→GREEN evidence or valid verification-only skip evidence; Task **0** done |
| **L-Review** | 6 — review | `sangfor-requesting-code-review` / `sangfor-receiving-code-review` | Task **N+1** done; no open Critical/Important |
| **L-Verify** | 7 — verification | `sangfor-verification-before-completion` | Task **N+2** done; fresh **full** tier evidence |
| **L-Close** | 7 — branch finish | `sangfor-finishing-a-development-branch` | Task **N+3** branch option executed; worktree hygiene |
| **L-Memory** | 8 — memory | `sangfor-memory` | Capture-or-skip: Tier A row **or** `memory-skip:` |
| **L-Artifacts** | Completion hard gates | `use-sangfor-sop` § gates | `design.md` / `plan.md` match delivered behavior; no code-only “done” |

**Mapping:** L-Implement covers SOP steps 4–5. L-Review…L-Memory align with execution envelope **N+1…N+3** — do not skip lifecycle rows when those tasks complete; check **both**.

---

## `## SOP lifecycle envelope` — paste into `plan.md`

Place **immediately after** the plan header block (after **`## Multi-perspective checklist (mandatory)`** or after optional body sections if your team puts lifecycle last — **pick one placement per repo and keep it stable**; default: **before** `## Pass gate (implementation tasks)`).

When **authoring** `plan.md`, pre-check **L-Entry**, **L-Design** if already done in session.

```markdown
## SOP lifecycle envelope (mandatory)

Full-workflow checklist — derived from `use-sangfor-sop` § Single workflow.  
**Progress:** one `[sop]` line on phase change — `references/sop-lifecycle-progress.md`.  
**Inner plan:** Tasks 1…N below remain the archived implementation checklist.

- [ ] **L-Entry** — `use-sangfor-sop`: Path locked; CodeGraph gate (`configured-indexed` | `codegraph-skip:` | `codegraph-fallback:`)
- [ ] **L-Design** — `design.md` committed + confirmation gate passed (`Design confirmation:`); explore similar in-repo patterns when indexed
- [ ] **L-Plan** — this `plan.md` committed (multi-perspective + envelopes + Tasks 1…N)
- [ ] **L-Implement** — Task 0 + Tasks 1…N; each slice executes `test-first`, `test-required`, or `verification-only`; only test-first loads `sangfor-test-driven-development`
- [ ] **L-Review** — Task N+1 (`sangfor-requesting-code-review`)
- [ ] **L-Verify** — Task N+2 (`sangfor-verification-before-completion`)
- [ ] **L-Close** — Task N+3 branch finish (`sangfor-finishing-a-development-branch`)
- [ ] **L-Memory** — `sangfor-memory` capture-or-skip (Task N+3)
- [ ] **L-Artifacts** — `design.md` / `plan.md` aligned with delivery; artifact gate satisfied
```

## `## SOP live-state checklist` — paste after lifecycle envelope

This checklist is the script-free shared state surface across Cursor, Claude, Codex, Gemini, and Copilot. Update it together with platform todos.

```markdown
## SOP live-state checklist

- [ ] Platform todos created
- [ ] Platform todos reconciled with `plan.md`
- [ ] Review gate done
- [ ] Verification gate done
- [ ] Memory gate done or skipped
- [ ] Artifact gate done
```

---

## Session bootstrap (before `plan.md` exists)

When **Path: locked** and the thread will use the **standard coordination chain** (not pure Q&A and not a plan eligible for compact coordination):

1. **Immediately** call the platform todo API — see **`use-sangfor-sop/references/platform-todo-sync.md`** Wave 1 (not optional).
2. Create **9 todos**: **L-Entry** … **L-Artifacts** (one item per phase id); set active phase `in_progress`.
3. Complete **L-Entry** when path + CodeGraph gate (`configured-indexed`, `codegraph-skip:`, or `codegraph-fallback:`) are satisfied — **in the todo tool**, not chat-only.
4. On each phase completion: update **platform todo** + (once `plan.md` exists) matching `- [ ]` in **`## SOP lifecycle envelope`** — **same turn**.
5. At **Task 0**: Wave 2 inner todos (Task 0 … N+3) per `platform-todo-sync.md`.
6. Emit **`[sop]`** per `sop-lifecycle-progress.md` on **phase** transitions.

| Skill reference | **Must call** |
|-----------------|---------------|
| `TodoWrite` | Cursor / Claude **TodoWrite** |
| `TodoWrite` | Codex **`update_plan`** |
| `TodoWrite` | Gemini **`write_todos`** |
| `TodoWrite` | Copilot **`sql`** → session **`todos`** table |

Platform **Plan mode** is **optional** for L-Design / L-Plan research only — **never** a substitute for Track A todos.

---

## Living updates (scope change mid-cycle)

| Change | Action |
|--------|--------|
| New implementation tasks | Extend Tasks 1…N in **inner** plan; L-Implement stays one row until all tasks done |
| Design / AC change | `design.md` addendum + extend `plan.md`; re-run **L-Design** confirmation gate and **L-Plan** auto-execute gate |
| Re-run review or verify | Uncheck **L-Review** / **L-Verify**; complete again; annotate living notes per `plan-body-sections.md` |
| Addendum slice (locked path) | **New Task in `plan.md` + `design.md` patch + TodoWrite before `app/**` edits**; `[sop↻]`; see `use-sangfor-sop/references/mid-session-addition-gates.md` |

---

## Authoring checklist (`sangfor-writing-plans`)

1. Include **`## SOP lifecycle envelope`** from this file.
2. Include **`## SOP live-state checklist`** from this file.
3. Include **`## SOP execution envelope`** per `plan-execution-envelope.md`.
4. Pre-check lifecycle rows already satisfied before commit.
5. Do not treat lifecycle as optional “meta” — executors use it for **done** wording together with N+2 + N+3.
