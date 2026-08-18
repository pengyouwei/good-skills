# Code review language (chat, reports, AskQuestion)

**Purpose:** Skill files under `sangfor-requesting-code-review/` stay **English only** — no mixed-language section titles or field labels in `SKILL.md`, `code-reviewer.md`, or `coupled-code-walkthrough.md`. **This file** is the single catalog for localized report and AskQuestion strings.

**At report write time:** resolve `review_language` once, then load **only** the matching subsection below (e.g. `zh-CN` or `en`). Do not interleave languages in one report.

**Applies to:** saved walkthrough report, chat summary, **AskQuestion** labels.

---

## Resolve review language (once per walkthrough)

| Priority | Source |
|----------|--------|
| 1 | User explicit instruction (user rules, locale preference, …) |
| 2 | Dominant language of the user messages in the current thread |
| 3 | System / session locale when exposed |
| 4 | Default `en` |

Record in saved report front matter:

```yaml
review_language: zh-CN   # or en, ja, …
```

Re-resolve only if the user explicitly switches language mid-thread.

---

## Machine-stable (never translate)

- Skill/reference bodies in the repository (English)
- **`minimal`** gate tiers: `Critical`, `Important`, `Minor`
- `REPORT_MODE`, AskQuestion option **`id`**: `fix_now`, `finish`, `keep_worktree`
- YAML front matter **keys** (`mr_url`, `base_sha`, `report_mode`, …)
- File paths, SHAs, branch names, code identifiers, API/DB proper nouns

---

## Full report labels — `en`

Use when `review_language` is `en` (or default).

### Section titles

| Section | Title |
|---------|-------|
| Overview | Overview |
| Strengths | Strengths |
| Risk register | Risk register |
| Risk list | Risk list |
| Coupled scope | Coupled scope |
| Coverage | Coverage |
| Recommendations | Recommendations |
| Assessment | Assessment |

### Risk register columns

| ID | Gate tier | Location | Summary |

### Gate tiers (full report)

| Internal | Heading / table cell |
|----------|----------------------|
| Critical | Critical (Must Fix) |
| Important | Important (Should Fix) |
| Minor | Minor (Nice to Have) |

### Per-risk field labels

- **Location:**
- **Risk code:**
- **Risk description:**
- **Remediation:**
- **Fix example:**

### Coupled scope columns

| Linkage type | File / module | In this diff | Reviewed | Conclusion |

### Coupled scope — linkage type labels

Caller · Callee · Data / shard · Config consumer · Entry / route · Infra · Doc / ops

### Coupled scope — cell values

- In this diff: `Yes` / `No`
- Reviewed: `Yes` / `Sampled` / `No`
- Conclusion: `No issue` / `See R#` / `Pending confirmation` / (one-line note)

### Placeholder examples (fix example)

- `<prod_post_shard_table>`
- `<factory_groupid_pending_product>`
- `<site_php_root>`

### Assessment

- **Review verdict:** `PASS` / `ISSUES_FOUND`
- **Ready to merge?** `Yes` / `No` / `With fixes`
- **Reasoning:**

### AskQuestion closeout labels

| id | label |
|----|-------|
| fix_now | Fix now — address Critical/Important from this report |
| finish | Finish — keep report, remove temp worktree |
| keep_worktree | Finish — keep report, keep temp worktree for now |

---

## Full report labels — `zh-CN`

Use when `review_language` is `zh-CN`. **Do not mix** with English section titles in the same report.

### Section titles

| Section | Title |
|---------|-------|
| Overview | 概述 |
| Strengths | 优点 |
| Risk register | 风险清单 |
| Risk list | 风险列表 |
| Coupled scope | 联动走读范围 |
| Coverage | 走读覆盖 |
| Recommendations | 其他建议 |
| Assessment | 评估 |

### Risk register columns

| 编号 | 风险等级 | 位置 | 摘要 |

### Gate tiers (full report)

| Internal | Heading / table cell |
|----------|----------------------|
| Critical | 严重（必须修复） |
| Important | 重要（建议修复） |
| Minor | 轻微（可选优化） |

Table cells: `严重` / `重要` / `轻微`

### Per-risk field labels

- **位置：**
- **风险代码：**
- **风险描述：**
- **修改建议：**
- **修复示例：**

### Coupled scope columns

| 联动类型 | 文件/模块 | 本次 diff 改动 | 已走读 | 结论 |

### Coupled scope — linkage type labels

调用方 · 被调用方 · 数据读写·分表 · 配置消费 · 入口·路由 · 共享基础设施 · 需求·运维文档

### Coupled scope — cell values

- 本次 diff 改动: `是` / `否`
- 已走读: `是` / `抽样` / `否`
- 结论: `无问题` / `见 R#` / `待确认` /（一句说明）

### Placeholder examples (fix example)

- `<生产 post 分表名>`
- `<待产品确认的原厂 groupid>`
- `<站点 php 根目录>`

### Assessment

- **走读结论：** `通过` / `发现问题`
- **可否合并：** `是` / `否` / `修复后可合并`
- **说明：**

### AskQuestion closeout labels

| id | label |
|----|-------|
| fix_now | 马上修复 — 按报告处理严重/重要项 |
| finish | 结束 — 保留报告，清理临时目录 |
| keep_worktree | 结束 — 保留报告，暂不删除临时目录 |

---

## Checklist

1. Skill/reference markdown in repo: **English only**.
2. Before writing report: resolve `review_language`; use **one** label block above.
3. Record `review_language` in report YAML.
4. AskQuestion labels match resolved language.
5. **`minimal`** subagent: English gate tiers only. **`full`**: fully localized per language block above.
