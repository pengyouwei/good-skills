# Multi-perspective plan review hub (Sangfor cross-reference)

## Provenance (maintainers; outside the skills tree)

**Human-maintained repository-root index** holds canonical names, URLs, licenses, and revision pins for external inspiration. **Agent-facing skills do not** repeat third-party product/repo names or ledger-style IDs — use **only** this hub and per-skill **`references/plan-review-perspectives.md`** cues.

**Structural mapping:** The four lens blocks below (**CEO**, **Eng**, **Design**, **DevEx**) organize review posture. They **do not** require installing any vendor-specific slash-command toolkit; detailed vendor install paths stay **out of band** for skill text.

## Named lenses (summarized four-role structure)

Summaries follow this hub’s fixed posture definitions; they are **not** invitations to copy vendor install bundles into prompts.

### CEO / founder plan-review posture

**Declared intent:** rethink the problem, “10-star product,” challenge premises; **four modes:** `SCOPE EXPANSION`, `SELECTIVE EXPANSION`, `HOLD SCOPE`, `SCOPE REDUCTION`.

**Mode definitions (paraphrase of upstream “Philosophy”):**

- **SCOPE EXPANSION:** platonic ideal, push scope up; expansions only via explicit human opt-in.
- **SELECTIVE EXPANSION:** baseline scope bulletproof; surface expansions individually for cherry-pick.
- **HOLD SCOPE:** scope accepted; maximize rigor on failure modes, edges, observability — no silent expand/shrink.
- **SCOPE REDUCTION:** smallest requirement-complete version achieving the approved core outcome; cuts are explicit product decisions, never inferred from a coordination profile.

**Prime directives (title-only shorthand):** zero silent failures; named errors; shadow paths on data flows; interaction edge cases; observability in-scope; diagrams for non-trivial flows; deferrals written down; optimize for 6‑month future; permission to propose fundamentally better approach. (Full prose: CEO lens source indexed at repository root for maintainers — **Prime Directives** section.)

**Review sections (titles):** Architecture; Error & rescue map; Security & threat model; Data flow & interaction edge cases; Code quality; Tests; Performance; Observability & debuggability; Deployment & rollout; Long-term trajectory; Design & UX (when UI).

### Engineering-manager plan-review posture

**Declared intent:** lock execution plan — architecture, data flow, diagrams, edge cases, tests, performance; interactive walkthrough.

**Scope challenge (Step 0, paraphrased):** reuse existing code; minimum change set; complexity smell (>8 files / >2 new services → challenge); search-before-building; mature open-source component check before building established functionality; centralized multilingual/i18n path when multiple languages are in scope; deferred-work file cross-reference; completeness vs shortcut; distribution pipeline when shipping artifacts.

**Review sections:** Architecture → Code quality → Tests → Performance (upstream uses an anti-skip rule).

### Designer plan-review posture

**Declared intent:** rate dimensions **0–10**, explain path to 10, revise plan; separate workflow exists upstream for live visual audits.

**Seven passes (titles):**

1. Information Architecture  
2. Interaction State Coverage  
3. User Journey & Emotional Arc  
4. AI Slop Risk (includes Design Hard Rules, Landing/App classifiers, AI Slop blacklist upstream)  
5. Design System Alignment  
6. Responsive & Accessibility  
7. Unresolved Design Decisions  

**Method:** 0–10 rating loop (rate → gap → fix → re-rate).

### Developer-experience plan-review posture

**Declared intent:** personas, competitive DX benchmarks, “magical moments,” friction tracing before scoring; **three modes:** `DX EXPANSION`, `DX POLISH`, `DX TRIAGE`.

**Passes (titles):** Getting Started; API/CLI/SDK Design; Error Messages & Debugging; Documentation & Learning; Upgrade & Migration Path; Developer Environment & Tooling; Community & Ecosystem; DX Measurement & Feedback Loops (triage may subset passes upstream).

## Mandatory by work type (`plan.md` phase)

**Enforced in:** **`sangfor-writing-plans`** — before **`plan.md`** is treated as **complete** (commit handoff, execution offer, or “plan ready” language). The **`Work type`** line in the plan header **must match** `design.md`.

**Risk-scaled shape:** `SOP coordination profile: standard` follows every row below. `SOP coordination profile: compact` is allowed only after all criteria in `sangfor-writing-plans/references/compact-coordination-profile.md` pass; it records the compact perspectives line defined there. That line must still address all four postures and failure visibility, so compact coordination is a compressed process review rather than a scope or quality reduction.

**Procedure:** In `plan.md`, include the **`## Multi-perspective checklist (mandatory)`** section from the **plan header template** in **`sangfor-writing-plans/SKILL.md`**. **Every checklist row must be checked** and filled with **substantive prose** (tight bullets or several sentences). **Forbidden:** blank rows, pointer-only rows (“see above”), **Waiver**, or **`N/A`** as a substitute for analysis.

### No skips (hard rule for standard coordination plans)

- **No Waiver** for multi-perspective minima — ever.
- **`N/A` is forbidden** as a row outcome. If a lens seems “not applicable,” you still **complete the row** using **scope-bound confirmation** (below).

### Scope-bound confirmation (when UI or DevEx minima would otherwise be thin)

Use when the change has **no user-visible UI** and/or **no developer-facing surface** per `design.md`. The row must still:

1. **Cite `design.md`** (path + heading or short verbatim quote) showing **why** that surface class is out of scope for **this** change.
2. List **residual indirect risks** (e.g. HTTP JSON shape, CLI stderr, config keys) — if none, state **none identified** and why.
3. Map to **plan tasks**: name which tasks could accidentally touch that surface; state **none** if truly isolated.

