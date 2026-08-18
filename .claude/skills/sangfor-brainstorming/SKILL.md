---
name: sangfor-brainstorming
description: "Use before designing a new feature, behavior, scope, contract, or materially different implementation approach; not for read-only analysis or bounded repository-process documentation maintenance."
---

# Brainstorming Ideas Into Designs

Help turn ideas into fully formed designs and specs through natural collaborative dialogue.

Start by understanding the current project context, then ask questions one at a time only where a real human decision is needed. Once the design is concrete, write it, self-review it, and advance automatically unless a human decision item remains or the user requested a review stop.

**CodeGraph (L-Design):** When exploring how similar features work in-repo, prefer **`codegraph_explore`** over Grep-only discovery if CodeGraph is **configured-indexed** — per **`use-sangfor-sop/references/codegraph-usage-by-phase.md`**. Record `codegraph-fallback:` if repair failed; do not use `codegraph-skip` for unindexed projects without user opt-out.

<HARD-GATE>
- For any implementation work that creates features, fixes defects, or modifies behavior, `design.md` is mandatory in this workflow. Do **not** exit to a non-brainstorm lane just because the work seems small. Only stay out of this skill when the turn is genuinely non-implementation work (for example: pure Q&A, read-only review, or repo-process/documentation maintenance).
- Do not write code, scaffold, or run implementation skills until a committed `design.md` has passed the **design confirmation gate** below: either the user resolved its human decision items, or self-review found **no human decision items** and recorded the auto-advance audit line.
- Once this skill is invoked, do not code, do not commit implementation files, do not open a PR, and do not claim completion before `design.md` is committed.
- If this skill is entered **after** earlier freeform discussion in the thread, treat that as a **late SOP entry**. Prior discussion may inform the spec, but it does **not** replace path lock, the committed in-lane `design.md`, or its self-review. It may resolve decisions when the earlier answer is explicit and citable.
- Do not create `design.md` until **Checklist items 4–6** and **The Process** are satisfied (Phase 1 + lenses, product then technical approaches when meaningful, and every human decision item resolved) **or** all **Collapsed dialogue** requirements below are met with a `Dialogue` + `Rationale` block.
- Do not use **collapsed** without a citable basis (explicit request/answer in thread or a named in-repo document that fully determines the slice).
- Do not treat thread length, path-only agreement, or file-internal analysis as a substitute for dialogue or collapsed rules.
</HARD-GATE>

### Design confirmation gate — self-review auto-advance

When **all** of the following hold after item 8 (spec self-review), for either **`SOP coordination profile: compact`** or **`SOP coordination profile: standard`**:

1. Spec self-review passed and all gaps the agent can safely resolve have been fixed in the document.
2. **No human decision items:** `Residual assumptions / open questions` is empty or contains only non-blocking notes; there is no unresolved scope choice, materially different product/technical trade-off, risk acceptance, missing authority/credential, or irreversible/external action that needs the human.
3. The user did not explicitly request a design review stop.

Then:

- **Skip** checklist **item 9** (do **not** ask the user to review the committed spec), regardless of coordination profile or document size.
- In the **same turn**: commit `design.md` (if not already), record in the file header or supplement:

```markdown
**Design confirmation:** `self-reviewed — no human decision items`
```

- Immediately invoke **`sangfor-writing-plans`** (item 10) in the same turn. The usual “do not add `plan.md` in the same turn as the first `design.md` commit” rule is waived under this gate for both coordination profiles.
- Treat the committed design + audit line as confirmed for planning.

**Still stop and ask** only when a human decision item exists or the user requested review. Do not label a material trade-off as a “non-blocking note,” silently accept risk/authority, or skip writing `design.md` when a spec is required.

### Collapsed dialogue (exception only)

Phase 1 uses dialogue when the design contains human decision items; see **Checklist items 4–6** and **The Process**. Collapsed dialogue is the evidence-backed path when the request or a named in-repo document already determines the slice and asking would be ceremonial.

**Use collapsed dialogue only** when all of: (1) a citable explicit request/answer in-session or named in-repo design doc determines the slice, (2) residual risk is low or already explicitly accepted, (3) no human decision item remains, and (4) `design.md` starts with the block below. **Do not** use thread length, file-internal analysis, path-only agreement, or token saving as the basis.

