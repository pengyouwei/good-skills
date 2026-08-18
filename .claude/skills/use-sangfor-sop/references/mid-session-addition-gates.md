# Mid-session additions — hard gates (all platforms)

**Problem this fixes:** Long sessions where the agent followed SOP at session start, then on later user messages (“再加一个视图”“上游字段有了请适配”“提交”) jumped straight to `app/**` / proto / commits with **0 TodoWrite** and **code before `design.md` / `plan.md`**.

**Cursor:** No `UserPromptSubmit` hook. Its User Rule supplies the bounded classification pointer on every message.

**Claude / Codex:** `UserPromptSubmit` supplies the same bounded re-entry pointer.

---

## When this gate applies

Classify every new message from the short pointer **before** deciding whether to load this file. A clear classification must not load this reference.

Load it only when **any** of:

- classification is genuinely ambiguous after applying the five-type pointer;
- a correction or newly discovered fact may invalidate the engineering envelope or a state-bound verification receipt;
- lifecycle recovery finds missing or conflicting state, such as zero platform todos during active implementation or plan/Todo disagreement.

Do **not** load this file merely because Path is locked, work changes or resumes, the message is a clear addition/cancel, production paths will be touched, turns elapsed, or compaction occurred. Clear-path safety actions remain binding through `use-sangfor-sop` and the injected/platform pointer.

**Q&A/read-only: no Status, no plan read, no Todo call.** Open tasks remain intact; re-anchor only if execution resumes in the same turn.

---

## Message classification (mandatory — five types)

| Type | User signal (examples) | Action | New plan Task? |
|------|------------------------|--------|----------------|
| **A. Steering / correction** | 「不要这样」「其实应该是…」「我建议拆」「先别加这个字段」「理解错了」 | `[sop↻]` + Read `plan.md` + **TodoWrite reconcile** → fix **current** `in_progress` task only → **resume first open task** | **No** (unless user explicitly widens scope) |
| **B. Same-path addition** | 「再加一个视图」「顺便支持 X」 | `[sop↻]` `[plan↻]` → update design/plan → new Task → then code | **Yes** |
| **C. New scope / path** | 新需求、新目录、换迭代 | Re-lock Path; Wave 1 todos | New cycle |
| **D. Q&A / status** | 「为什么」「进度如何」 | Answer directly; no Status/plan/Todo; **do not drop open tasks** | No |
| **E. Explicit cancel** | 「不用做了」「放弃这个」「先不做 X」 | Mark affected todos `cancelled`; note in plan; **other open tasks continue** | No |

**Default when unsure:** treat as **A (steering)** if an open `in_progress` implementation task exists — **do not** assume a new feature request.

### Steering / correction (most common mid-flight mistake)

User is often fixing **one misunderstanding or constraint** while implementation is underway — **not** replacing the whole plan.

**Mandatory:**

1. **Read** `plan.md` — identify **first open** checkbox / Task (usually current `in_progress` todo).
2. **TodoWrite** `merge: true` — **keep** all existing lifecycle + inner todos; only adjust the **current** item’s content if the steer changes its wording.
3. Run the **correction invalidation gate**: if the correction exposes an omitted sibling surface, a mistaken source-of-truth contract, an invented model/API/permission concept, a coordination-wording scope cut, or a reduced full verification set, invalidate the prior compact assessment and any state-bound verification receipt.
4. Re-open the engineering envelope, update design/plan when scope changed, and reassess `compact | standard` before the next production edit. Replace tests that encoded the mistaken assumption and observe a corrected RED.
5. Apply the correction in scope of the current task; a small diff is never a reason to preserve an incomplete engineering surface.
6. **Resume** the same open task chain after the fix — emit e.g. `继续 Task N：…`.
7. **Do not** mark unrelated tasks `cancelled` or `completed` because of the steer.

**Forbidden:**

| Anti-pattern | Why |
|--------------|-----|
| Latest user sentence becomes the **only** goal; open plan tasks ignored | Treats steer as new session |
| Drop TodoWrite items and start fresh grep/implement | Loses execution rail |
| Add Task 11 for a one-line correction | Over-scoping |
| User steers on view semantics → agent implements **unrelated** new slice | Mis-classified as B |

**When steering becomes B:** user explicitly adds **new** deliverable (new view, new RPC, new field you must build) — then add Task + design patch before code.

