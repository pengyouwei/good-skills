# Auto-entry when no engineering skill is active

1. Load `use-sangfor-sop` once when a request may change repository files, runtime behavior/configuration, contracts, tests, build/deploy state, or version-control delivery. If intent is ambiguous or the request could naturally lead to a change, treat it as engineering and enter first.
2. Only explicitly pure writing, translation, summaries, general Q&A, acknowledgements, and read-only reports bypass the engineering SOP. Do not infer a bypass from a short prompt, an exploratory tone, or the absence of an explicit word such as “implement”.
3. Do not reload the entry skill later in the same session. The bounded re-entry reminder is sufficient unless a phase skill becomes applicable.
4. Existing-session classification is inline: steering/correction | addition | new scope/path | Q&A/status | cancel. A clear classification must not load `mid-session-addition-gates.md`; load it only for genuine ambiguity, correction/new-fact invalidation of the envelope or receipt, or lifecycle recovery with missing/conflicting state.
5. **Q&A/read-only: no Status, no plan read, no Todo call.** Do not drop open tasks; re-anchor only when execution actually resumes.
6. For modifying work, lock in order: requested outcome; sibling surfaces; source-of-truth contracts; technical surfaces; `impact-scope` from authoritative diff/dependency evidence; full ship/pre-merge set; coordination profile. Compact uses Assess/Change/Verify; standard uses the lifecycle rail.

Platform skill activation and Todo mapping live in `use-sangfor-sop/SKILL.md` and `platform-todo-sync.md`.