When the user requested SOP only **after** earlier freeform discussion, add one more guard: do **not** treat vague earlier turns as approval-by-default. Explicit earlier answers may resolve named decisions; otherwise ask only for the residual human decision item before writing `design.md`.

```markdown
**Dialogue:** `collapsed`  
**Rationale:** <1–3 sentences: what prior turn or doc replaced multi-turn Q&A>  
**Residual assumptions / open questions:** <bullets; empty only if none>
```

## Work types (feature / defect / other)

Classify the work up front in the session (one value per design doc — see `references/work-types.md`):

- **`feature`** — new capability or requirements-driven change
- **`defect`** — bug, regression, or behavior that does not meet expectations
- **`other`** — neither of the above (e.g. refactor, tooling, ops, one-off); same file shape, depth per `work-types.md`

**Single-artifact rule:** The written design is always **one file** with **Phase 1 — Analysis**, **`## Specification (SDD)`**, and **Phase 2 — Technical approach** (see `references/artifact-model.md`, `references/sdd-design-checklist.md`). Do not maintain a second, parallel naming scheme in this repository.

## Multi-perspective plan review

**Design phase:** keep **`Work type`** accurate — **`plan.md`** will enforce **mandatory** CEO / Eng / Design / DevEx **minima** by type (**`sangfor-writing-plans`** + **`sangfor-writing-skills/references/plan-review-perspectives-hub.md`**), with **no Waiver**, **no `N/A`**, and **scope-bound confirmation** when UI/DevEx surfaces are absent. Local cues: `references/plan-review-perspectives.md`.

**SDD in design:** **`design.md`** MUST include **`## Specification (SDD)`** (scope, REQ with RFC 2119, AC tracing MUSTs, edge cases/assumptions; NFRs and contracts when applicable) per **`references/artifact-model.md`** and **`references/sdd-design-checklist.md`**. Depth scales by **`Work type`**; **`other`** stays concise but not vague.

**Artifact language:** Before first write, resolve locale per **`references/artifact-locale.md`**; **`design.md`** header MUST include **`Document language:`**; human-review prose in that language (mandatory English section headings unchanged).

## Anti-Pattern: "This Is Too Simple To Need A Design"

Every implementation project goes through this process. A todo list, a single-function utility, a config change — all of them. "Simple" projects are where unexamined assumptions cause the most wasted work. The design can be short (a few sentences for truly simple projects), but you MUST write and self-review it. A separate human document review is required only when the design confirmation gate finds a human decision item or the user requested it.

## Checklist

You MUST create a task for each of these items and complete them in order:

