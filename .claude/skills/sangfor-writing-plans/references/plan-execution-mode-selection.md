# Plan execution mode — intelligent selection (no human menu)

## Purpose

When **`plan-auto-execute-gate.md`** passes, choose **`sangfor-subagent-driven-development`** vs **`sangfor-executing-plans`** automatically from plan structure and thread context. **Do not** present Subagent vs Inline unless a residual human decision/authority item requires a manual handoff or the human requested a plan review stop; self-fixable gate defects do not qualify.

Record the outcome on `plan.md`:

```markdown
**Execution mode (auto):** `subagent — <one-line rationale>` | `inline — <one-line rationale>`
```

Set **`Execute with (REQUIRED):`** and Pass gate variant to match:

| Mode | `Execute with:` | Pass gate |
|------|-----------------|-----------|
| **subagent** | `sangfor-subagent-driven-development` | **Variant A** |
| **inline** | `sangfor-executing-plans` | **Variant B** |

## Decision order (first match wins)

### 1. Human override in this thread

| Human signal | Mode |
|--------------|------|
| Explicit subagent / delegation / parallel implementers / 「用 subagent」 | **subagent** |
| Explicit inline / same-session continuous / 「本会话连续做」/ 「不要 subagent」 | **inline** |

Record rationale: `human override — <quote or paraphrase>`.

### 2. Compact coordination

**`SOP coordination profile: compact`** → **inline** (unless step 1 chose subagent). See `compact-coordination-profile.md`.

### 3. Platform capability

If the active platform **cannot** dispatch implementer subagents in-session (no Task/subagent tool), → **inline**. Record: `platform — no in-session subagent dispatch`.

### 4. Standard coordination plan — structure heuristics

Evaluate **Tasks 1…N** (implementation tasks only) using plan metadata: **Agent group / logical ownership**, **Stop boundary**, **Files**, and **Review risk**. Adjacent tightly coupled Tasks may form one independently deliverable ownership packet.

#### Prefer **inline** when **any** of:

| Signal | Rationale token |
|--------|-----------------|
| **One** implementation task (N = 1) | `single-task` |
| All tasks share **one** Agent group **and** ≥ 40% file overlap across tasks (same module / directory / call chain) | `tightly-coupled — shared group + files` |
| One coupled ownership unit with N ≤ 2 | `short coupled chain` |
| Entire change fits one focused directory or ≤ 2 production files | `small blast radius` |
| A worker would need full system/session context or broad exploratory discovery | `full context stays inline` |

#### Prefer **subagent** when **any** of:

| Signal | Rationale token |
|--------|-----------------|
| N ≥ 3 **and** tasks are **mostly independent** (different Agent groups **or** &lt; 40% file overlap between adjacent tasks) | `multi-task independent` |
| ≥ 2 **distinct** Agent groups with separable file sets | `multiple agent groups` |
| Tasks span **frontend + backend**, **unrelated packages**, or **independent subsystems** named in **Goal** / **File structure** | `cross-area decomposition` |
| Multiple logical ownership units or **Stop boundary** values imply separate dispatch | `planned ownership boundaries` |

#### Tie-break (standard coordination, ambiguous)

- **N = 2**, same Agent group, shared files → **inline**
- **N = 2**, different groups or low file overlap → **subagent**
- Otherwise → **subagent** (standard-profile multi-step plans default to isolated implementer context per `sangfor-subagent-driven-development` **When to Use**)

Record the winning mode and the **primary** signal(s) in `**Execution mode (auto):**`.

### 5. Self-check before dispatch

If chosen **subagent** but heuristics show **all** tasks are tightly coupled in one file (inline signals dominate), **downgrade to inline** and record `auto-corrected — falsely independent`.

If chosen **inline** but N ≥ 4 with distinct groups, **upgrade to subagent** and record `auto-corrected — scale/context`.

Before keeping **subagent**, confirm the controller can form a bounded task packet that transfers ownership and contains outcome/Tasks, logical ownership, paths or Git range, source contract/constraints, impact closure, provided test strategy, task verification, review-risk rules, attention conditions, and terminal receipt. The worker must be able to own investigation through fixes and re-verification without controller step decisions. If not, downgrade to inline. Fresh Codex workers use `fork_turns="none"`; parent conversation history is not inherited.

## Integration with auto-execute

After mode selection, in the **same turn**:

1. Write `**Execution mode (auto):**` and set **`Execute with:`** + Pass gate variant.
2. Extend authorization: `**Plan execution authorization:** `auto — plan-write gate passed — subagent|inline — YYYY-MM-DD``.
3. Load the matching execution skill; start Task 0 → Task 1 (or compact **Execution** for compact coordination).
4. **Forbidden:** “Which approach?” / “Subagent or Inline?” when gate passed and mode is recorded.

## Manual path only

Resolving another human decision/authority item does **not** create an execution-method checkpoint. Offer Subagent vs Inline only when the human separately requested to choose the execution method (including a requested review stop that explicitly asks for handoff options). Otherwise re-run the gate and auto-select. Record `**Execution mode (auto):** `manual — <human choice>`` only for that explicit choice.

## Cross-references

- `plan-auto-execute-gate.md` — gate + same-turn start
- `sangfor-subagent-driven-development` — **When to Use** (independent tasks, same session)
- `sangfor-executing-plans` — tightly coupled / single-task / compact-coordination default
