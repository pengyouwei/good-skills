# Browser Extraction Checklist

Use this checklist before and during browser extraction.

## Surface Classification

- If login is required, first capture every visible pre-login / unauthenticated surface before asking the user to log in. Do not bypass access controls.
- Pre-login surfaces include landing text, language selectors, region selectors, login method buttons, identity-provider choices, open-in-current/new-tab choices, help links, validation hints, and credential-step blockers.
- Confirm whether the target is a demo / prototype / sandbox page, a production page, or ambiguous.
- Confirmed demo / prototype / sandbox pages default to full operational extraction: treat demo operations as non-real-side-effect operations and operate every visible flow to completion so requirement behavior is observed, not guessed. This includes create, edit, save, submit, confirm, delete, send, upload, and state changes inside the demo. Use seeded/disposable values and redacted evidence.
- Production pages, real business data, or user-declared no-operation pages default to read-only. Do not submit, publish, delete, confirm, send, upload, save, or mutate data without exact user authorization.
- Ambiguous surfaces require a question before state-changing operations.
- If a confirmed demo unexpectedly leaves the demo/prototype/sandbox surface, asks for non-demo credentials, or hits a real production-like boundary, stop that path and classify it as a requirement-blocking access/surface issue.
- Minimize authenticated-demo data. Prefer UI labels, structure, field names, and redacted examples. Ask before storing raw screenshots, HTML, DOM snapshots, full rows, customer/user names, emails, IDs, or sensitive business values.

## Capture

- Demo name, version, URL, iframe URL when visible.
- Source package evidence when available: archive name/hash, entrypoints, routes, page/component files, mock data, enum/status definitions, validation strings, dialog/action handlers, and source/runtime gaps.
- Visible-entry map: for every source-discovered route/page/component, record the visible navigation item, button, link, row action, dialog trigger, channel entry, or documented user path that reaches it. If no visible entry can be found after browser inspection and source markup search, exclude that page from the executable requirement list as a hidden/deprecated source candidate.
- Pre-login / unauthenticated entry: language, region, identity provider, login method, open mode, blocked credential steps, validation hints, and post-login landing linkage.
- Navigation: top nav, side nav, tabs, breadcrumbs.
- Pages and panels: titles, descriptions, empty states, badges.
- Page screenshots: capture a browser screenshot for every requirement document that has a visible page, dialog, drawer, form, or major page area. Include the whole page state and targeted screenshots for operation forms, confirmation dialogs, validation states, details/timelines, and important before/after states.
- Tables: columns, redacted sample rows when needed, row actions, pagination.
- Filters/search: placeholders, filter labels, reset behavior.
- Details: core fields, sections, anchors, status/progress.
- Dialogs: title, required fields, defaults, validation hints, cancel/confirm controls.
- Collaboration: comments, email, timeline, attachments, internal notes.
- State-changing actions: operate all actions when the surface is confirmed demo / prototype / sandbox; otherwise record as entry points until submit behavior is authorized and verified.

## Operational Demo Pass

For confirmed demo / prototype / sandbox pages:

- If source or a built bundle is available, inspect it first to find routes, hidden flows, dialogs, validation, enums, mock data, and action handlers; then use browser operation to verify runtime result states instead of manually discovering every path from scratch.
- Do not navigate directly to a source route and then promote it to a requirement unless a visible entry to that route also exists. Direct URL access can be used only to understand a hidden candidate or confirm why it should be excluded.
- Before user-assisted login, operate non-credential pre-login controls such as language, region, open-mode, help links, and empty required-field validation when visible.
- Do not enter or invent credentials, OTPs, passwords, CAPTCHA answers, or recovery data. Ask the user to complete those protected steps.
- After login, verify the authenticated landing state reached from the pre-login path.
- Open every visible navigation entry, tab, row action, toolbar action, dialog, drawer, and wizard path.
- Complete demo forms with seeded/demo-safe values when a result state, validation message, or lifecycle transition cannot be observed otherwise.
- Capture required fields, validation, disabled/enabled states, submit outcomes, toasts, generated records, timeline entries, status changes, and reset/rollback affordances.
- For each requirement, store a small set of redacted screenshot attachments that support the page inventory and operation/form tables. Do not rely on prose-only descriptions when the browser can render the page.
- Record blocked actions only with exact access or demo-failure reasons: not actually demo/prototype/sandbox, non-demo credential required, permission failure, browser blocker, unreachable path, or requirement-blocking demo bug.
- End with a coverage check: every visible demo operation is operated with observed results; anything not completed is listed as a requirement-blocking demo/access issue.

## Demo Bug Classification

- Continue requirement extraction through non-blocking demo defects such as visual overlap, stale state, awkward click targets, copy mismatch, or inconsistent sample data when the intended feature remains understandable.
- Record non-blocking demo defects as evidence notes, not as product requirements.
- Create a separate `Requirement-blocking demo bugs` section only when a defect prevents reaching a flow, hides required fields, makes result state ambiguous, corrupts navigation, or blocks deciding whether a requirement exists.
- For each blocking demo bug, capture: affected requirement ID, observed symptom, attempted workaround, why it blocks requirement understanding, and what user confirmation or supplemental artifact is needed.
- Do not create a generic "side effect" or "safety boundary" bucket for confirmed demos. If the demo operation was not completed, either finish it or classify the concrete blocker as a requirement-blocking demo/access issue.

## Evidence Rules

- Preserve exact UI labels.
- Label source-only findings as `source-observed` until a browser run verifies the visible result state, but keep source-only pages out of executable requirements when no visible entry exists.
- Resolve source/runtime mismatches by trusting runtime for current behavior and keeping the source mismatch as an evidence note or demo bug only if it blocks requirement understanding.
- Redact personal, customer, account, email, ticket/order IDs, and sensitive business values unless the user explicitly wants raw evidence stored.
- Screenshot attachments follow the same minimization rule: prefer cropped or redacted UI evidence when full screenshots would expose sensitive data; use seeded/demo-safe values for forms.
- Keep examples as examples, not universal rules.
- Separate `Observed evidence` from `Inferred follow-up`.
- Separate intended product behavior from prototype defect evidence.
- Mark visible-but-unopened flows as `unverified`.
- If browser access fails, document the blocker and ask for login, screenshots, exported HTML, or a recording.