---

## Production paths (no touch before doc + TodoWrite)

Treat as **production** (non-exhaustive):

- `app/**`, `internal/**`, `pkg/**`, `src/**` (service code)
- `**/*.proto`, OpenAPI patches, RBAC/migration SQL under product trees
- Config that changes runtime behavior (not docs-only)

**Docs-first order is mandatory** for additions on a **locked path**:

1. **Classify** — steering (A) | same-path addition (B) | new scope (C) | Q&A (D) | cancel (E) — see **Message classification** below; **default A** if `in_progress` task exists
2. **Emit** **`[sop↻]`** (and **`[plan↻]`** if `plan.md` changes)
3. **Read** current `design.md` + `plan.md` from disk
4. **Update** `design.md` / `plan.md` — new REQ/AC or **Addendum task** (e.g. Task 11) **before** any production edit
5. **TodoWrite** / platform todo API — `merge: true`; add/update inner `task-*` ids; never chat-only progress
6. **Then** implement (TDD if applicable)

**Forbidden patterns (seen in production incidents):**

| Anti-pattern | Why forbidden |
|--------------|----------------|
| `StrReplace` on `app/**` then update `design.md` | Code-before-doc |
| Ship commits, then “回补” plan in a later user turn only | Retroactive doc ≠ gate for that slice |
| Mark `L-Artifacts` / live-state checkboxes done while **Platform todos created** is unchecked | plan-only theater |
| User steers mid-flight → agent abandons open plan tasks | Mis-classified; use type **A** |
| Whole session with **0 TodoWrite** | SOP live rail never engaged |
| User says “提交” → immediate `git commit` without L-Verify + todo reconcile | Skips close gates |
| Commit/push without **分支 / 服务清单 / 脚本清单** handoff | Ops blind spot — use `deployment-handoff-checklist.md` |

---

## Same locked path — additional scope

Examples: new list view, new field adapter, new RPC variant, permission tweak on same requirement folder.

| Step | Action |
|------|--------|
| 1 | Add **Task N+1** (or Addendum section) to committed `plan.md` with checkboxes **open** |
| 2 | Patch `design.md` (REQ/AC or Addendum row) **in the same turn**, before code |
| 3 | **TodoWrite** `merge: true` — new `task-*` `in_progress`; reopen L-Implement / L-Verify if needed |
| 4 | Implement + test |
| 5 | Mark task + plan checkbox + todo **same turn** |

Do **not** reuse “Addendum A 回补” at end of session as a substitute for steps 1–3 **per slice**.

---

## “提交” / “push” / “done” messages

Before `git commit`, `git push`, or wording like “已完成 / 已修复 / 验证通过”:

1. **Read** `plan.md` — all tasks for **this slice** show evidence (commands run)
2. **TodoWrite** — L-Verify, L-Artifacts, inner N+2/N+3 aligned; **0 TodoWrite sessions must bootstrap todos first**
3. **SOP live-state checklist** in plan — every row must match reality (no checking Artifact while Platform todos empty)
4. **Deployment handoff** — output concise **分支 + 服务清单 + 脚本清单** per **`../../references/deployment-handoff-checklist.md`** (show “无需变更” when empty); for `push`/PR, present checklist **in the reply before** any `git push` Shell unless user explicitly waived **the checklist** (not merely “直接推”, which only waives re-asking)

---

## Long-session re-anchor

After **~5+ implementation turns** or any compaction/resume:

- Re-anchor from the current `plan.md` and platform Todo; the first substantive tool is one of those, not a Grep into production paths.
- Do **not** reread this file or `use-sangfor-sop` merely because turns elapsed, an agent wait timed out, or compaction occurred.
- Reload the entry once only when its injected `entry-revision` changed. Load this reference only for the ambiguity, invalidation, or recovery conditions above.

---

## Cross-refs

- `auto-entry-when-no-skill.md` §3 — classification
- `cursor-tools.md` § Re-anchor, § TodoWrite
- `platform-todo-sync.md` — Track A / Track B
- `sangfor-writing-plans/references/sop-lifecycle-envelope.md` — Addendum slice
- `../../references/deployment-handoff-checklist.md` — 提交/push 前分支 + 服务清单 + 脚本清单
