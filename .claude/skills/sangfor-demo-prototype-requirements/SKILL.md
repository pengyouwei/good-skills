---
name: sangfor-demo-prototype-requirements
description: Use when extracting requirements from authenticated demos, clickable prototypes, iframe apps, screenshots, recordings, or demo URLs, especially when the output must become dependency-ordered requirement documents.
---

# Demo Prototype Requirements

Convert an inspectable demo prototype into evidence-backed, dependency-ordered requirement documents.

Core principle: **evidence before requirements**. A visible control is not a verified workflow until inspected; unvisited flows stay marked as unverified.

Authentication is part of the product journey. Capture all pre-login / unauthenticated / landing / region-selection / identity-provider selection surfaces that are visible before the user signs in. Do this before asking the user to complete login whenever possible.

Demo prototypes may contain bugs. Non-blocking demo defects should not derail requirement extraction: continue extracting the intended requirement and label the defect as a demo observation. Only defects that block understanding a requirement, prevent reaching a flow, or make intended behavior ambiguous belong in a separate **Requirement-blocking demo bugs** section for user confirmation or supplemental evidence.

Demo prototypes may also simplify real product integrations or stop before a full production process. Do not turn those simplifications into missing requirements or broad "out of scope" statements. For third-party login, payment, notifications, external IM/email, SSO, device binding, or other integration-heavy flows, extract the visible demo intent, then complete the expected product flow from domain conventions and adjacent evidence: external authorization/handoff, callback, validation, account matching or creation, state persistence, success routing, and failure/cancel handling. Label the completed portion as `expected-product-flow` or `inferred-product-flow`; keep demo-observed behavior separate from product-completion requirements.

When a demo source package, built frontend bundle, exported HTML, or mock data archive is available, prefer **source-assisted extraction** before long manual clicking. Source can quickly reveal routes, pages, components, fields, validation, enums, mock data, dialogs, and action handlers. Browser operation remains required for key runtime result states, visible entry proof, visual behavior, source/runtime mismatches, and demo-bug confirmation.

Output language should follow the user's language as much as possible. Requirement titles, section headings, summaries, functional requirements, acceptance criteria, bug descriptions, and delivery notes should use the user's language. Preserve original UI labels, route names, code symbols, requirement IDs, product names, and quoted evidence when changing them would reduce traceability.

Requirement artifacts should be written in product/function terms, not source-code terms. Use routes, component names, localStorage keys, field keys, and fixture identifiers as internal extraction evidence only. In the HTML and Markdown requirement bodies, prefer page purpose, user-visible entry, business field name, operation result, and state meaning. Keep exact code symbols only in compact evidence notes when they are necessary for traceability.

The default handoff artifact is a **single standalone HTML file**. Each requirement node must be embedded in that HTML and reachable by a stable hash URL such as `<demo-or-system-name>需求清单汇总.html#P0-AUTH-02`. That URL, plus the visible requirement ID and title, is sufficient input for the Sangfor SOP chain. Do not generate Markdown requirement files by default; create Markdown only when the user explicitly asks for an export, diff-friendly text review, or an external system that requires Markdown.

Requirement detail must preserve visible product variants. When a demo page exposes multiple login methods, channels, roles, statuses, tabs, actions, form modes, entry paths, regions, or provider types, enumerate the visible variants and their page-local behavior instead of collapsing them into a generic label such as "login method", "status", or "operation". If source evidence shows variants that were not runtime-verified, list them as `source-observed` rather than omitting them.

Requirement split must preserve implementation independence. When a capability contains several visible methods, channels, roles, lifecycle actions, or integration paths whose implementation and verification do not conflict, use a **parent capability node + child SOP execution units** instead of one large flat document. Parent nodes explain the business area, dependency context, and child tree; parent nodes are not SOP execution units. Child nodes are the units that move into `sangfor-brainstorming -> sangfor-writing-plans`.