1. **Classify work type (`feature` / `defect` / `other`)** — set `**Work type:**` in `design.md` (see `references/work-types.md`); **ensure path** (`doc_root` / `iteration` / `requirement` / `frontend|backend`, filename aliases) was **locked in session** in **use-sangfor-sop**; if not, confirm before first write (see **Paths** in that skill)
2. **Explore project context** — check files, docs, recent commits
3. **Offer visual companion** (if topic will involve visual questions) — this is its own message, not combined with a clarifying question. See the Visual Companion section below.
4. **Complete Phase 1 – Analysis in dialogue** — one question at a time, **product / PM voice** (goal/scope/value for **feature**; symptoms/expected behavior for **defect**; concise outcome framing for **other**). For **`feature`**, run **multi-role lenses** from `references/multi-role-lenses.md` when scope or impact warrants — engineering joins as a **complexity guardrail**, not to draft architecture in Phase 1. For **`defect`**, use `references/defect-analysis-lenses.md` when impact warrants; for **hands-on investigation** (repro, evidence, no fix before root cause), follow **`sangfor-systematic-debugging`**, then **summarize** in the eventual spec. **Exception — *Collapsed dialogue*** only as in the section above (required `Dialogue` + `Rationale` block, etc.); if unsure, do not collapse.
5. **Propose approaches in two layers** (when meaningful) — **(5a) Product approaches** (2–3): what/for whom/value slice; record under Phase 1. **(5b) Technical approaches** (2–3): how to build the locked product slice; record under Phase 2. Order is fixed: product first, then SDD shape, then technical. In **chat** for the normal dialogue path before the first on-disk `design.md`. Under ***Collapsed dialogue***, the same content may appear **in** `design.md` **only if** the user has **seen or confirmed** those trade-offs; otherwise do not collapse. If already covered in item 4’s thread, a **short recap** is enough before item 6. See `work-types.md` and `artifact-model.md` **Phase perspective**.
6. **Resolve the design draft** — Cover **Phase 1 + Specification (SDD) + Phase 2** before the on-disk file. Use thread dialogue for human decision items; when the request and evidence already determine the draft with no such item, self-resolve it and record the citable basis instead of asking for a ceremonial go-ahead. Phase 1 stays product-facing; SDD covers Scope and REQ/AC; Phase 2 includes the applicable technical lenses.
7. **Write design doc (first on-disk `design.md`)** — single file: `{doc_root}/{iteration}/{requirement}/{frontend|backend}/design.md` (see `references/artifact-model.md`) with **Phase 1**, **`## Specification (SDD)`**, and **Phase 2**, matching what you agreed in item 6, then commit. Set **`Document language:`** per **`references/artifact-locale.md`** (resolve from user rules, thread language, or system locale); write reviewer-facing prose in that language. Do not continue if `design.md` is not committed.
8. **Spec self-review (SDD)** — satisfy **`references/sdd-design-checklist.md`**. Fix every self-resolvable gap in `design.md` and commit before item 9.
9. **Run the design confirmation gate** — when no human decision items remain, record `Design confirmation: self-reviewed — no human decision items` and continue in the same turn. Ask the user only for the specific unresolved decision/authority item or when they explicitly requested review; after the answer, update and re-run self-review.
10. **Transition to implementation** — invoke **sangfor-writing-plans** immediately after item 9 passes. Same-turn `design.md` commit → `plan.md` is allowed whenever the gate auto-advances. Cite `design_path` and `design_commit` in the handoff.

## Process Flow

```dot
digraph brainstorming {
    "Explore project context" [shape=box];
    "Visual questions ahead?" [shape=diamond];
    "Offer Visual Companion\n(own message, no other content)" [shape=box];
    "Ask clarifying questions" [shape=box];
    "Propose product approaches" [shape=box];
    "Propose technical approaches" [shape=box];
    "Present design sections" [shape=box];
    "Human decision items\nbefore write?" [shape=diamond];
    "Write design doc" [shape=box];
    "Spec self-review\n(fix inline)" [shape=box];
    "Human decision items?" [shape=diamond];
    "Invoke sangfor-writing-plans skill" [shape=doublecircle];

    "Explore project context" -> "Visual questions ahead?";
    "Visual questions ahead?" -> "Offer Visual Companion\n(own message, no other content)" [label="yes"];
    "Visual questions ahead?" -> "Ask clarifying questions" [label="no"];
    "Offer Visual Companion\n(own message, no other content)" -> "Ask clarifying questions";
    "Ask clarifying questions" -> "Propose product approaches";
    "Propose product approaches" -> "Propose technical approaches";
    "Propose technical approaches" -> "Present design sections";
    "Present design sections" -> "Human decision items\nbefore write?";
    "Human decision items\nbefore write?" -> "Present design sections" [label="yes — ask and revise"];
    "Human decision items\nbefore write?" -> "Write design doc" [label="no"];
    "Write design doc" -> "Spec self-review\n(fix inline)";
    "Spec self-review\n(fix inline)" -> "Human decision items?";
    "Human decision items?" -> "Write design doc" [label="yes — resolve and update"];
    "Human decision items?" -> "Invoke sangfor-writing-plans skill" [label="no — self-reviewed"];
}
```

*(Implementation note: the digraph is the **ideal** order; the **HARD-GATE** and **collapsed** exception add a real branch **before** “Write design doc” that is not drawn — the diagram is not an excuse to skip **Checklist items 4–6** or *Collapsed…* when applicable.)*

**Default next step after** items 7–9: invoke **`sangfor-writing-plans`** to produce the implementation plan. **Do not** skip it unless the user explicitly says they do not want a separate implementation plan. The only skill for turning the confirmed design into `plan.md` is `sangfor-writing-plans`.

