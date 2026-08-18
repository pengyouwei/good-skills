# Requirement Document Template

Use this template only when the user explicitly requests Markdown export. The default requirement handoff is the standalone HTML node URL, for example `<demo-or-system-name>需求清单汇总.html#P0-AUTH-02`; do not create Markdown files just to feed SOP.

When Markdown export is requested, use this template for each requirement slice.

```markdown
# <Requirement ID> <Short Title>

Requirement ID: <P1-CORE-01>
Parent: <P1-CORE-00 or ->
Slice: <FOUNDATION|CORE|OPERATIONS|COLLAB|ADMIN>
Node type: <parent capability | child requirement>
Executable by SOP: <yes | no>
Depends on: <ids or ->
Blocks: <ids or ->
Evidence source: <demo name / version / page purpose / dialog / source-assisted + runtime-observed note>
Status: draft
SOP handoff: sangfor-brainstorming -> sangfor-writing-plans

For a parent capability document, use a `-00` requirement ID such as `P1-CORE-00`. Replace detailed page sections with a child requirement tree, dependency map, split rationale, and a handoff note that says the parent is not directly executable by SOP. Use parent documents to help readers understand order and ownership, not to hide implementation work.

## 1. Page Delivery Structure

Requirement documents should be page-first. A reader should understand what to build by reading each page block from top to bottom:

1. page purpose and entry
2. page-local diagram when the page flow is complex
3. page elements such as lists, cards, buttons, tabs, filters, dialogs, forms, timelines, and status indicators
4. page operations and results
5. page fields and data rules

Do not split a requirement into separate global sections for pages, operations, and fields when that forces the implementer to mentally join them back together. Keep elements, operations, and fields under the page or dialog where they appear. Use a summary table only as a navigation aid, not as the main content.

If a page contains a visible variant set, add a page-local variant table before operations. Examples include login providers, registration modes, reset-password steps, channels, roles, tabs, status values, filter values, action types, and dialog modes. Enumerate each visible variant with behavior and evidence status; do not collapse them into a generic noun.

If variants have different implementation paths, validation, actors, integration boundaries, or acceptance criteria, split them into child requirements under one parent capability instead of keeping them in one oversized child. Keep a variant table only for values that share the same implementation and verification path.

### 1.1 Page: <Functional Page Name>

- **Purpose:** <why the page exists>
- **Entry:** <user-visible entry or functional location>
- **Evidence status:** <runtime-observed/source-observed/inferred/blocked>

#### Page Flow / Interaction Diagram

Include this subsection only when the page has branching, multiple actors, state transitions, or a multi-step operation. Choose the diagram orientation that is easiest to read for the specific flow; simple page flows often read better left-to-right, while deep decision trees may read better top-to-bottom. If one flowchart is not enough, add a sequence diagram, state diagram, swimlane, or decision table.

```mermaid
flowchart LR
  A["<entry/page state>"] --> B["<user action or decision>"]
  B --> C["<result/page state>"]
```

#### Page Screenshots

Include browser-captured screenshots for each visible page, dialog, drawer, form, or important state that supports this requirement. At minimum, include the main page state; when the requirement includes an operation form, validation state, confirmation dialog, detail/timeline, or before/after transition, include those as additional attachments. Use seeded/demo-safe values and redact sensitive raw data.

![<short screenshot caption>](../screenshots/<requirement-or-page-state>.png)

<short caption describing what the screenshot proves>

#### Elements

| Element | Type | Behavior / Content | Notes |
| --- | --- | --- | --- |
| <visible label or functional element> | <list/button/form/dialog/tab/status/timeline> | <what it shows or does> | <state, permission, empty state, etc.> |

#### Variants / Modes

Include this subsection only when the page exposes multiple visible kinds of the same capability.

| Variant | Entry / Display | Behavior / Result | Evidence Status |
| --- | --- | --- | --- |
| <login provider / channel / role / status / tab / action mode> | <visible entry or label> | <distinct behavior, validation, or result> | <runtime-observed/source-observed/inferred/blocked> |

#### Operations

| Operation | Trigger | Result | Evidence status |
| --- | --- | --- | --- |
| <operation> | <button/menu/action> | <result state, toast, navigation, timeline entry> | <runtime-observed/source-observed/blocked> |

#### Fields and Data Rules

| Business Field | Appears In | Required | Rules / Value Set |
| --- | --- | --- | --- |
| <business-visible field name> | <form/list/detail/dialog> | <required/optional/conditional> | <validation, enum, redacted example shape> |

### 1.2 Page: <Next Functional Page Name>

Repeat the same structure for each page, dialog, drawer, or major page area that belongs to this requirement.

## 2. Specification (SDD)

### 2.1 Scope

**In scope:** <pages, operations, fields, states covered by this requirement>

**Out of scope:** <likely misunderstandings, backend integrations, production permissions, etc.>

### 2.2 Requirements

- **REQ-<short>-001:** <Subject> MUST <behavior>.
- **REQ-<short>-002:** <Subject> SHOULD <behavior when useful but not essential>.

### 2.3 Acceptance Criteria

- **AC-<short>-001:** <Verifiable behavior tied to one or more MUST requirements>.

### 2.4 Edge Cases / Assumptions

- <Boundary condition or failure mode>.

## 3. Requirement-blocking Demo Bugs / Access Issues

Only include this section when there is a concrete blocker. Do not create a generic unverified bucket for confirmed demos.

| Affected requirement | Symptom | Attempted workaround | Impact | User confirmation needed |
| --- | --- | --- | --- | --- |
| <REQ id> | <what happened> | <what was tried> | <what cannot be decided> | <question/artifact needed> |

## 4. SOP Handoff Notes

- Suggested execution unit: <single requirement | batch with IDs>.
- Required decisions before `design.md`: <questions that must be closed>.
- Traceability anchor: keep `<Requirement ID>` and the source HTML hash URL in the eventual `design.md` and `plan.md`.
```

## Rules

- Use RFC 2119 words for functional requirements.
- Every `MUST` needs acceptance coverage.
- Mark parent capability documents as `Executable by SOP: no/否`; mark child requirement documents as `Executable by SOP: yes/是`.
- Use parent/child structure when the demo shows independent login methods, channel integrations, lifecycle actions, role workspaces, or other visible work units that can be implemented and verified separately.
- Do not make the parent document the only place where child scope is described. Each child must contain enough page-first details, REQ/AC, dependencies, and handoff notes to enter `sangfor-brainstorming`.
- Organize detailed requirement content by page first, then by page-local elements, operations, and fields. Reviewers should not need to cross-reference separate page, operation, and field sections to understand one page.
- Put diagrams at the start of the relevant page block when that page is complex. Use a document-level diagram only when it explains cross-page dependency or execution sequence. Do not force all requirement-internal diagrams to be vertical; choose `LR`, `TD`, sequence, state, or decision-table formats by readability.
- Include page-local element, operation, and form/data field tables whenever the demo exposes pages, actions, forms, or persisted state.
- Enumerate visible variants such as login providers, roles, channels, tabs, statuses, filters, form modes, and action types under the page where they appear.
- Label inferred behavior explicitly.
- Keep evidence examples separate from universal rules.
- Use product/function terms in the body. Routes, component names, storage keys, field keys, and fixture identifiers are internal extraction evidence, not requirement language.
- Minimize authenticated-demo data; use redacted examples or value shapes by default.
- Keep IDs stable once reviewed.
- When Markdown export is generated, keep each Markdown document complete enough to become the input to `sangfor-brainstorming`; otherwise, the standalone HTML node is the source of truth and must contain the complete requirement scope, REQ/AC, dependencies, screenshots, and open questions.