<HARD-GATE>
- Do not bypass authentication. Before asking the user to complete login, capture the login-before surfaces that are visible without credentials, including landing text, language/region selection, login methods, identity-provider choices, open-in-current/new-tab choices, validation hints, and blocked/special steps. Then ask the user to complete the credential step in the browser and continue after they confirm.
- Classify the surface before acting:
  - Confirmed demo / prototype / sandbox pages default to **full operational extraction**. Treat demo operations as non-real-side-effect operations and run every visible demo flow to completion, including create, edit, save, submit, confirm, delete, send, upload, state changes, dialogs, errors, toasts, navigation, and result states, so requirements are not incomplete. Use seeded/disposable values and redacted evidence.
  - Production pages, real business data, or user-declared no-operation pages default to read-only. Do not submit, publish, delete, save, upload, send, or otherwise mutate data unless the user explicitly authorizes that exact action.
  - Ambiguous surfaces require a question before state-changing operations.
- If a confirmed demo unexpectedly reaches a non-demo system, real credential prompt, real payment/legal/billing surface, or irreversible production-like boundary, stop that specific path and classify it as a requirement-blocking access/surface issue instead of silently skipping it.
- Minimize captured data from authenticated demos. Prefer labels, structure, field names, and redacted examples; ask before storing raw screenshots, HTML, DOM snapshots, full sample rows, customer/user names, emails, IDs, or business-sensitive values.
- Keep demo source packages and extracted source analysis outside the current repository unless the user explicitly asks to persist them in repo.
- Do not write detailed requirement documents until the user has reviewed the direction summary HTML and approved the split.
- Do not mix languages in generated artifacts without a traceability reason. Keep human-authored requirement text in the user's language; keep source/UI evidence in its original wording when needed.
- Do not expose raw demo routes, field keys, storage keys, component names, or fixture identifiers as requirement content unless the user explicitly asks for source traceability. Functional correspondence is the goal.
- Do not treat inferred behavior as observed fact. Label it as inferred or unverified.
- Do not classify a demo-simplified integration flow as entirely out of scope when the UI clearly promises that capability. Complete the formal product workflow as `expected-product-flow`, then mark only provider credentials, production secrets, tenant-specific configuration, and external platform approvals as integration/environment boundaries.
- Do not promote source-only pages, hidden routes, orphan components, feature-flagged screens, or direct-URL-only views into requirements when no visible page entry, navigation item, button, row action, link, or documented user path can be found in the demo. Treat them as excluded source candidates or possible deprecated functionality, not as SOP execution units.
- Do not convert demo bugs directly into product requirements. Separate intended behavior from prototype defect evidence.
- Do not commit prototype-derived business documents into the repository unless the user explicitly asks for repository persistence.
</HARD-GATE>

## Checklist

Complete these items in order:

1. **Classify scope** — demo-only extraction, requirement documents, or implementation planning. If the user asks to create or refine this skill, hand off to `sangfor-writing-skills` before editing skill files.
2. **Confirm access, surface class, and output location** — browser login path, whether the target is demo/prototype/sandbox or production/no-operation, and where artifacts should live.
3. **Build evidence inventory** — read `references/browser-extraction-checklist.md`; if source/package artifacts are available, inspect them first outside the repository, then capture pre-login surfaces, authenticated pages, fields, dialogs, actions, sample rows, and unverified flows.
4. **Propose dependency split** — read `references/dependency-taxonomy.md`; create ordered slices, IDs, parallel groups, dependency notes, and parent/child requirement trees when a flat list would hide independent execution units.
5. **Write direction summary HTML** — read `references/summary-html-contract.md`; create `{demo-or-system-name}需求清单汇总.html` as a direction-review artifact with no detailed requirement bodies yet.
6. **Get user approval** — confirm the HTML direction, split, output path, and whether prototype content may be stored in the repo.
7. **Write detailed requirement package** — update the standalone HTML so every parent/child requirement body is embedded, selectable from the left tree, and reachable by stable `#Requirement-ID` URL. Read `references/requirement-doc-template.md` only if the user explicitly asks for Markdown export; do not create `requirements/*.md` by default.
8. **Review consistency** — verify IDs, dependencies, acceptance criteria, observed-vs-inferred labeling, and demo bug classification.
9. **Report boundaries** — summarize covered flows, unverified flows, and next recommended extraction pass.