This is **not** a skip — it is the required completion shape for that lens when scope excludes UI/DevEx work.

### `feature`

| Lens | Mandatory minimum |
|------|-------------------|
| **CEO** | State **exactly one** scope posture aligned with `design.md`: **SCOPE EXPANSION** \| **SELECTIVE EXPANSION** \| **HOLD SCOPE** \| **SCOPE REDUCTION**. After selection, do **not** silently widen or narrow scope in later tasks. |
| **Eng** | Address **Step 0** themes in prose or bullets: reuse existing code vs parallel build; smallest change that meets goal; **complexity challenge** if plan touches **≥ 8 files** or introduces **≥ 3** new classes/services (or equivalent cohesive units); search-before-building note when introducing patterns/libraries; mature open-source component assessment before building established functionality; multilingual/i18n centralization plan when multiple languages are in scope; alignment with deferred-work tracker if the repo uses one; **completeness vs shortcut** (prefer complete error/observability where runtime risk exists); **distribution/publish** if shipping new artifacts. |
| **Design** | **If** user-visible UI/UX is in scope: information hierarchy; **loading / empty / error / success** (partial if relevant); **responsive + accessibility** at headline level. **If not:** **scope-bound confirmation** for Design (see above) — still mandatory. |
| **DevEx** | **If** developer-facing surfaces change (HTTP API, CLI, SDK, library consumers, onboarding/docs-for-developers): first successful use path; **actionable errors / debuggability**; **discoverable docs or examples**. **If not:** **scope-bound confirmation** for DevEx — still mandatory. |

### `defect`

| Lens | Mandatory minimum |
|------|-------------------|
| **CEO** | Default **HOLD SCOPE** on the fix; use **SCOPE REDUCTION** when the plan over-fixes or gold-plates — state explicitly. |
| **Eng** | Blast radius; affected interfaces/data; reuse existing fix points instead of duplicate paths; mature dependency/component check if the defect touches established functionality; centralized multilingual/i18n fix path if locale behavior is involved; **regression** strategy; **verification signals** proving wrong→right; **rollback** if deploy/stateful data involved. |
| **Error & rescue** | Name failure modes implicated by the defect and how the fix ensures **visible** failure behavior (logs/metrics/tests/UI), per CEO prime-directive spirit — no silent regressions. |
| **Design** | **If** user-visible UI/UX is involved: full Design minima as for `feature`. **If not:** **scope-bound confirmation** tying to Phase 1 symptom scope — still mandatory. |
| **DevEx** | **If** developer-facing surfaces are implicated: full DevEx minima as for `feature`. **If not:** **scope-bound confirmation** — still mandatory. |

### `other`

| Lens | Mandatory minimum |
|------|-------------------|
| **CEO** | **HOLD SCOPE** in one substantive paragraph unless the human explicitly requested ambition/expansion review — then name the posture and justify against `design.md`. |
| **Eng** | Smallest change; reuse vs new; mature open-source component check before custom implementation; centralized multilingual/i18n path when multiple languages are in scope; if **≥ 8 files** or **≥ 3** new cohesive units — justify or split plan; if runtime/data/deploy touched — verification note. |
| **Design** | Full UI minima **or** **scope-bound confirmation** — mandatory either way. |
| **DevEx** | Full DevEx minima **or** **scope-bound confirmation** — mandatory either way. |

## Map — Sangfor skill ↔ lens (reference)

| Sangfor skill | Primary lens analogue | When to consult **`references/plan-review-perspectives.md`** |
|---------------|----------------------|--------------------------------------------------|
| use-sangfor-sop | Sequencing of reviews | Strategy / gate ambiguity |
| sangfor-brainstorming | CEO (+ structured problem framing upstream) | Feature framing, scope ambition |
| sangfor-writing-plans | Eng + Design + DevEx | Before freezing `plan.md` |
| sangfor-test-driven-development | Eng tests + CEO failure naming | Coverage / shortcut debates |
| sangfor-systematic-debugging | CEO Error & rescue | Silent failures, evidence |
| sangfor-executing-plans | HOLD SCOPE execution | Scope drift during tasks |
| sangfor-subagent-driven-development | Eng sectional discipline | Dispatch + staged reviews |
| sangfor-dispatching-parallel-agents | Architecture coupling | Parallel edits on shared surface |
| sangfor-requesting-code-review | Structured diff-review packaging | Reviewer context |
| sangfor-receiving-code-review | Anti–rubber-stamp | Triaging feedback |
| sangfor-verification-before-completion | Evidence vs silent failure | Pre-completion claims |
| sangfor-finishing-a-development-branch | Deployment / rollout | Merge / ship |
| sangfor-using-git-worktrees | Dev env friction | Workspace setup |
| sangfor-memory | Narrative discipline (concise) | Lesson capture |
| sangfor-v0-supplemental-kit | Completeness framing | Weak handoff |
| sangfor-writing-skills | Meta authoring quality | Editing skills |

## Contract

1. **Mandatory minima (above)** apply at **`plan.md` authoring** by **`Work type`**; they **do not** replace other Sangfor gates (`design.md`, TDD, verification).
2. **Extensions** (full CEO section-by-section walk, all seven design passes, all eight DevEx passes) remain **discretionary** unless the human asks — but **may not** substitute for the minima table rows in **`plan.md`**.
3. **Portable:** treat detailed prompts as Markdown lenses; optional external tool installs are **human** decisions and **out of band** for skill text.
4. **Copying excerpts elsewhere:** follow applicable **open-source license terms** for any quoted material; confirm with maintainers if unsure.
