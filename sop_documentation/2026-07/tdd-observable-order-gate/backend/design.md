# TDD 可观测顺序门 — Design

**Work type:** `other`
**Document language:** `zh-CN`
**Dialogue:** `collapsed`
**Rationale:** 上轮跨会话审计已定点问题（口头/勾选 TDD，工具序仍是生产代码先行）；用户回复「改进」并选新路径 1，无需重复 Phase 1 多轮问答。
**Residual assumptions / open questions:** 无
**Design confirmation:** `skipped — minimal-lane — no discussion items`

## Phase 1 — Analysis

审计显示：代理常声明 `Using sangfor-test-driven-development` 或勾选 `RED→GREEN`，但同一 Task 内首次写入仍落在 `app/**` / `internal/**` / `pkg/**` / `src/**`。口号与勾选无法自证顺序。需要**可观测的工具时间序门禁**：先测文件写入证据，再允许生产路径编辑。

**Product approaches:**（单一切片）只改 SOP 技能与交叉引用，不改应用运行时。

## Specification (SDD)

### Scope

**In**
- 在 `sangfor-test-driven-development` 增加 **Observable order gate**（按 Task/切片重置）
- 明确：plan 勾选 / 口头「按 TDD」**不得**替代工具序证据
- 违例沿用 Iron Law：删除该切片生产改动，从 RED 重来
- 交叉同步 `use-sangfor-sop` Red Flags、`sangfor-executing-plans`、`plan-execution-envelope` Pass gate、`minimal-plan-lane` Execution 行

**Out**
- 不放宽 allowlist / `tdd-skip` 规则（仍以 `tdd-exception-allowlist` 为权威）
- 不实现 IDE hook / 自动拦截 Write 工具（本切片仅规范文本门禁）
- 不改应用业务代码

### REQ

| ID | Requirement |
|----|-------------|
| REQ-1 | 行为变更 Task 在首次编辑生产路径之前，MUST 已有本 Task 的测试路径写入（新建或修改失败用例） |
| REQ-2 | 合规证据 MUST 是工具时间序（测试路径编辑序小于生产路径编辑序）；勾选 `RED→GREEN` 或口头声称 MUST NOT 单独算合规 |
| REQ-3 | 每个新 Task / mid-session Addendum 切片 MUST 重新满足顺序门（上一 Task 的测试不算本 Task 证据） |
| REQ-4 | 若生产路径已先于测试写入，MUST 删除该切片生产改动并从 RED 重来（Iron Law） |
| REQ-5 | 有效 `tdd-skip:` / 显式用户 waiver 时 MUST 仍按既有 allowlist；顺序门不适用免测切片 |

### AC

| ID | Criterion | Traces |
|----|-----------|--------|
| AC-1 | TDD 技能含 Observable order gate，含生产路径范围与「勾选≠证据」 | REQ-1, REQ-2 |
| AC-2 | Red Flags / 借口表含「勾了 RED→GREEN 但先写生产」类违例 | REQ-2, REQ-4 |
| AC-3 | executing-plans 与 Pass gate / minimal Execution 行要求顺序证据 | REQ-1, REQ-3 |
| AC-4 | 压力场景：口头 TDD、勾选后先写 prod、跨 Task 复用旧测作证据 → 判违例 | REQ-2–4 |
| AC-5 | 有效 `tdd-skip: content-only` 文档改动不要求红绿环 | REQ-5 |

## Phase 2 — Technical approach

**单源权威：** `sangfor-test-driven-development/SKILL.md` 新增门禁节；其余技能只交叉引用，不另建例外清单。

**压力场景（自检）：**
1. 声称 Using TDD 但先 `StrReplace` service.go → FAIL
2. plan 勾选 RED→GREEN 但工具序 prod→test → FAIL
3. Task 2 依赖 Task 1 已有测试、未为本 Task 写新/改失败测即改 prod → FAIL
4. `tdd-skip: content-only` 只改 SKILL.md → PASS（免红绿环）