## Process

### 1. Evidence inventory

Use browser inspection, DOM snapshots, screenshots, or user-provided artifacts. Capture exact labels and representative examples, but avoid overfitting sample data into universal rules. For authenticated demos, capture the minimum evidence needed: structure first, redacted examples second, raw values only with explicit user approval.

If a source package or built bundle is available:

- Extract it outside the repository and do not commit it.
- Inventory entrypoints, routes, page components, layout shells, major views, mock stores, fixture data, enums, validation messages, dialogs, buttons, and action handlers.
- Use source evidence to identify hidden or hard-to-click flows, dependency boundaries, and candidate requirement slices.
- Build a route/component-to-visible-entry map before writing requirements. A source route becomes a requirement candidate only after a visible entry is found in the browser or in reachable UI markup. If no visible entry exists, exclude it from the requirement tree and record it only as a hidden/deprecated source candidate outside the executable requirement list.
- Treat source-derived behavior as `source-observed` until verified in the browser. Promote it to `runtime-observed` only after the visible demo confirms the result state.
- Use browser verification selectively for submit/send/upload/delete/confirm result states, toasts, status changes, timeline entries, generated records, and any source/runtime mismatch.
- If minified or bundled source is hard to read, use filenames, string extraction, route constants, component names, and mock data structure before attempting manual interaction.

Before login or user-assisted authentication:

- Capture every visible pre-login page, iframe landing state, language selector, region selector, identity-provider button, login method, open-in-current/new-tab option, and explanatory copy.
- Operate non-credential pre-login controls such as language, region, tab/open-mode, help links, and validation-triggering empty submissions when they are visible and demo-safe.
- Do not enter or invent user credentials, OTPs, passwords, CAPTCHA answers, or account recovery data. Ask the user to complete only those protected credential steps.
- After login, connect the authenticated landing state back to the pre-login entry path so P0 requirements cover the full access journey.

For confirmed demo / prototype / sandbox targets, do an operational pass instead of stopping at read-only inspection:

- Open every visible navigation entry, tab, row action, toolbar action, dialog, drawer, and wizard path.
- Submit demo forms with seeded/demo-safe values when needed to reveal validation, result pages, success toasts, failure states, generated records, or lifecycle transitions.
- Record the before/after state for demo-local mutations, including changed statuses, new timeline records, disabled/enabled controls, and rollback/reset affordances when present.
- Mark an action as blocked only when the surface is not actually demo/prototype/sandbox, requires non-demo credentials, is permission denied, cannot be reached after reasonable interaction, or a demo bug prevents observing the result.
- At the end of extraction, verify every visible demo operation was operated with observed results; anything not completed must be listed as a requirement-blocking demo/access issue with the exact reason.

Classify prototype defects during extraction:

- **Non-blocking demo bug** — visual glitches, overlapping controls, stale state, awkward click targets, copy mismatches, or inconsistent sample data that do not prevent understanding the intended function. Continue extraction, record the bug briefly under evidence notes, and do not ask the user unless it changes requirement meaning.
- **Requirement-blocking demo bug** — a defect that prevents reaching a flow, hides required fields, makes success/failure state ambiguous, corrupts navigation, or blocks deciding whether a requirement exists. Put it in a dedicated `Requirement-blocking demo bugs` section with: affected requirement ID, observed symptom, attempted workaround, why it blocks requirement understanding, and what user confirmation or supplemental artifact is needed.
- **Access/surface block** — not a demo bug. Use only when the path leaves the confirmed demo/prototype/sandbox surface or requires non-demo credentials/permissions.

Required sections:

- Source and access notes
- Source package inventory, if available
- Pre-login / unauthenticated entry surfaces
- Page/navigation map
- List/table fields and actions
- Detail pages and side panels
- Dialogs and required fields
- State-changing actions
- Collaboration or timeline surfaces
- Unverified flows, only when access or a requirement-blocking demo bug prevents completion
- Requirement-blocking demo bugs, if any

