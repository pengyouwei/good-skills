# GitLab MR walkthrough (merged or open)

**Skill:** `sangfor-requesting-code-review` · **`REPORT_MODE: full`** · Output shape: **`../code-reviewer.md`**

**User-facing language:** Resolve once per walkthrough per **`review-locale.md`** (chat, saved report, **AskQuestion** labels). **Skill text stays English.**

**Triggers:** user asks for code walkthrough / MR review (any natural language) + GitLab MR URL.

---

## Principles

1. **Do not walk through from the MR web diff alone.** Check out the full repo locally; read **entire files** and call chains before verdicts.
2. **Do not ask the user to open a browser manually.** Agent opens Cursor’s built-in browser (`position: active`) for OAuth when needed; use an authenticated browser session only to read SHAs/API when git is unavailable.
3. **Persist the report** (below) before closeout.
4. If the user says **no action on findings:** do not change product code; still save the report and run closeout.

---

## Temp directory and worktree

| Purpose | Default path |
|---------|----------------|
| Clone / worktree root | `~/.config/sangfor-sop/worktrees/<project-name>/` |
| Per-MR clone | `~/.config/sangfor-sop/worktrees/<project-name>/mr-<iid>/` |
| Optional base worktree | `.../mr-<iid>-base` (`git worktree add` @ `base_sha`) |

**Clone order:**

1. `git clone <remote> ~/.config/sangfor-sop/worktrees/<project>/mr-<iid>`
2. If SSH returns **key expired** or **Permission denied:**  
   `git -c credential.helper=osxkeychain clone http://<gitlab-host>/<group>/<project>.git <path>`  
   (Sangfor itgitlab often uses **HTTP**, not HTTPS; Keychain account e.g. `43913@sangfor.com`.)
3. If a local clone exists: `git worktree add` is OK only when MR `base_sha` / `head_sha` are available; stale `origin/*` requires `git fetch` first (if fetch fails, use 1 or 2).

**SSH check:** `IdentityFile` in `~/.ssh/config` must point at the **private** key (`id_rsa`), not `id_rsa.pub`.

---

## MR scope (commits)

From MR page or API (browser: `fetch` + `credentials: 'include'` when logged in):

| Field | Use |
|-------|-----|
| `diff_refs.base_sha` | `BASE` |
| `diff_refs.head_sha` | `HEAD` |
| `merge_commit_sha` | Note in report when merged |
| `source_branch` / `target_branch` | Metadata |
| `iid` | Report filename, temp dir name |

**Git (inside clone):**

```bash
cd ~/.config/sangfor-sop/worktrees/<project>/mr-<iid>
git log --oneline ${BASE_SHA}..${HEAD_SHA}
git diff --stat ${BASE_SHA}..${HEAD_SHA}
git diff ${BASE_SHA}..${HEAD_SHA} -- <core paths>
```

- **Merged MR:** State merged into `<target>` @ `<merge_commit_sha>`; review range remains `base_sha..head_sha`. Do not confuse with “can still merge.”
- **Open MR:** Assess **`Ready to merge?`** per **`code-reviewer.md`**.

---

## Accurate MR scope (required — no stat guessing)

The walkthrough range **`BASE_SHA..HEAD_SHA`** must match the MR **“Changes”** tab. Prefer GitLab **`diff_refs`** when HTTP metadata works; otherwise use **git protocol refs** below — not branch-list statistics.

| Source | Accuracy vs UI “Changes” |
|--------|-------------------------|
| **`diff_refs`** (REST / `glab` / MR page JSON) | **Authoritative** |
| **`refs/merge-requests/<iid>/merge`** + parent SHAs (git only) | **Usually close** — see caveats; better than guessing branch names |
| **`target_branch` name** + local `merge-base(origin/<target>, head)` | **Approximate** — target tip moves |
| Compare `diff --stat` across several `origin/*` refs | **Forbidden** for final scope |

**Forbidden:** Multi-branch stat tournaments, defaulting to `merge-base(origin/HEAD, head)` as the MR range, or deep file review before **`BASE_SHA` / `HEAD_SHA`** are fixed by **A1 or A2**.

### What pure `git` provides (no `glab` required)

| Need | `head` ref only? | `merge` ref when present? |
|------|------------------|---------------------------|
| Source **`head_sha`** | **Yes** — `refs/merge-requests/<iid>/head` | **`merge^2`** should match head ref |
| **`target_branch` name** | No | **Sometimes** — GitLab merge commit subject often `Merge branch '…' into '…'` (parse; do not rely on custom messages) |
| **`base_sha` for review** | No | **Derive** — `BASE=$(git merge-base merge^1 merge^2)`; **`HEAD=merge^2`** |
| Match API **`diff_refs` exactly** | No | **Not guaranteed** if target branch advanced since merge ref was built — prefer **A1** when available |

