# Artifact language (`design.md` / `plan.md`)

**Purpose:** Human-review artifacts (`design.md`, `plan.md`) SHOULD be written in the **reviewer’s working language** so approval and execution handoff are easier to read. Skill contracts and stable tokens stay **English** so SOP skills can parse files reliably.

**Applies to:** `sangfor-brainstorming` (design), `sangfor-writing-plans` (plan), addenda on locked paths.

---

## Resolve document language (once per workstream)

Pick **one** locale for both `design.md` and `plan.md` on the same locked path. Re-resolve only if the user explicitly switches language mid-thread.

| Priority | Source |
|----------|--------|
| 1 | User **explicit** instruction (user rules, “用中文写 design”, “English only for artifacts”, …) |
| 2 | **Dominant language** of the user’s messages in the current thread |
| 3 | **System / session locale** when the platform exposes it (e.g. OS locale, IDE locale in `user_info`) |
| 4 | Default **`en`** |

Record in each artifact header:

```markdown
**Document language:** `zh-CN` | `en` | …
```

Use a normal BCP 47–style tag when known (`zh-CN`, `zh-TW`, `en`, `ja`). If unsure between `zh-CN` and generic Chinese, prefer **`zh-CN`** when the user writes simplified Chinese.

**Chat vs artifacts:** Status lines and skill names in assistant replies may follow platform norms; **`design.md` / `plan.md` prose MUST match `Document language`** unless the user overrides.

---

## Localize (human prose)

Write in the resolved language:

- Document **title** (`# …`)
- Phase 1 / Phase 2 narrative, decisions, rationale, open questions
- SDD scope bullets, requirement **descriptions**, acceptance criterion **descriptions** (see normative keywords below)
- Plan **Goal**, **Architecture**, integration-test notes, optional body sections (file structure, verification, deferred, task order, deprecation)
- **Task titles** and **step** instructions
- Multi-perspective checklist **substantive** text (row labels may stay English per hub; explanations MUST be in document language)
- Verification matrices, curl notes, token instructions (commands unchanged)

---

## Keep in English (stable tokens)

Do **not** translate — skills and tooling depend on these:

| Category | Examples |
|----------|----------|
| Filenames | `design.md`, `plan.md` |
| Skill names | `sangfor-brainstorming`, `Execute with (REQUIRED):` skill slugs |
| **Mandatory section headings** | `## Phase 1 — Analysis`, `## Specification (SDD)`, `## Phase 2 — Technical approach`, `## Multi-perspective checklist (mandatory)`, `## Pass gate (implementation tasks)`, `## SOP execution envelope`, `## Verification (pre-merge)`, `## File structure (planned)`, `## Deferred (explicit)`, `## Task order (suggested)` |
| Header field **keys** | `**Design:**`, `**Work type:**`, `**Design confirmation:**`, `**SDD gate:**`, `**Execute with (REQUIRED):**`, `**Document language:**` |
| Identifiers | `REQ-001`, `AC-001`, `D-017`, `L4`, hub posture names (`CEO posture`, `Eng minimum`, …) |
| Code, paths, commands, env vars | `go test ./...`, `app/bff-cti/...` |
| RFC 2119 **keywords** in Requirements | Keep **`MUST` / `SHOULD` / `MAY`** as English tokens in `## Specification (SDD) → Requirements` (requirement **text** after the id may be localized) |
| `Pass gate:` line keywords | `default`, `task-specific` (per `plan-execution-envelope.md`) |

---

## Bilingual tips

- First use of a specialized English term in a `zh-CN` doc: optional brief gloss in parentheses, e.g. “白名单（`allowed_services`）”.
- If the team’s **API or error codes** are English (`BFF_SERVICE_NOT_ALLOWED`), keep codes literal; explain in document language beside them.
- **Same path, same language:** when extending `design.md` / `plan.md` on a locked path, match the existing **`Document language`** unless the user requests a switch.

---

## Self-review gate

Before committing `design.md` or `plan.md`:

1. Header includes **`Document language:`** matching resolved locale.
2. All reviewer-facing prose is in that language.
3. Mandatory English section headings and field keys are unchanged.
4. `plan.md` **`Document language`** matches linked `design.md`.