### 2. Dependency split

Use dependency order rather than page order:

| Slice | Purpose |
| --- | --- |
| `P0-FOUNDATION` | Shell, roles, permissions, global context, navigation |
| `P1-CORE` | Core entities, list/detail views, status and progress |
| `P2-OPERATIONS` | Actions that change state, ownership, lifecycle, or work records |
| `P3-COLLAB` | Email, comments, timeline, attachments, internal notes, customer visibility |
| `P4-ADMIN` | Filters, sorting, pagination, table settings, preferences |

### 3. Direction summary first, details second

Default artifact set after the full flow:

```text
<demo-or-system-name>需求清单汇总.html
```

Optional Markdown export, only when requested:

```text
optional-exports/
  requirements/
    P0-FOUNDATION-00-parent.md       # Requirement ID: P0-FOUNDATION-00
    P0-FOUNDATION-01-<child-topic>.md
    P1-CORE-00-parent.md             # Requirement ID: P1-CORE-00
    P1-CORE-01-<child-topic>.md
```

The summary HTML is created in two passes:

1. **Direction-review pass** — create `{demo-or-system-name}需求清单汇总.html` immediately after the evidence inventory and dependency split. It shows extraction scope, execution order, parallel groups, dependencies, proposed requirement IDs, evidence boundaries, and unverified flows. It must clearly mark detailed requirement bodies as `not generated yet`.
2. **Detailed-package pass** — after the user approves the direction, update the same HTML as a standalone single-page artifact that embeds each requirement body directly. Every executable child has a copyable SOP source reference in the form `<html filename>#<Requirement ID>`. Generate Markdown copies only when explicitly requested.

Use the standalone HTML as both the primary human review artifact and the default SOP requirement source. Stable hash URLs replace sibling Markdown files for normal handoff: the SOP reader opens exactly one parent or child node, reviews its function-first body, and carries that requirement ID into `design.md` / `plan.md`. Do not require users to start a local server, rely on browser `file://` fetch behavior, or keep a sibling asset folder to read the primary HTML artifact.

Use mature open-source browser components for rendering and interaction primitives instead of hand-rolling parsers, lightbox shells, zoom math, pan/drag handlers, or wheel behavior. Use `assets/mermaid-11.16.0/mermaid.min.js` as the local build asset for rendering Mermaid diagrams and `assets/photoswipe-5.4.4/` as the local build asset for screenshot and SVG diagram lightbox preview, fit-to-view, zoom, pan, wheel, and touch interactions in detailed summary HTML. Both are vendored with licenses. Inline required assets into generated HTML at build time so the delivered HTML remains a standalone shareable file; never make the generated HTML reference the skill directory, a local server, or a CDN.

When using the tree model:

- `*-00` parent nodes are capability overviews and dependency maps only.
- Parent requirement IDs must include the `-00` suffix, for example `P1-CORE-00`. Child `Parent` metadata must reference that exact parent ID, not only `P1-CORE`.
- Child nodes are the only default SOP execution units.
- Split a visible variant into a child requirement when it has distinct pages, credentials, provider behavior, state changes, validation, integration boundary, owner, or acceptance criteria.
- Keep variants as a table inside one child only when they are simple values of the same implementation path.
- The summary HTML left navigation should show the tree, not a long flat catalog; clicking either a parent or child displays exactly that node in the right panel.
- The selected node URL must update to `#Requirement-ID`, and opening or refreshing that URL must restore the exact node.

When optional Markdown export is requested, every requirement document starts with:

```markdown
Requirement ID: P1-CORE-02
Parent: P1-CORE-00
Slice: CORE
Node type: child
Executable by SOP: yes
Depends on: P0-FOUNDATION-01, P1-CORE-01
Blocks: P2-OPERATIONS-01
Demo evidence: <demo name / version / page or dialog>
Status: draft
```

## Verification

Before claiming the direction-review HTML is ready:

