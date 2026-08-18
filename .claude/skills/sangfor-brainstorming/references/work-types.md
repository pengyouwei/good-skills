# Work types: what kind of change is this?

Pick **one** value per design doc. Use the same words in the spec header (`**Work type:** …`) so the type is obvious without a separate legend.

| Value | Meaning |
|--------|--------|
| **`feature`** | New capability: product/behavior change, new flows, requirements-driven work. |
| **`defect`** | Something is **wrong**: bug, regression, or behavior that does not meet agreed expectations. |
| **`other`** | Neither of the above: refactor, tooling, build/ops, docs-only, or small bounded work. The same two-phase file still applies for implementation work, though it may be short (see below). |

## Phase split (all work types)

- **Phase 1 — Analysis** is written in a **product / PM voice**: problem, users/consumers, value, in/out of scope, success criteria, non-goals. Include **product approaches** (2–3 when meaningful): trade-offs about **what** to deliver and for whom (MVP vs fuller scope, journey splits, rollouts framed as product slices)—**not** how to implement.
- **Engineering may join Phase 1 early** to **challenge product complexity** (kill over-scoped or undeliverable requirements). That participation is a **guardrail**, not a license to put architecture, modules, APIs, file paths, or build plans into Phase 1. Record only short **constraints / vetoes** in business language (see Lens B in `multi-role-lenses.md`).
- **`## Specification (SDD)`** contracts the locked product slice in observable REQ/AC language (avoid encoding a chosen tech path into MUSTs).
- **Phase 2 — Technical approach** is the **engineering voice**: **technical approaches** (2–3 when meaningful) plus architecture, data/control flow, failure modes, and verification ideas (`technical-lenses.md`). Do not re-open product scope here unless you return to Phase 1.

## `feature` — new capability

- **Phase 1 (Analysis) must cover at least:** goal, in/out of scope, users/consumers, success criteria, **product approaches** (or explicit N/A when a single product shape is already locked), constraints/non-goals when helpful, and any **engineering guardrails** (complexity vetoes only).
- **Multi-role lenses (Phase 1):** For substantive or high-impact features, apply the **Product / value**, **Engineering / delivery (guardrail)**, and **Design / experience** challenges in `references/multi-role-lenses.md` in dialogue, then **summarize** in Phase 1 (not a second artifact). For bounded features, a concise pass or a one-line **N/A** with reason is enough.
- **Phase 2 (Technical approach):** **technical approaches** (or N/A), then architecture, components, data and control flow, failure modes, and test/verification idea at a high level. For **non-trivial** work, structure the technical content with **`references/technical-lenses.md`** (boundaries/interfaces, data/consistency, operations/observability, security/compliance). Trivial, localized work may use a **short** Phase 2 and explicit `Technical lens: N/A` with reason where a lens has nothing to add.

## `defect` — wrong behavior or regression

- **Phase 1 (Analysis) must cover at least:** current vs expected behavior (user-/operator-observable), repro or evidence, blast radius, known prior changes, and **root cause or hypothesis + how you will confirm**. Prefer product-facing wording for expected behavior; deep fix design waits for Phase 2. For **non-trivial** defects, structure the analysis with **`references/defect-analysis-lenses.md`**. Hands-on investigation should follow **`sangfor-systematic-debugging`**; Phase 1 **records** the outcome of that discipline. Even trivial defects still require `design.md`; they may use a **short** Phase 1 with per-lens N/A as appropriate.
- **Phase 2 (Technical approach):** **technical approaches** for the fix when meaningful, then fix design, side-effect check, and **regression / verification** plan. Use **`references/technical-lenses.md`** with emphasis on **blast radius** and **interfaces**, **data** side effects, **ops** (rollback, verification signals), and **security** when relevant; skip product-style lenses that do not apply.

## `other` — not a net-new feature nor a user-visible defect

- **Examples:** internal cleanup, test harness, build, migration without behavior change, documentation-only when agreed, one-off engineering tasks.
- **How deep to go:** use the same file (Phase 1, **`Specification (SDD)`**, Phase 2) for implementation work. Phase 1 still states **outcome and non-goals** in plain language; technical approaches live in Phase 2. For truly trivial, bounded tasks, keep sections short rather than skipping the file; **`other`** follows the **concise** SDD requirements in **`sdd-design-checklist.md`**. **Do not** invent a second artifact style. If Phase 2 touches **runtime, data, or deploy**, use **`technical-lenses.md`** selectively; otherwise a concise Phase 2 is fine.

## Routing

- Use **`use-sangfor-sop`** first, then **`sangfor-brainstorming`** for implementation work. If a later stage is invoked without the required spec/plan, **stop** and return to the missing step (see `README.md` workflow section).

## Multi-perspective plan gates (`plan.md`)

When **`sangfor-writing-plans`** produces **`plan.md`**, **mandatory** multi-perspective **minima** apply **by this file’s `Work type`**. Single source of truth: **`../../sangfor-writing-skills/references/plan-review-perspectives-hub.md`** (**Mandatory by work type**, **No skips**, **Scope-bound confirmation**). The checklist lives **inside `plan.md`** — **no `N/A`**, **no Waiver** — do not treat brainstorming dialogue alone as satisfying plan-phase gates.
