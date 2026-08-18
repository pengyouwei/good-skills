# Terminal & background execution hygiene

**Applies:** Any agent that runs shell commands (Cursor **Shell**, Claude **Bash**, Copilot **bash** async, etc.).

**Goal:** Do not leave long-running or background processes consuming CPU/RAM/disk after the task ends.

---

## Default (normal case)

| Prefer | Avoid |
|--------|--------|
| **Foreground** command that **exits** when work is done | Background / `block_until_ms: 0` “fire and forget” |
| **Focused** verify commands (`pytest path::test`, single package) | Full monorepo watch, `tail -f`, idle servers |
| Set **bounded** wait (`block_until_ms` covers expected runtime + buffer) | Indefinite hang with no follow-up |
| One purposeful run → read output → next step | Many parallel background shells |

Aligns with **`evidence-and-verification-tiers.md`** — focused tier should use **short, exiting** commands.

---

## When background is allowed

Only if **at least one** is true:

1. Human **explicitly** asked to run in background, **or**
2. Command **must** run long (full build, long test suite) **and** human was informed in the same turn.

**If you start background:**

- Record **what** is running (command, shell/session id if the platform provides it).
- **Poll only while needed** — read output, then **stop** the session when done or on failure.
- **Never** start a second background job for the same purpose without cleaning the first.

---

## Cleanup (mandatory)

**Before** ending your turn, switching to unrelated work, or claiming a step/task complete:

1. **Stop** every background shell / async session **you** started this cycle (dev server, `watch`, `docker compose up`, hung test runner, etc.).
2. If the platform lists terminals/sessions — **verify** none of your jobs are still running; terminate stragglers.
3. **Plan abandoned / blocked:** still clean up — do not leave processes for the human to kill later.

**Forbidden:** leaving `npm run dev`, `go test -count=1 ./...` in watch mode, database containers, or repeated background full CI “just running” with no owner.

---

## Platform notes

### Cursor (Shell / Await)

| Mechanism | Rule |
|-----------|------|
| `block_until_ms` > 0 | Default — wait for completion in-session |
| `block_until_ms: 0` | Background — **avoid** unless § “When background is allowed” |
| **Await** | Only to watch for completion; then **end** the shell or confirm exit |
| Long test/build | Prefer foreground with sufficient `block_until_ms`; if background, **must** terminate after result |

### Copilot CLI (async bash)

After async work: **`stop_bash`** (or equivalent) per `use-sangfor-sop/references/copilot-tools.md` — do not rely on `list_bash` alone.

### Dev servers (brainstorm visual, local API)

Follow **`sangfor-brainstorming/visual-companion.md`** unload/stop rules; do not stack multiple servers.

---

## Skill cross-links

| Skill | Role |
|-------|------|
| `use-sangfor-sop` | Global agent conduct |
| `sangfor-executing-plans` | Per-step commands should exit |
| `sangfor-verification-before-completion` | Full tier: bounded run, then cleanup |
| `evidence-and-verification-tiers.md` | Focused commands, not endless watchers |
