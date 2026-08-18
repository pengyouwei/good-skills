# Plan body sections — mandatory vs optional

Real plans (e.g. cross-service BFF migrations) often need **shared context blocks** between the header and implementation tasks. Keep **DRY**: define each block **once** in the plan body; tasks **reference** sections (Verification §D, Legacy L4, etc.) instead of duplicating tables.

**Typical order** (adjust when needed):

1. Header metadata + `## Multi-perspective checklist` + `## Pass gate (implementation tasks)`
2. Optional context blocks (this file) — as scope requires
3. `## SOP execution envelope` — Task 0 + closing tasks
4. Implementation Tasks 1…N
5. Optional tail: `## Verification`, `## Deferred`, `## Task order` *(may also live before tasks if executors need them early)*

---

## Mandatory (standard coordination plans)

| Section | Where |
|---------|--------|
| Header fields | `Execute with`, `Design`, `SDD gate`, `Approved`, `Work type`, `Goal`, … |
| `## Multi-perspective checklist (mandatory)` | Header |
| `## Pass gate (implementation tasks)` | Header (once) |
| `## SOP execution envelope` | Task 0 + N+1…N+3 |
| Implementation tasks | Steps + `Pass gate: default` or `task-specific` line |
| `## Verification (pre-merge)` §A | **100%** on each plan-delta production file (create/modify only) + selected test strategy and scoped command |

Compact coordination plans use `compact-coordination-profile.md` instead: one compact eligibility record, one execution checklist, and focused verification/close evidence. Production source changes still require their selected `test-first` / `test-required` / `verification-only` strategy, test integrity, and file-scoped evidence; documentation-only changes use relevant content/lint/link checks.

---

## Recommended when applicable

### `## File structure (planned)`

**When:** Multi-file / multi-service change; decomposition not obvious from tasks alone.

**Before locking paths:** When CodeGraph is **configured-indexed**, run **`codegraph_explore`** or **`codegraph_impact`** on shared entry symbols (per **`use-sangfor-sop/references/codegraph-usage-by-phase.md`**) so the file map reflects real call chains — not Grep-only guesses.

**Contains:** Path → responsibility table; optional **coverage matrix** (service × BFF × owning Task).

```markdown
## File structure (planned)

| Path | Responsibility |
|------|----------------|
| `pkg/foo/bar.go` | … |

### Coverage matrix (optional)

| Component | Scope in this plan | Task |
|-----------|-------------------|------|
| `bff-cti` | Gateway mount | Task 9 |
```

*Skill cue:* `sangfor-writing-plans` **File Structure** section — lock decomposition before tasks.

---

### `## Deprecation / migration inventory` (optional)

**When:** Replacing old patterns, deleting legacy code, or URL/API breaking changes.

**Contains:** Old → new mapping table; **what must NOT remain** after merge; which Task clears each item; CI/`rg` ban rules if any.

**Not required** for greenfield features. Prefer citing `design.md` decisions; plan adds **executable** delete/ban lists.

---

### `## Verification (pre-merge)`

**When:** **Every** plan (§A mandatory). Add §B–F when runtime, integration, deploy, cross-service, E2E, or token scope applies (header **Integration tests** line should point here).

**Contains** (subsections as needed — **define once**, tasks reference § labels):

