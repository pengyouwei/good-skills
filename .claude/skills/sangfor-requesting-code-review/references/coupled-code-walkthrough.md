# Coupled-code walkthrough

**Skill:** `sangfor-requesting-code-review` · **`REPORT_MODE: full` only**  
**Report section:** **Coupled scope** in **`code-reviewer.md`** — table title and column headers localized via **`review-locale.md`** only.

**Purpose:** Catch cascade / blast-radius issues when MR lines touch shared data, config, or entrypoints — including **files not in the diff**.

---

## When required

| Mode | Coupled walkthrough |
|------|---------------------|
| **`full`** (MR / standalone) | **Mandatory** — build **Coupled scope** table before final verdict |
| **`minimal`** (in-SOP) | Trace callers/callees only when the scoped change is non-trivial |

---

## How to discover linkage (execution)

After `git diff --stat` and **full-file read** of changed non-doc paths:

1. **From each changed symbol** — who calls it? what does it call? (CodeGraph or grep + full-file read.)
2. **Shared mutable state** — DB tables/columns (incl. sharded tables), cache keys, globals, config consumed elsewhere.
3. **Entry surfaces** — HTTP modules, CLI/cron, admincp, hooks/filters, user-facing templates.
4. **Schema and ops** — migration SQL vs runtime writes; rollback scripts; cron registration vs doc/crontab.
5. **Requirements** — design sections still marked TBD while code hard-codes values.

**Read full files** for linkage targets even when unchanged in diff. Do **not** stop at diff hunks.

---

## Linkage types (concepts — localize in report)

Use English concepts here; emit localized **Linkage type** cell per **`review-locale.md`**:

| Concept | Examples |
|---------|----------|
| Caller | Module invoking new guard |
| Callee | Table class, helper used by change |
| Data / shard | `forum_post_*`, shared columns |
| Config consumer | Config file readers |
| Entry / route | login, cron, admincp |
| Infra | session, search index, `common_cron` |
| Doc / ops | runbook vs SQL comments |

---

## Report table (required in `full`)

Place **after** **Risk list**, **before** **Coverage**. Column headers and cell enums → **`review-locale.md`**.

| Linkage type | File / module | In this diff | Reviewed | Conclusion |
|--------------|---------------|--------------|----------|------------|
| Callee | `table_forum_post.php` | Yes | Yes | Routes updates by `posttableid` |
| Data / shard | `pre_forum_post_*` (outside DDL) | No | Yes | DDL gap → **R1** |
| Entry / route | `discuz_application.php` | Yes | Yes | Session archive check |

**Column rules:**

- **In this diff:** whether the path appears in `base..head` diff (localized Yes/No).
- **Reviewed:** Yes / Sampled / No — if No, explain in **Conclusion** or **Coverage**.
- **Conclusion:** localized “no issue” / “see R#” / “pending confirmation” / one-line note.

Include **at least** all rows that produced a risk or pending confirmation. Optionally add major paths traced as no issue.

---

## Relation to Coverage

- **Coupled scope** — explicit inventory (traced paths, changed or not).
- **Coverage** — short narrative: dimensions checked, tools used, intentional gaps. **Do not** duplicate the full table.

---

## Anti-patterns

- Verdict from MR web diff only.
- Only reading changed hunks, not full files of touched modules.
- Missing **unchanged** callees (table classes, shard routing, cron runner).
- Empty **Coupled scope** when risks come from outside changed lines.
- Fabricating linkage paths not opened in the worktree — mark not reviewed with reason instead.