**`glab`** is optional (REST wrapper). **`curl` + PAT** and **git refs** are equivalent tiers, not replacements for each other.

Discover refs (always, one call):

```bash
git ls-remote origin 'refs/merge-requests/<iid>/*'
```

Do **not** assume ref names beyond `head` / `merge`; **merge trains** use **`.../train`** (out of scope for **A2** — use **A1** / **C**). Instance docs override assumptions.

### A1 — HTTP metadata (preferred when authenticated)

Stop on first success. Set **`scope_resolution: api`**. Copy **`diff_refs.base_sha`** and **`diff_refs.head_sha`** exactly — do not recompute `base_sha` from branch names when `diff_refs` are present.

1. **`curl` + PAT** or **`glab mr view`** — `GET /api/v4/projects/<id-or-encoded-path>/merge_requests/<iid>`
2. On **404**: retry with numeric **`project_id`**; confirm PAT has **`read_api`** (HTTP clone password ≠ API token).
3. **MR page (logged-in)** — same JSON / `diff_refs` from diffs payload if CLI blocked.

### A2 — Git **`merge-request/merge` ref** (when A1 fails; no branch stat lottery)

Use only when **`refs/merge-requests/<iid>/merge`** appears in **`ls-remote`**. If only **`head`** exists, skip to **C** — git alone cannot name the target branch.

```bash
git fetch origin refs/merge-requests/<iid>/merge:refs/remotes/origin/mr-<iid>-merge
git fetch origin refs/merge-requests/<iid>/head:refs/remotes/origin/mr-<iid>   # cross-check

HEAD_SHA=$(git rev-parse origin/mr-<iid>-merge^2)
BASE_SHA=$(git merge-base origin/mr-<iid>-merge^1 origin/mr-<iid>-merge^2)
```

**Checks:**

- **`origin/mr-<iid>`** (head ref), if fetched, must equal **`HEAD_SHA`**; if not, stop and fix refs before review.
- Record **`scope_resolution: git-merge-request-ref`**.
- **`target_branch` / `source_branch`:** parse from **`git log -1 --format=%s origin/mr-<iid>-merge`** only when subject matches GitLab’s usual **`Merge branch 'source' into 'target'`** pattern; if parse fails, still walk **`BASE_SHA..HEAD_SHA`** but set branch fields to **`unknown (see merge ref)`** in the report — **do not** invent names from `main` / `main_*` patterns.

**Caveats (avoid overfitting to one walkthrough):**

- **`merge` ref may be absent** (conflicts, draft, old GitLab, permissions) — absence is normal; fall back to **A1** / **C**.
- **`merge^1`** is the target tip **when GitLab built the merge ref** — it is **not** **`BASE_SHA`**; **`BASE_SHA`** is **`merge-base(merge^1, merge^2)`** (the common ancestor). Target may have moved since the ref was built, so **`BASE_SHA`** can differ slightly from current **`diff_refs.base_sha`**.
- **Merged / closed MR** — **`merge` ref may be gone**; prefer **A1** (**`diff_refs`** still on the MR record) or **C**, not branch stat guessing.
- Custom merge commit messages break parsing; **parent SHAs remain the scope**, not the subject line.

### B — Materialize and gate (git-only after A1 or A2)

```bash
git fetch origin ${BASE_SHA} ${HEAD_SHA}
git log --oneline ${BASE_SHA}..${HEAD_SHA}
git diff --stat ${BASE_SHA}..${HEAD_SHA} | tail -1
```

If stat is implausible for the described MR and **`scope_resolution: git-merge-request-ref`**, retry **A1** or **C** before full-file read.

### C — Blocked fallback (no guessing)

1. **Forbidden:** Scanning `origin/*`, “smallest diff wins,” or **`merge-base(origin/HEAD, head)`** as final range.
2. **AskQuestion once:** user pastes **`target_branch`** and/or **`base_sha` / `head_sha`** from the MR page.
3. If only branch name: fetch it; use user **`base_sha`** when provided; else set **`scope_resolution: git-merge-base-on-target`** and:

```bash
git fetch origin <target_branch>
git fetch origin refs/merge-requests/<iid>/head:refs/remotes/origin/mr-<iid>
HEAD_SHA=$(git rev-parse origin/mr-<iid>)
BASE_SHA=$(git merge-base origin/<target_branch> ${HEAD_SHA})
```

Call out **UI drift** vs **`diff_refs`** in the report.

4. User declines → **`scope_resolution: blocked`** — no merge readiness verdict.

### Anti-patterns

| Anti-pattern | Why it hurts |
|--------------|--------------|
| `merge-base(origin/HEAD, mr-head)` as MR range | Wrong when MR target ≠ default branch |
| Multi-ref stat comparison | Not GitLab diff; unreliable |
| One API 404 → branch lottery | Use **A2** or **C** instead |
| Treating **A2** as equal to **`diff_refs`** without caveat | Target movement / missing merge ref |
| Project-specific branch names in this skill | Overfits one repo |

