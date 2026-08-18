# SOP entry: prefer `use-sangfor-sop` first

**Applies to:** any session using this skills tree, unless the user explicitly overrides in-thread or in their project `AGENTS.md` / `CLAUDE.md` / `GEMINI.md`.

## Rule

1. For **any** user request (questions, code, design, refactors, debugging, docs), **first** consider whether **`use-sangfor-sop`** applies. If it might—**load it and follow it** before improvising a separate workflow. When **no other skill** is already active for the request, see **`auto-entry-when-no-skill.md`** for the compact gate + platform load paths (session hooks may prepend it).
2. **`use-sangfor-sop`** is the **default entry** for: skill discovery, `Paths` / **Locked** artifact routing, the main implementation chain, and when to hand off to phase skills. Do not invent a “second official” process when this tree already defines one.
3. **How to load** (tool-specific; full detail is in the entry skill’s **How to Access Skills** in `../SKILL.md`):
   - **Claude Code:** `Skill` tool → `use-sangfor-sop` (or installed namespace, e.g. `sangfor-sop/use-sangfor-sop`).
   - **Cursor / VS Code–style:** `Read` the skill’s `SKILL.md`.
   - **Codex / other:** Use the tool’s skill activation or `Read` on `use-sangfor-sop/SKILL.md` in this tree.
4. **User wins:** Explicit user instructions, project `AGENTS.md` / `CLAUDE.md` / `GEMINI.md`, and the entry skill’s **Instruction Priority** override this document when they conflict.
5. **Subagents / dispatched workers** follow the parent or entry skill’s `SUBAGENT-STOP` / parent contract; do not use this file to override that.

**Entry skill:** `../SKILL.md` (sibling of this `references/` folder)  
**Maintainer provenance:** upstream names, licenses, and revision pins live in **human-maintained** repo-root docs (**outside** `.claude/skills/`); agents follow skills only.

---

**作者:** 邹汶达 43913  
**更新:** 2026-04-29