| Subsection | Purpose |
|------------|---------|
| **SOP compliance record** | plan checkbox sync, review SHAs, memory-skip/capture, RED evidence gaps |
| **Impact scope** | Authoritative diff baseline → direct modules → reverse-dependency transitive closure → affected service roots/global gates; exclusions with proof or `full-repo` fallback reason |
| **A. Unit tests & coverage** | File-level table — **100%** on each production file this plan creates or materially modifies, plus selected test strategy |
| **A′. Test integrity (business logic)** | Explicit rule: no production semantic change **only** for green tests; defect vs spec-approved vs test-fix routing |
| **B. Integration tests** | `-tags=integration`, prerequisites |
| **C. Local runtime / ports** | Processes, ports, `make run` / health checks |
| **D. Manual / script E2E** | `curl` matrix, env vars, expected status/reason |
| **E. Credentials / tokens** | How to obtain test tokens; human-in-loop OK with PR note |
| **F. Regression guards** | `rg`/script scans, contract tests |
| **AC / REQ traceability** | **Mandatory** for `Work type: feature` \| `defect` — every REQ/AC → Task \| Deferred \| zero-code (see Self-Review #1). For `other`, map normative bullets if any. |

```markdown
## Verification (pre-merge)

> Tasks 9 / 17: smoke per **§D**; coverage per **§A**.

### Impact scope

`impact-scope: baseline=<authoritative diff base>; changed-files=<fingerprint>; direct-modules=<owners>; transitive-modules=<reverse dependency closure>; affected-services=<deployable roots>; global-gates=<applicable gates>; excluded-services=<service + proof>; fallback=none | full-repo — <reason>`

Use repository/CI ownership and dependency/build metadata. Unmapped or ambiguous files, unavailable baseline, stale/incomplete graphs, unrepresented dynamic/generated coupling, repository global triggers, or an authoritative whole-repo command without an affected mode require `full-repo`; never infer scope from direct imports alone.

### A. Test evidence & coverage (plan delta only)

**Scope rule:** **100%** applies to every production source file this plan creates or materially modifies. Files in the same package/module that this plan does not touch remain outside the plan-delta coverage denominator, but are still subject to repository/CI gates and the resolved full ship set.
Every changed production file has fresh, file-scoped evidence; this coverage requirement is independent of the selected TDD order.

**§A finalize (mandatory before execution handoff):** List **every** such file (exhaustive). Each row’s **Change** is exactly one of: `create` | `modify` | `exclude` (exclude requires explicit human sign-off + reason). **Forbidden** hedge language in path or Change cells: 「若新建」「若改」「或等价」「if needed」「optional」「maybe」. While a Task still decides structure (e.g. new vs extend file), mark the section **`§A draft`** in a one-line note; that Task (or the next Task before handoff) must **finalize** §A — soft/conditional §A at finalize = plan defect.

**Coverage and test-order separation:** Prove 100% using the applicable repository/CI metric (normally line + branch) with fresh file-scoped evidence. The TDD strategy is selected independently: low-risk explicit mappings can use `test-required` and still reach 100% without RED; state machines can use `test-first`; `verification-only` applies only when no product semantics are added. Coverage does not replace runtime, integration, deploy, or cross-service evidence.

| Production file | Change | Test strategy | Required evidence | Command / how to scope |
|-----------------|--------|---------------|-------------------|------------------------|
| `pkg/foo/bar.go` | modify | `test-required` | Named behavior/branch matrix or authoritative numeric threshold | `go test ./pkg/foo/...` plus scoped report/readback |
| `pkg/foo/new.go` | create | `test-first` | Regression/branch matrix and any repository-required threshold | same package focused test plus applicable full gate |

**Measurement:** Prefer behavior assertions first, then diff- or file-scoped coverage when a numeric threshold is authoritative. Package-level commands are valid run commands; do not treat a package aggregate as proof of an individual file’s named obligations.

**Risk-calibration scenarios (category examples, not fixed thresholds):**

| Scenario | Appropriate evidence |
|----------|----------------------|
| Low-risk explicit mapping or adapter | `test-required`; assert mapping and boundaries, then reach 100% without requiring RED-first |
| State machine, retry, or complex branching | `test-first` when failure-first adds assurance; enumerate transitions and reach 100% |
| Security or compatibility contract | `test-first` when semantics are unclear; reach 100% plus integration or negative-boundary evidence |

Document **approved per-file exclusions** only with human sign-off (generated stubs, `main`, etc.) — never leave scope implicit.

### AC / REQ traceability (mandatory for feature / defect)

| ID | Disposition | Task / note |
|----|-------------|-------------|
| REQ-… / AC-… | Task N \| Deferred \| Zero-code this plan | … |

### A′. Test integrity (business logic)

- **Forbidden:** change existing product semantics **solely** because a test failed while `design.md` / AC are unchanged.
- **Allowed:** fix **real defects** (cite symptom + evidence in the owning Task); implement **approved** spec/AC behavior; **behavior-neutral** refactor; **correct the test** when the test was wrong.
- **Closing audit (Task N+2):** any production behavior diff vs pre-change baseline must map to one of the allowed rows above.

### D. E2E curl matrix
…
```

Closing envelope **Task N+2** executes this section (or project default test command if section absent).

---

### `## Operational metrics & reconciliation` (optional)

**When:** MQ/Kafka/batch ingest, snapshot UPSERT/DELETE, or any work where upstream reports **message/row volume** but the database holds **distinct entities** by natural key.

**Policy:** **`../../references/ingest-sync-operational-metrics.md`** — do **not** treat `COUNT(table)` as equal to upstream “pushed rows” unless the design is append-only.

**Contains:** Metric table (ingest vs persisted), reconciliation formula, log/SQL verification commands, integration **build tag** note.

Closing envelope **Task N+2** runs reconciliation evidence when this section exists.

---

### `## Deferred (explicit)`

**When:** Iteration boundary matters — items **explicitly not** in this plan (even if mentioned in design future work). Also use for **Scope closure**: components named in Goal/Architecture/File structure that this cycle will **not** code (pair with Self-Review #2). For surfaces already complete, prefer a one-line **「本 plan 无代码变更」** under File structure or Deferred rather than silence.

```markdown
## Deferred (explicit)

- `file-service` Gateway — no proto HTTP yet; separate slice
- CI lint for proto paths — follow-up
- `bff-*` thin shell — 本 plan 无代码变更（AllowedDomain/注册已具备）
```

Reduces scope creep during execution. Distinct from design **Out of scope** (plan = what we **will not execute this cycle**).

---

### `## Task order (suggested)` (optional)

**When:** Tasks have dependencies, parallel tracks, or non-obvious sequencing (Task 11 after 9+8, etc.).

```markdown
## Task order (suggested)

Task 1 → 2 → … → 8 → 9 ∥ 13 → 11 → 15 → 17 → 12

- Task 11 depends on Task 9 + Task 8 at least one path green.
- Task 15 expects **0 hits** after Task 11.
```

Executors may reorder only with human approval when dependencies allow parallel work.

---

### Per-Task `**Structural probe:**` (recommended)

**When:** Task creates or modifies symbols used across files (handlers, shared query functions, proto RPCs consumed by BFF, ES repo methods).

**Authoring** — optional line after **Files:** (omit for docs-only / SQL-only / single-file local edits):

```markdown
**Structural probe:** `codegraph_impact("searchTicketsForCTIList")` — before Step 1 when CodeGraph indexed; else `N/A — <reason>`
```

**Executing** — controller runs probe before dispatch; implementer runs probe before TDD when line present and indexed. Policy: **`use-sangfor-sop/references/codegraph-usage-by-phase.md`**.

---

## Living plan annotations (execution-time)

**Progress visibility:** **`[sop]`** per lifecycle phase — **`sop-lifecycle-progress.md`**; **`[plan]`** per inner step — **`plan-execution-progress.md`**; **`[sop↻]`** / **`[plan↻]`** after unrelated chat.

Not authored upfront as empty placeholders. During execution, **append** to task steps when useful:

- Commit SHA / short hash on completed steps
- **Deviation / equivalent adopted** (e.g. auth bypass vs original Step 1)
- **Residual** risks for follow-up tasks
- **Evidence pointer** (`§D2 passed`, review range `base..head`)

Keeps `plan.md` as the single progress + audit surface (`artifact-model`).

---

## Gap checklist vs compact-coordination template

Use when reviewing a real `plan.md` against SOP:

| Real-plan block | In SOP before this doc? | Action |
|-----------------|-------------------------|--------|
| `Execute with` | Yes | Keep in header |
| `Pass gate` | Yes | Header once |
| File structure table | Skill text only | **Optional section template** |
| Service coverage matrix | No | Under file structure |
| Legacy deprecation inventory | No | **Optional** when migrating |
| Verification §A (100%) + §A′ integrity | Partial | **Mandatory §A + §A′** (**§A finalize**, no hedges); §B–F optional by scope |
| Verification §B–F + SOP record | Partial (Integration Tests line) | **Optional** subsections when scope requires |
| Operational metrics / ingest vs COUNT | No | **Optional section** + `ingest-sync-operational-metrics.md` |
| Deferred | No | **Optional section**; required when Scope closure / orphan AC needs Deferred disposition |
| Task order graph | No | **Optional section** |
| Per-Task structural probe | No | **Optional line** on cross-file Tasks — `codegraph-usage-by-phase.md` |
| AC / REQ traceability in Verification | Soft / optional | **Mandatory** for `feature`/`defect` (Task \| Deferred \| zero-code) |
| Per-task `Review risk:` | Execute-time only | **Authoring-time** on Tasks 1…N; `high` for authz/contract/migration/isolation |
| Scope closure (Goal/Arch → owner) | No | Self-Review #2 — Tasks ∪ Deferred ∪ zero-code line |
| Per-task Pass gate line | Yes | Reference header |
| SOP envelope Task 0 / closing | Yes | Missing in old real plan — add on migrate |