---

## Execution order

1. Load **`sangfor-requesting-code-review`** + **`code-reviewer.md`** (`full`).
2. Resolve **`review_language`** per **`review-locale.md`**.
3. Prepare repo; resolve scope per **Accurate MR scope** — **A1** (HTTP/`diff_refs`) then **A2** (`merge-request/merge` ref) then **C**; materialize with **B**.
4. `git log` / `git diff --stat`; read **full files** for non-doc changes (not hunks only).
5. **Coupled-code walkthrough** per **`coupled-code-walkthrough.md`**: callers/callees, shared tables/shards, config consumers, entrypoints — read **full files** even when unchanged in diff.
6. Write **`REPORT_MODE: full`** per **`code-reviewer.md`**; localized labels from **`review-locale.md`** (risk register + risk list + Coupled scope).
7. **Save report** (next section).
8. **Closeout** — **AskQuestion** with localized labels per **`review-locale.md`**; do not delete temp dirs or touch the user’s main repo without a choice.

---

## Persist report

**Write the file before** the chat summary.

### Path (default)

```text
~/.config/sangfor-sop/code-review-reports/<gitlab-host>/<group>/<project>/MR-<iid>-<slug>.md
```

- `<slug>`: short ASCII or pinyin from MR title (≤40 chars), filesystem-safe.
- Example: `.../itgitlab.sangfor.com/itd6/bbs/MR-209-inactive-user-archive.md`

### Optional copy (reviewed repo is workspace)

```text
<code-review-repo>/.code-review-reports/MR-<iid>.md
```

Add `.code-review-reports/` to that repo’s `.gitignore`; do not commit reports.

### Front matter (required)

```yaml
---
mr_url: "<full MR URL>"
project: "<group/project>"
iid: <number>
state: merged | opened | closed
source_branch: "<branch>"
target_branch: "<branch>"
base_sha: "<sha>"
head_sha: "<sha>"
scope_resolution: api | git-merge-request-ref | git-merge-base-on-target | blocked   # always required — how BASE/HEAD were fixed
merge_commit_sha: "<sha or empty>"
reviewed_at: "<ISO8601>"
review_language: zh-CN   # per review-locale.md
reviewer: "Agent (sangfor-requesting-code-review)"
report_mode: full
worktree_path: "<absolute path>"
---
```

Report body = **`code-reviewer.md`** **full** in **`review_language`** — section headings, risk tiers, and assessment labels localized per **`review-locale.md`**.

---

## Closeout (mandatory)

After save, **AskQuestion** — one choice. Use localized **`title` / `prompt` / `label`**; fixed **`id`**: `fix_now` | `finish` | `keep_worktree` (optional third).

| `id` | Agent behavior |
|------|----------------|
| `fix_now` | Fix **Critical/Important** in the agreed repo/branch (skip if user declined action on findings). Keep worktree unless user asks to clean up. |
| `finish` | Remove this MR’s clone/worktree under `~/.config/sangfor-sop/worktrees/.../mr-<iid>*` only; **keep** report; reply with report path. |
| `keep_worktree` | Keep report and temp worktree; user inspects locally. |

**Forbidden:** End without a saved report; delete report without consent; delete the user’s primary dev clone.

If user already declined fixes: still save report; localized prompt should recommend **`finish`**.

Label examples (en / zh-CN): **`review-locale.md`** — **generate labels from detected user language**, do not copy the table verbatim unless it matches.

---

## Platform notes (itgitlab / Sangfor)

| Situation | Action |
|-----------|--------|
| SSH `Your SSH key has expired` | HTTP clone + Keychain; remind user to renew SSH key on GitLab |
| Browser not logged in | `browser_navigate` MR URL, `position: active`, OAuth/IDTrust; do not tell user “open browser yourself” |
| Full-repo archive too large | Do not pull entire tarball via CDP; use **git clone / worktree** |
| API diff only | OK for file list; **not** a substitute for local full-file read |
| API `404 Project Not Found` on `projects/<path>` | Retry with **numeric `project_id`** from MR/project page; confirm PAT has **`read_api`** and project access — **do not** infer target branch |
| HTTP git works but API 404 | Keychain password may be **git password**, not **PAT** — configure `glab auth` or `PRIVATE-TOKEN` for API |

---

## Relation to `code-reviewer.md`

| Item | Rule |
|------|------|
| Saved report + chat | **`code-reviewer.md`** **full** |
| In-SOP subagent | **`code-reviewer.md`** **minimal** |
| Coupled / unchanged linkage | **`coupled-code-walkthrough.md`** |
| This file | GitLab MR URL, git checkout, persist report, closeout |
