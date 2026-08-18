# Pressure-Validating Skills

## Load only when useful

Use this optional reference when a Skill enforces a costly/high-risk discipline and realistic pressure may reveal loopholes that static contracts cannot. Do not load it for ordinary metadata, wording, routing, reference, template, or deterministic policy-contract edits.

Subagent pressure tests are evidence tools, not a mandatory authoring phase. Prefer inline/static validation when it can directly detect the wrong behavior.

## When pressure validation adds value

- Agents have repeatedly rationalized around a safety/correctness rule.
- The policy competes with deadline, sunk-cost, authority, or convenience pressure.
- Static wording checks pass but observed behavior still violates the contract.
- Independent context is necessary to avoid the author merely confirming their own interpretation.

Do not use it when the observed session already proves the failure and the proposed rule has a deterministic contract test.

## Method

1. State the exact decision the Skill should produce.
2. Build one representative scenario with the pressures seen in practice.
3. Run it with the candidate Skill in isolated context.
4. Record the decision and any rationalization.
5. Patch only the demonstrated loophole.
6. Re-run the focused scenario.

A without-Skill baseline is optional. Use it only when you need to distinguish natural model behavior from a regression caused by current Skill wording.

## Scenario quality

Good scenarios:

- require an actual decision, not a recital;
- include concrete constraints and consequences;
- expose the relevant rule without importing the parent conversation;
- have an observable pass/fail outcome;
- avoid invented pressure unrelated to real usage.

One representative scenario is usually enough. Add variants only for materially different loopholes.

## Receipt

Record:

- policy/decision under test;
- why static validation was insufficient;
- scenario and context isolation;
- observed result;
- any rule change;
- recheck result.

## Red flags

- Dispatching subagents for every Skill edit
- Requiring three or more pressure combinations by default
- Manufacturing a failing baseline after the real failure is already documented
- Expanding the Skill for hypothetical rationalizations
- Treating pressure validation as a substitute for syntax, static contracts, tool execution, or full repository verification