## The Process

**Understanding the idea:**

- Check out the current project state first (files, docs, recent commits)
- Before asking detailed questions, assess scope: if the request describes multiple independent subsystems (e.g., "build a platform with chat, file storage, billing, and analytics"), flag this immediately. Don't spend questions refining details of a project that needs to be decomposed first.
- If the project is too large for a single spec, help the user decompose into sub-projects: what are the independent pieces, how do they relate, what order should they be built? Then brainstorm the first sub-project through the normal design flow. Each sub-project gets its own spec → plan → implementation cycle.
- For appropriately-scoped projects, ask questions one at a time to refine the idea
- Prefer multiple choice questions when possible, but open-ended is fine too
- Only one question per message - if a topic needs more exploration, break it into multiple questions
- Focus on understanding: purpose, constraints, success criteria

**Exploring approaches (two layers):**

- **Product approaches (Phase 1):** 2–3 options on what/for whom/value slice; recommend one. Engineering may challenge complexity here as **guardrails only** (`multi-role-lenses.md` Lens B)—do not draft architecture in this step.
- **Technical approaches (Phase 2):** 2–3 options on how to build the locked product slice; recommend one (`technical-lenses.md`).
- Present each layer conversationally with recommendation and reasoning; do not collapse both layers into one undifferentiated “approaches” dump
- Lead with your recommended option and explain why

**Presenting the design:**

- Once you believe you understand what you're building, present the design
- Scale each section to its complexity: a few sentences if straightforward, up to 200-300 words if nuanced
- Ask after a section only when it contains a real human decision item; otherwise continue and let the written spec + self-review provide the quality gate
- Cover in order: Phase 1 (problem/value/product approaches/guardrails) → SDD (scope/REQ/AC) → Phase 2 (technical approaches, architecture, components, data flow, error handling, testing)
- Be ready to go back and clarify if something doesn't make sense

**Design for isolation and clarity:**

- Break the system into smaller units that each have one clear purpose, communicate through well-defined interfaces, and can be understood and tested independently
- For each unit, you should be able to answer: what does it do, how do you use it, and what does it depend on?
- Can someone understand what a unit does without reading its internals? Can you change the internals without breaking consumers? If not, the boundaries need work.
- Smaller, well-bounded units are also easier for you to work with - you reason better about code you can hold in context at once, and your edits are more reliable when files are focused. When a file grows large, that's often a signal that it's doing too much.

**Working in existing codebases:**