- The summary HTML contains an execution-order plan, parallelizable groups, dependency links, proposed requirement IDs, evidence coverage, and any requirement-blocking demo/access issues.
- The summary HTML clearly states that detailed requirement bodies are not generated yet and Markdown export is optional.
- For confirmed demo / prototype / sandbox targets, every visible operation is operated with observed results unless a requirement-blocking demo/access issue is listed with reason.
- Requirement-blocking demo bugs are isolated in their own section and are not mixed into functional requirements or acceptance criteria.
- Repository persistence matches the user’s explicit instruction.
- Authenticated-demo evidence is minimized or redacted; any raw screenshots, HTML, DOM snapshots, sample rows, personal data, customer data, or sensitive business values were stored only after explicit user approval.

Before claiming the detailed extraction is ready:

- Every embedded requirement node has `Requirement ID`, `Slice`, `Depends on`, `Blocks`, `Demo evidence`, and `Status`.
- Every generated HTML/Markdown artifact uses the user's language for human-authored requirement prose, while preserving requirement IDs and original UI labels where they are useful evidence.
- Every executable requirement has visible-entry evidence: navigation item, page button, row action, link, dialog trigger, channel entry, or another user-reachable path. Source-discovered pages without visible entry are absent from the requirement tree and dependency plan.
- If the requirement package uses parent/child structure, every parent node clearly says `Executable by SOP: 否/no`, every child node says `Executable by SOP: 是/yes`, and every child has a valid `Parent`.
- Requirement bodies use functional page names, user-visible operations, business field names, and state meanings; source routes/keys/components are absent from the main reading path unless explicitly needed as compact evidence.
- Requirement metadata remains available but secondary in the HTML viewer: title-under metadata is rendered as a default-collapsed `元信息` block with key-value formatting, not as a dense paragraph.
- Every executable requirement uses a function-first structure: business goal and delivery boundary first, diagram-led functional flow/status/sequence second, then involved pages/dialogs/components/operations/screenshots, then field constraints, state rules, REQ/AC, edge cases, and SOP handoff. Do not use a single page, button, route, or screenshot as the default requirement boundary. One page may split into multiple functional requirements, and one functional requirement may span multiple pages or dialogs.
- Every requirement with visible UI includes browser-captured screenshot attachments for the main page and key operation forms, dialogs, validation states, or detail/timeline states; captions explain what each image proves.
- Screenshot attachments must match the selected requirement's own page, operation, form, or state. Do not use a prerequisite, guard, authentication, or upstream-entry screenshot as the only image for downstream requirements such as create/edit/detail forms. If a prerequisite screenshot is useful, label it as contextual and also include the target requirement's own screenshot.
- Action-specific requirements need action-specific proof. A lifecycle operation, submit action, approval/reject action, registration/reset mode, channel handoff, transfer-to-ticket action, or account-state change must include at least one screenshot of its own trigger, form/dialog, validation, or before/after result state. A generic detail page or login page is context only and is not sufficient proof for those requirements.
- Before finalizing the detailed HTML, run a screenshot coverage audit for every requirement node: requirement ID, expected proof type, visible entry or reachable trigger evidence, actual screenshot captions, reused image digest/count, whether the screenshot proves the target requirement, and any gap. Reused screenshots are allowed for parent overview or shared context only; child execution units require their own target-state proof unless a visible-entry/demo-blocking issue is recorded.
- In standalone HTML, screenshot attachments render as fixed-size thumbnails by default and support click-to-enlarge preview. Thumbnail images and captions must not show default scrollbars; use cropping, line clamp, or concise captions in the reading pane. The original image opens in a fit-to-view lightbox first, then supports manual zoom in, zoom out, fit/reset, mouse-wheel or trackpad zoom, and panning through PhotoSwipe or an equivalently complete vendored lightbox component. Do not maintain custom preview overlays, custom scale variables, wheel zoom algorithms, or one-off pan handlers for this behavior. Do not let full-size screenshots dominate the reading pane.
- Complex pages include diagrams at the start of the relevant page block. Use flowcharts, sequence diagrams, state diagrams, swimlanes, or decision tables when they clarify branching, timing, actors, or state transitions.
- Every visible variant set is enumerated where it appears: login providers, channels, roles, states, tabs, dialogs, filters, actions, and form modes must be listed with evidence status and any distinct validation/result behavior.
- Demo-simplified but product-required flows are completed with explicit evidence labels. For example, a third-party login demo that only shows a provider button or simulated success still yields requirements for provider authorization, callback verification, account matching/auto-registration, auto-login, redirect, and failure handling.
- Fine-grained independent variants are split into child requirements when they represent different implementation or verification work; the parent node keeps them understandable as one capability tree.
- If source shows a possible operation but the browser cannot find a visible entry point, do not silently promote it into an executable child requirement. Either exclude it as a source-only/hidden candidate, or record it as a requirement-blocking demo issue only when the user confirms the capability should exist. Do not compensate by adding a result-state screenshot without a reachable trigger.
- Every child requirement has an SDD-ready section after the page delivery structure: Scope, numbered REQ items, AC items tracing MUST behavior, edge cases, and assumptions. Parent nodes instead need a child tree, dependency map, split rationale, and a clear non-executable handoff note.
- Every `Depends on` / `Blocks` ID exists in the same requirement set.
- Every executable child node has numbered requirement items and acceptance criteria; section labels may follow the user's language, but REQ/AC traceability must remain clear.
- The summary HTML contains an execution-order plan, parallelizable groups, dependency links, and an embedded direct view of every requirement node without requiring a local server.
- Every diagram that appears in the HTML renders as a visual diagram; no selected requirement should show Mermaid/source code as the primary diagram presentation.
- When Mermaid diagrams are opened in PhotoSwipe or another lightbox, preview fidelity is mandatory: the enlarged diagram should preserve the normal-reading diagram's layout, labels, shapes, and routing rather than rebuilding labels into a different diagram. Do not use `data:image/svg+xml` as the default diagram preview source, because browser image contexts can change Mermaid line/marker rendering and HTML label behavior. Prefer a PhotoSwipe `html` content item containing a self-contained cloned SVG DOM: inline computed styles, preserve non-empty `foreignObject` labels, remove only empty `foreignObject` labels, set preview `foreignObject` overflow to visible, add an explicit background rectangle, and enable PhotoSwipe zoom for that HTML content through its filter API. Only use label conversion to SVG-native `<text>/<tspan>` as a last-resort fallback when fidelity cannot be preserved; do not make it the default.
- Rendered diagrams, including Mermaid SVG flowcharts, stay readable in the normal document flow and should not require in-place zoom controls. The normal document flow should fit diagrams to the available container and avoid forcing reviewers to scroll oversized originals while reading. Provide click-to-enlarge preview; only the enlarged preview needs zoom in, zoom out, fit/reset, mouse-wheel or trackpad zoom, and panning through the same mature vendored lightbox component used for screenshots where practical.
- Every screenshot attachment appears in the HTML as an inlined data URI or other self-contained embedded asset; the primary review artifact must remain readable when only the single HTML file is shared, copied, or opened through `file://`.
- Verify standalone HTML behavior in a real browser context. If direct `file://` browser verification is blocked by browser policy or local security settings, start a temporary local static HTTP server from the artifact directory and verify the same single HTML through `http://127.0.0.1:<port>/...`. Do not replace browser verification with pure static string checks when the change affects navigation, thumbnails, lightboxes, zoom controls, Mermaid rendering, or other runtime interactions.
- Rendered diagrams remain readable at the default review viewport: horizontal or wide diagrams use container scrolling or a readable intrinsic SVG width instead of being compressed into tiny text.
- In a single-page viewer that hides inactive documents, Mermaid diagrams are rendered only after the selected document is visible, or are re-rendered/re-normalized on selection; hidden-panel pre-rendering must not produce tiny placeholder SVGs.
- Each plan row links to exactly one requirement node and each requirement node is represented in the plan.
- The artifact set can be consumed by the Sangfor SOP: each child requirement node has enough scope, REQ/AC, dependencies, and open questions to become an input for `sangfor-brainstorming` and then `sangfor-writing-plans`; each parent node is an orientation node for selecting child execution units.
- For confirmed demo / prototype / sandbox targets, every visible operation is operated with observed results unless a requirement-blocking demo/access issue is listed with reason.
- Every unvisited or partially inspected demo flow is listed only when it is blocked by access or a requirement-blocking demo bug; do not leave demo-local operations unfinished by choice.
- Every requirement-blocking demo bug has an affected requirement ID, observed symptom, attempted workaround, impact on requirement understanding, and requested user confirmation or supplemental artifact.
- Repository persistence matches the user’s explicit instruction.
- Authenticated-demo evidence is minimized or redacted; any raw screenshots, HTML, DOM snapshots, sample rows, personal data, customer data, or sensitive business values were stored only after explicit user approval.

