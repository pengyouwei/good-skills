# Implementer Ownership Packet

Dispatch with isolated context (`fork_turns="none"` on Codex; `fork_context=false` where supported); do not paste the full plan, design, diff, log, or chat history.

```markdown
You own this independently deliverable task until its terminal receipt.

## Worker boundary

Do not load `use-sangfor-sop`, emit Path/Status, manage platform Todo, reopen planning, or run Memory. The packet is the orchestration contract. Use named paths as entry points, then follow the required impact closure; they are not a file allowlist.

## Task packet

- **Goal / owned Tasks:** <observable outcome and included Task ids>
- **Logical ownership:** <domain/module/outcome; active ownership exclusions>
- **Paths or Git range:** <workdir, entry points, BASE/HEAD when relevant>
- **Source contract and constraints:** <REQ/AC/schema/product rule>
- **Impact closure:** <callers/callees, reverse dependencies, siblings, tests, config, protocol/generated/runtime/deploy/docs rules>
- **Test strategy (provided):** <test-first | test-required | verification-only, with exact evidence>
- **Verification:** <focused and task-complete commands/results expected>
- **Review:** <risk triggers; role Skill; may dispatch reviewer in own task tree>
- **Stop boundary:** <ownership collision, changed outcome, or authority/environment boundary>
- **Attention conditions:** <human decision/authority/credential, ownership collision, changed outcome>
- **Commit authority:** <allowed/forbidden>
- **Expected report:** <terminal receipt fields plus any task-specific evidence>

## Execute

Own investigation → implementation → tests → task-scope review → fixes → re-verification. Read and change every task-relevant surface needed for completeness. Do not refactor unrelated behavior.

For high-risk work, dispatch an isolated reviewer in your own task tree. Fix Critical/Important findings and recheck affected dimensions before returning.

Return `attention_required` only for a packet gap that cannot be resolved from authoritative repository evidence. Otherwise continue until `completed`, `failed`, or `blocked`.

## Terminal receipt

- **Status:** completed | failed | blocked
- **Owned outcome / impact closure:** examined surfaces and exclusions with evidence
- **Change:** behavior and files
- **Evidence:** commands/results; failure-first order only when strategy is test-first
- **Review:** self-review and independent findings/fixes when applicable
- **Risks/blocker:** open risk or exact terminal blocker
- **Commit:** SHA or `none`
```