- Explore the current structure before proposing changes. Follow existing patterns.
- Where existing code has problems that affect the work (e.g., a file that's grown too large, unclear boundaries, tangled responsibilities), include targeted improvements as part of the design - the way a good developer improves code they're working in.
- Don't propose unrelated refactoring. Stay focused on what serves the current goal.

## After the Design

**Documentation:**

- Write the validated design (spec) to `{doc_root}/{iteration}/{requirement}/{frontend|backend}/design.md` (see `references/artifact-model.md`)
  - Align `doc_root`, `iteration`, `requirement`, and `frontend`/`backend` with the session or `artifact_path`; do not invent path segments
- Include **`## Specification (SDD)`** with **Scope** (In/Out), **Requirements** (`REQ-…`, RFC 2119), **Acceptance criteria** (`AC-…` tracing MUSTs), and **Edge cases / assumptions**; add **NFRs** and **Interfaces and contracts** when applicable (`references/sdd-design-checklist.md`)
- For non-trivial or ambiguous designs, include at least one overview diagram in `design.md`; trivial/localized work may omit diagrams
- Use elements-of-style:writing-clearly-and-concisely skill if available
- Commit the design document to git

**Spec Self-Review (SDD):**
After writing the spec document, run the **Self-review gate** table in **`references/sdd-design-checklist.md`** and fix gaps in `design.md` before the design confirmation gate. In addition:

1. **Placeholder scan:** Any "TBD", "TODO", incomplete sections, or vague requirements? Fix them unless tracked as **Open questions** with explicit delivery impact.
2. **Internal consistency:** Do Phase 2, REQ/AC, and Decisions align?
3. **Scope check:** Is this focused enough for a single implementation plan, or does it need decomposition?
4. **Ambiguity check:** Could any **MUST** be interpreted two different ways? If so, narrow the wording or split REQ ids.
5. **Diagram check:** Non-trivial or ambiguous designs need at least one overview diagram; trivial/localized designs do not.
6. **MUST / AC:** Every **MUST** has ≥1 **AC** (or an explicit downgrade with rationale in **Decisions**).

Fix any issues inline and commit, then run the design confirmation gate.

**Design Confirmation Gate:**
After the spec review loop passes, classify residual items. With none, record `Design confirmation: self-reviewed — no human decision items` and proceed immediately to planning. With any, ask one focused question naming the decision and its delivery impact; after the answer, update the spec and re-run self-review. Never request a general document review merely because the spec is standard-profile, long, or newly committed.

**Implementation:**

- Invoke the **`sangfor-writing-plans`** skill to create a detailed implementation plan (default; see terminal-state note above for explicit waiver only).
- Do NOT invoke any other implementation skill. **`sangfor-writing-plans`** is the next step.

## Key Principles

- **One question at a time** - Don't overwhelm with multiple questions
- **Multiple choice preferred** - Easier to answer than open-ended when possible
- **YAGNI ruthlessly** - Remove unnecessary features from all designs
- **Explore alternatives in two layers** - Product approaches in Phase 1, technical approaches in Phase 2 (in **chat** for dialogue path, or in-spec **only** under *collapsed* rules and honest residual risk)
- **Phase 1 stays product-facing** - Early engineering = complexity guardrail, not implementation prose in Phase 1
- **Decision-based validation** - Ask for human judgment only where the outcome actually depends on it; self-review and auto-advance otherwise
- **Collapsed is exceptional** - Default to dialogue; *collapsed dialogue* requires criteria + the **`Dialogue` block** in the spec
- **Be flexible** - Go back and clarify when something doesn't make sense

## Optional V0 Supplemental Lens (Non-Gating)

This lane uses an add-on package, not inline templates.

- **Dynamic load trigger:** when user explicitly asks for v0 migration references, or when normal brainstorming is not converging and an extra lens is needed.
- **Load skill:** `sangfor-v0-supplemental-kit`
- **Scope:** brainstorming-only supplement (`Outcome Card`, `Approach Stress Test`, `Plan Handoff Anchors`)
- **Contract:** when loaded, satisfy the add-on Output Contract.
- **Hard rule:** this add-on is non-gating and must not replace checklist items 4-6, the design confirmation gate, or `design.md` requirements.

## Visual Companion

A browser-based companion for showing mockups, diagrams, and visual options during brainstorming. Available as a tool — not a mode. Accepting the companion means it's available for questions that benefit from visual treatment; it does NOT mean every question goes through the browser.

**Offering the companion:** Offer it only when the user explicitly requests visual output, or a visual choice would change scope or acceptance criteria. Do not interrupt ordinary brainstorming merely because a topic could be illustrated. When an offer is required, offer it once for consent:
> "Some of what we're working on might be easier to explain if I can show it to you in a web browser. I can put together mockups, diagrams, comparisons, and other visuals as we go. This feature is still new and can be token-intensive. Want to try it? (Requires opening a local URL)"

**This offer MUST be its own message.** Do not combine it with clarifying questions, context summaries, or any other content. The message should contain ONLY the offer above and nothing else. Wait for the user's response before continuing. If they decline, proceed with text-only brainstorming.

**Per-question decision:** Even after the user accepts, decide FOR EACH QUESTION whether to use the browser or the terminal. The test: **would the user understand this better by seeing it than reading it?**

- **Use the browser** for content that IS visual — mockups, wireframes, layout comparisons, architecture diagrams, side-by-side visual designs
- **Use the terminal** for content that is text — requirements questions, conceptual choices, tradeoff lists, A/B/C/D text options, scope decisions

A question about a UI topic is not automatically a visual question. "What does personality mean in this context?" is a conceptual question — use the terminal. "Which wizard layout works better?" is a visual question — use the browser.

If they agree to the companion, read the detailed guide before proceeding:
`sangfor-brainstorming/visual-companion.md` (in this repository: `.claude/skills/sangfor-brainstorming/visual-companion.md`)
