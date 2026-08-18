# Evidence-first debugging & verification tiers

**Use when:** investigating bugs/failures, iterating fixes, or claiming pass/complete.

---

## 1. Evidence first (before fixes)

**Goal:** Stop guess-and-check loops that never find root cause.

| Do | Don't |
|----|--------|
| Add **temporary or permanent** logs/metrics/traces at **boundaries** (ingress, handler in/out, DB read/write, external call) | Change behavior repeatedly “to see if it helps” without new evidence |
| Run **once** to collect output, then **read** logs/errors | Skip instrumentation because “probably X” |
| State hypothesis as **X because log line Y** | Treat confidence or code reading alone as proof |
| Remove or gate debug noise before merge (or document in plan) | Leave high-volume debug logs in hot paths without approval |

**Logging rule:** If you cannot point to **artifact evidence** (log line, metric, trace span, test output, SQL row) for *where* it breaks, you are still in **investigation** — not fix iteration.

**Multi-component:** per `sangfor-systematic-debugging` Phase 1 — instrument **each** boundary; trace at least one full path for flow systems.

---

## 2. Two-tier verification

| Tier | When | What to run | Allowed claims |
|------|------|-------------|----------------|
| **Focused** | Each hypothesis test or bounded fix iteration during debug/TDD | Narrowest command that could falsify the current hypothesis: single test, single package, targeted script, one curl, one log grep | “This focused check passes” — **not** “bug fixed”, “requirement done”, “ready to merge” |
| **Full** | Task Pass gate only when explicitly required; normally plan Task N+2 / Verify, then PR/merge/closeout consumes the receipt | Resolve auditable `impact-scope`, then run the plan/project complete affected test/lint/**build**/integration set — or fail closed to `full-repo`; entire resolved set exits 0 and is receipt-bound | Completion, AC met, merge-ready while the receipt remains valid |

**Scope vs substitution:** `impact-scope` may exclude services proven outside the reverse-dependency closure. It must include affected modules/service roots and applicable global gates, and fail closed when proof is unavailable. Running a **proper subset** of that resolved command set does **not** satisfy full (e.g. unit tests alone when build is also listed). Details: **`sangfor-verification-before-completion`**.

**Fix iteration loop:**

```text
investigate (logs/evidence) → hypothesis-scoped change → focused verify → repeat
→ only when root cause fixed AND focused green → full verify → then claim fixed/complete
```

**Forbidden:** running full CI / entire monorepo test suite after **every** edit while still searching for root cause.

**Required:** after focused verification passes for the **intended fix**, run **full** verification once and create a state-bound receipt before any completion claim. Reuse it at finishing/push while validation proves state and context unchanged; rerun only after invalidation (`sangfor-verification-before-completion`).

**Commands:** prefer runs that **exit**; do not leave background watchers or dev servers running — **`terminal-background-hygiene.md`**.

---

## 3. Skill cross-links

| Skill | Role |
|-------|------|
| `sangfor-systematic-debugging` | Evidence gathering, focused hypothesis tests |
| `sangfor-verification-before-completion` | Full tier before claims |
| `sangfor-executing-plans` / envelope Task N+2 | Full tier at close |
| `sangfor-test-driven-development` | Focused = one test or small test file; full = task/plan gate |