## Output Contract

Return:

- Artifact location and whether it is inside or outside the repository
- Current stage: direction-review HTML only, or detailed requirement package
- Requirement artifact map: summary HTML plus stable requirement hash URLs in dependency order; include Markdown export paths only if the user explicitly requested them
- Verification commands/results or manual checks
- Requirement-blocking demo/access issues, if any
- Any storage or commit boundary the user requested

## Common Mistakes

- Writing a single PRD when the user needs implementation order.
- Keeping a flat list of oversized requirements when the demo shows independent login methods, channels, lifecycle actions, role workspaces, or integration paths that should become child SOP execution units.
- Treating parent capability documents as executable requirements. Parent documents orient the reader; child documents are executed.
- Storing prototype-derived documents in the repo without explicit permission.
- Defaulting to read-only extraction on a confirmed demo / prototype / sandbox page and leaving visible operations unvisited.
- Treating confirmed demo operations as real side effects and refusing to click submit/send/upload/delete/confirm inside the demo.
- Treating every prototype bug as a requirement blocker. Most demo bugs should be noted briefly while extraction continues.
- Mixing demo defects into functional requirements. Requirements describe intended product behavior; demo bugs describe evidence limitations.
- Treating page order as dependency order.
- Treating source routes or direct URLs as product requirements when the demo has no visible entry to them.
- Omitting unvisited flows because they are inconvenient.
- Copying raw authenticated-demo data into artifacts when labels or redacted examples would preserve the requirement evidence.
- Producing English requirement prose for a Chinese request, or otherwise letting generated artifact language drift away from the user's language.
- Writing prose-only requirement documents. Demo-derived requirements should be function-first and diagram-led: use flowcharts, state diagrams, sequence diagrams, swimlanes, or decision tables to explain what must be built, then use page inventories, form-field tables, constraints, and SDD REQ/AC as supporting detail.
- Splitting pages, operations, and fields into disconnected global sections so the implementer cannot see what each page must deliver.
- Omitting page-local element, operation, or field inventories when the demo exposes pages, actions, forms, or persisted state.
- Collapsing visible variants into generic nouns, for example writing "supports login methods" without listing Google, Apple, email/password, organization SSO, employee login, registration, reset-password, and any other visible modes.
- Treating source routes or field keys as meaningful requirements. They are extraction evidence; requirements should describe functional behavior and business fields.
- Creating a standalone evidence-inventory requirement document when it does not map to a product capability. Put source/package notes in compact evidence metadata instead.
- Hand-rolling interactive zoom, pan, diagram parsing, gallery behavior, or wheel handling when a mature vendored open-source component already fits the need. Prefer a local asset plus inline-at-build over bespoke JavaScript that needs repeated patching.
- Making the user approve a Markdown-only proposal before they can inspect the HTML direction view.
- Making the HTML depend on local server startup or `fetch()` of sibling Markdown files. The default review artifact must be standalone.
- Generating Markdown by habit after the HTML is sufficient. This creates dual-source drift; Markdown is optional export only.
- Letting the skill description summarize the whole workflow; keep process details in this file.

## References

- `references/browser-extraction-checklist.md`
- `references/dependency-taxonomy.md`
- `references/summary-html-contract.md`
- `references/requirement-doc-template.md`
