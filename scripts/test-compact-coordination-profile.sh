#!/usr/bin/env bash
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
skills_root="$repo_root/.claude/skills"
profile="$skills_root/sangfor-writing-plans/references/compact-coordination-profile.md"
legacy_profile="$skills_root/sangfor-writing-plans/references/light-sop-lane.md"
incident_retrospectives="$skills_root/use-sangfor-sop/references/incident-retrospectives.md"
resource_discipline="$skills_root/use-sangfor-sop/references/resource-discipline.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

require_pattern() {
  local pattern=$1
  local file=$2
  rg -q -- "$pattern" "$file" || fail "missing pattern '$pattern' in ${file#$repo_root/}"
}

require_content_pattern() {
  local pattern=$1
  local content=$2
  local label=$3
  printf '%s' "$content" | rg -q -- "$pattern" || fail "missing pattern '$pattern' in $label"
}

forbid_pattern() {
  local pattern=$1
  local file=$2
  if rg -q -- "$pattern" "$file"; then
    fail "forbidden pattern '$pattern' in ${file#$repo_root/}"
  fi
}

require_tokens_in_order() {
  local content=$1
  local label=$2
  shift 2
  local token
  for token in "$@"; do
    [[ "$content" == *"$token"* ]] || fail "missing ordered token '$token' in $label"
    content=${content#*"$token"}
  done
}

require_content_absent() {
  local content=$1
  local label=$2
  shift 2
  local token
  for token in "$@"; do
    [[ "$content" != *"$token"* ]] || fail "forbidden token '$token' in $label"
  done
}

require_max_bytes() {
  local content=$1
  local limit=$2
  local label=$3
  local actual
  actual=$(printf '%s' "$content" | wc -c | tr -d ' ')
  (( actual <= limit )) || fail "$label is ${actual} bytes; limit is ${limit}"
}

require_max_file_bytes() {
  local file=$1
  local limit=$2
  local actual
  actual=$(wc -c < "$file" | tr -d ' ')
  (( actual <= limit )) || fail "${file#$repo_root/} is ${actual} bytes; limit is ${limit}"
}

require_max_lines() {
  local file=$1
  local limit=$2
  local actual
  actual=$(wc -l < "$file" | tr -d ' ')
  (( actual <= limit )) || fail "${file#$repo_root/} is ${actual} lines; limit is ${limit}"
}

test -f "$profile" || fail "compact coordination profile is missing"
test ! -e "$legacy_profile" || fail "legacy light-sop-lane.md still exists"

require_pattern 'SOP coordination profile.*compact.*standard' "$profile"
require_pattern 'engineering envelope' "$profile"
require_pattern 'sibling surfaces' "$profile"
require_pattern 'source-of-truth' "$profile"
require_pattern 'full ship/pre-merge' "$profile"
require_pattern '## Verify' "$profile"
require_pattern 'Full ship/pre-merge command set' "$profile"
require_pattern 'invalidate' "$profile"
require_pattern 'explicit.*MVP|MVP.*explicit' "$profile"
require_pattern 'Plan depth.*minimal.*compact' "$profile"
require_pattern 'SOP mode.*light.*compact' "$profile"

require_pattern 'SOP coordination profile' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern 'compact-coordination-profile\.md' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern 'compact-coordination-profile\.md' "$skills_root/sangfor-writing-plans/SKILL.md"
require_pattern 'Status.*at most once.*user turn' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern 'Path: context-only' "$skills_root/use-sangfor-sop/SKILL.md"
require_max_file_bytes "$skills_root/use-sangfor-sop/SKILL.md" 4999
require_pattern 'engineering.*SOP|SOP.*engineering' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern '[Nn]on-engineering.*bypass|bypass.*non-engineering' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern 'incident-retrospectives\.md.*[Ii]ncident|[Ii]ncident.*incident-retrospectives\.md' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern 'resource-discipline\.md.*[Tt]ool|[Tt]ool.*resource-discipline\.md' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern '[Ff]acts.*hypotheses.*recommendations|事实.*假设.*建议' "$incident_retrospectives"
require_pattern '[Uu]nverified.*(general rules|checklists|thresholds|fields|workflows)|未经验证.*(通用规则|清单|阈值|字段|流程)' "$incident_retrospectives"
require_pattern '[Ll]ocate.*before.*read|定位.*再.*读取' "$resource_discipline"
require_pattern 'max_output_tokens.*8,?000|8,?000.*max_output_tokens' "$resource_discipline"
require_pattern '12,?000.*correctness need|correctness need.*12,?000' "$resource_discipline"
require_pattern '[Nn]ever bundle.*complete Skill|不得.*拼接.*完整.*Skill' "$resource_discipline"
require_pattern '[Aa]uthoritative.*scope|权威.*范围' "$resource_discipline"
require_pattern '[Ee]xtension allowlist|扩展名白名单' "$resource_discipline"
require_pattern '[Vv]endor.*generated.*minified|第三方.*生成.*压缩' "$resource_discipline"
require_pattern '[Mm]odified.*authoritative.*scan.*generator.*build|修改.*权威.*扫描.*生成器.*构建' "$resource_discipline"
forbid_pattern "--glob '\\*\.md'.*--glob '\\*\.sh'.*--glob '\\*\.ps1'" \
  "$repo_root/sop_documentation/2026-07/sop-token-efficiency/backend/plan.md"
require_pattern 'phase transition.*scope change.*final reconcile' \
  "$skills_root/use-sangfor-sop/references/platform-todo-sync.md"
require_pattern '[Ll]oad.*on demand|on-demand' "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
require_pattern 'entry-revision:' "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
require_pattern '[Rr]ead-only.*do not load.*use-sangfor-sop|只读.*不.*加载.*use-sangfor-sop' "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
require_pattern '[Dd]elegated.*task packet.*do not load|委派.*任务包.*不.*加载' "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
require_pattern '[Rr]evision.*change.*reload.*once|revision.*变化.*重载.*一次' "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
require_pattern '[Ll]oad.*on demand|on-demand' "$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"

forbid_pattern 'every user message.*run this gate manually|每条消息.*运行.*gate' \
  "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md"
forbid_pattern 'After.*5\+.*implementation turns.*Re-read.*mid-session|5\+.*实现轮次.*重读.*mid-session' \
  "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md"

mid_session_route_files=(
  "$skills_root/use-sangfor-sop/SKILL.md"
  "$skills_root/use-sangfor-sop/references/auto-entry-when-no-skill.md"
  "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md"
  "$skills_root/use-sangfor-sop/references/cursor-tools.md"
  "$skills_root/use-sangfor-sop/references/hooks-by-platform.md"
  "$skills_root/use-sangfor-sop/references/platform-todo-sync.md"
  "$skills_root/use-sangfor-sop/references/sop-lifecycle-todo-gate.md"
  "$repo_root/hooks/sangfor-sop-session-start"
  "$repo_root/hooks/sangfor-sop-session-start.ps1"
  "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
  "$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"
)
for route_file in "${mid_session_route_files[@]}"; do
  require_pattern '[Cc]lear.*classif.*(do not|without|must not).*load|明确.*分类.*不.*加载' \
    "$route_file"
  require_pattern '[Aa]mbigu|歧义' "$route_file"
  require_pattern '[Ii]nvalidat|失效' "$route_file"
  require_pattern '[Rr]ecover|恢复' "$route_file"
  forbid_pattern 'only for (a )?change, resume|classification (changes|affects) work' \
    "$route_file"
done
forbid_pattern 'Run on \*\*every new user message\*\* when' \
  "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md"
forbid_pattern 'full procedure.*mid-session-addition-gates' \
  "$skills_root/use-sangfor-sop/references/cursor-tools.md"
require_pattern '[Aa]ctive platform.*installer.*pointer|活跃平台.*安装器.*指针' \
  "$skills_root/sangfor-writing-skills/SKILL.md"
require_pattern 'entry-revision:' "$repo_root/hooks/sangfor-sop-session-start"
require_pattern 'entry-revision:' "$repo_root/hooks/sangfor-sop-session-start.ps1"

if rg -q 'Status is mandatory on every reply|Never skip Status|The only exception.*mandatory Status' \
  "$skills_root/use-sangfor-sop/SKILL.md"; then
  fail "use-sangfor-sop still mandates Status on every assistant message"
fi

if rg -qi 'Memory Palace L0.*mandatory|Re-read.*Memory Palace L0.*every user message' \
  "$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"; then
  fail "Copilot entry still mandates repeated Memory L0 loading"
fi

for qna_file in \
  "$skills_root/use-sangfor-sop/references/auto-entry-when-no-skill.md" \
  "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md" \
  "$skills_root/use-sangfor-sop/references/sop-lifecycle-todo-gate.md" \
  "$skills_root/use-sangfor-sop/references/platform-todo-sync.md"; do
  require_pattern 'Q&A.*read-only.*no Status.*no plan.*no Todo|Q&A.*只读.*不.*Status.*不.*plan.*不.*Todo' "$qna_file"
done

if rg -n 'still emit Status|Pure Q&A / status / side chat.*re-anchor|After.*unrelated.*re-read.*plan|Pure Q&A/status.*keep current Path/Mode status' \
  "$skills_root/use-sangfor-sop/references/auto-entry-when-no-skill.md" \
  "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md" \
  "$skills_root/use-sangfor-sop/references/sop-lifecycle-todo-gate.md" \
  "$skills_root/use-sangfor-sop/references/platform-todo-sync.md"; then
  fail "Q&A/read-only references still require Status, plan reads, or Todo reconciliation"
fi

require_pattern 'artifact-backed|behavior.*contract.*deliverable' "$skills_root/sangfor-memory/SKILL.md"
require_pattern 'implicit skip|implicitly skip' "$skills_root/sangfor-memory/SKILL.md"
require_pattern 'memory-gate: satisfied' "$skills_root/sangfor-memory/SKILL.md"
require_pattern 'once per.*cycle|每个.*周期.*一次' "$skills_root/sangfor-memory/SKILL.md"
require_pattern 'artifact-backed|behavior.*contract.*deliverable' \
  "$skills_root/sangfor-memory/references/memory-policy.md"
require_pattern 'implicit skip|implicitly skip' \
  "$skills_root/sangfor-memory/references/memory-policy.md"

require_pattern 'lookup.*inline|inline.*lookup' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern '[Ww]ait.*completion|terminal.*wait|等待.*终态' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern 'Model cost gate' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern 'inherit' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern 'same model|same as parent|同模型' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern 'different model|不同于|非同模' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern 'authorization|授权' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern 'parent session|主会话|same parent session' "$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
require_pattern '[Dd]o not poll|不得.*轮询|不.*轮询' "$skills_root/sangfor-subagent-driven-development/SKILL.md"
require_pattern 'Model cost gate' "$skills_root/sangfor-subagent-driven-development/SKILL.md"
require_pattern 'inherit' "$skills_root/sangfor-subagent-driven-development/SKILL.md"
require_pattern 'parent session|主会话|same parent session' "$skills_root/sangfor-subagent-driven-development/SKILL.md"
require_pattern 'Model cost gate' "$skills_root/sangfor-requesting-code-review/SKILL.md"
require_pattern 'inherit' "$skills_root/use-sangfor-sop/references/cursor-tools.md"
require_pattern 'parent session|主会话|same parent session' "$skills_root/use-sangfor-sop/references/cursor-tools.md"
require_pattern 'design\.md.*120 lines|120 lines.*design\.md' "$profile"
require_pattern 'plan\.md.*100 lines|100 lines.*plan\.md' "$profile"
require_pattern 'reference.*global gate|global gate.*reference' "$profile"

parallel_skill="$skills_root/sangfor-dispatching-parallel-agents/SKILL.md"
subagent_skill="$skills_root/sangfor-subagent-driven-development/SKILL.md"
implementer_prompt="$skills_root/sangfor-subagent-driven-development/implementer-prompt.md"
review_skill="$skills_root/sangfor-requesting-code-review/SKILL.md"
review_prompt="$skills_root/sangfor-requesting-code-review/code-reviewer.md"
spec_review_prompt="$skills_root/sangfor-subagent-driven-development/spec-reviewer-prompt.md"
mode_selection="$skills_root/sangfor-writing-plans/references/plan-execution-mode-selection.md"
entry_skill="$skills_root/use-sangfor-sop/SKILL.md"
finish_skill="$skills_root/sangfor-finishing-a-development-branch/SKILL.md"
verify_skill="$skills_root/sangfor-verification-before-completion/SKILL.md"
memory_skill="$skills_root/sangfor-memory/SKILL.md"
brainstorm_skill="$skills_root/sangfor-brainstorming/SKILL.md"
debug_skill="$skills_root/sangfor-systematic-debugging/SKILL.md"
tdd_skill="$skills_root/sangfor-test-driven-development/SKILL.md"
writing_skills_skill="$skills_root/sangfor-writing-skills/SKILL.md"
skill_pressure_reference="$skills_root/sangfor-writing-skills/testing-skills-with-subagents.md"
executing_skill="$skills_root/sangfor-executing-plans/SKILL.md"
worktree_skill="$skills_root/sangfor-using-git-worktrees/SKILL.md"

# Closeout owns first push preparation. Verification and Memory are conditional
# subflows, while an unchanged authorized retry reuses one bound receipt.
require_pattern 'First.*closeout.*finishing|首次.*收尾.*finishing' "$entry_skill"
require_pattern '[Mm]issing or invalid.*receipt.*verification|receipt.*缺失.*失效.*verification' "$entry_skill"
require_pattern 'unchanged.*push retry.*no.*Skill reload|未变化.*重推.*不.*Skill' "$entry_skill"
require_pattern 'closeout-receipt' "$finish_skill"
require_pattern 'branch.*HEAD.*tree.*worktree.*push target.*full-verify.*deployment handoff.*memory-gate' "$finish_skill"
require_pattern 'unchanged.*push retry|未变化.*重推' "$finish_skill"
require_pattern 'do not reload.*use-sangfor-sop.*verification.*finishing.*Memory|不得重载.*入口.*验证.*收尾.*Memory' "$finish_skill"
require_pattern 'memory-gate: satisfied' "$finish_skill"
forbid_pattern 'Completion, commit, push, PR/MR.*verification-before-completion.*finishing-a-development-branch' "$entry_skill"
forbid_pattern 'Moving to next task|Delegating to agents|ANY expression of satisfaction' "$verify_skill"

# Frontmatter and integration prose must exclude common false-positive routes.
require_pattern '^description:.*not for.*read-only.*repository-process|^description:.*不适用于.*只读.*流程文档' "$brainstorm_skill"
require_pattern '^description:.*not for.*expected.*TDD.*RED|^description:.*不适用于.*预期.*TDD.*RED' "$debug_skill"
require_pattern '^description:.*risk-triggered|^description:.*风险触发' "$review_skill"
require_pattern '^description:.*not for.*unchanged.*push retry|^description:.*不适用于.*未变化.*重推' "$finish_skill"
require_pattern '^description:.*only when.*test-first.*not for.*Skill-policy|^description:.*仅.*test-first.*不适用于.*Skill' "$tdd_skill"
forbid_pattern 'Use when completing tasks' "$review_skill"
forbid_pattern 'You MUST understand sangfor-test-driven-development' "$writing_skills_skill"
forbid_pattern 'You MUST understand sangfor-test-driven-development' "$skill_pressure_reference"
forbid_pattern 'Always use subagents' "$writing_skills_skill"
require_pattern '[Rr]isk-scaled validation|风险分级验证' "$writing_skills_skill"
forbid_pattern 'NO SKILL WITHOUT A FAILING TEST FIRST|Write skill before testing.*Delete it|Run scenarios WITHOUT skill' \
  "$writing_skills_skill"
require_pattern '[Pp]rovided.*test strategy|给定.*测试策略' "$subagent_skill"
forbid_pattern '^\*\*Subagents should use:\*\*' "$subagent_skill"
forbid_pattern 'REQUIRED SUB-SKILL:.*sangfor-finishing-a-development-branch' "$executing_skill"
forbid_pattern 'sangfor-using-git-worktrees.*REQUIRED' "$executing_skill"
forbid_pattern 'sangfor-using-git-worktrees.*REQUIRED' "$subagent_skill"
forbid_pattern 'finishing-a-development-branch.*REQUIRED' "$worktree_skill"

require_pattern 'fork_turns.*none' "$parallel_skill"
require_pattern 'fork_turns.*none' "$subagent_skill"
require_pattern 'fork_context.*false' "$review_skill"
require_pattern 'fork_turns.*none' "$review_skill"
require_pattern 'fork_turns.*none' "$review_prompt"
require_pattern 'fork_turns.*none' "$spec_review_prompt"
require_pattern 'task packet|任务包' "$subagent_skill"
require_pattern 'task packet|任务包' "$mode_selection"
require_pattern 'full.*context.*inline|完整.*上下文.*inline|完整.*上下文.*controller' "$mode_selection"

# Delegated work is an ownership transfer, not a controller-driven step loop.
for delegated_file in \
  "$parallel_skill" \
  "$subagent_skill" \
  "$implementer_prompt" \
  "$review_skill" \
  "$review_prompt" \
  "$spec_review_prompt" \
  "$mode_selection"; do
  forbid_pattern 'fork_turns=["`]?all|fork_turns.*all.*exception|exception.*fork_turns.*all' \
    "$delegated_file"
done
require_pattern '[Tt]ask ownership|任务所有权|ownership transfer' "$parallel_skill"
require_pattern '[Tt]ask ownership|任务所有权|ownership transfer' "$subagent_skill"
require_pattern '[Ii]mpact closure|影响面闭包|reverse dependenc' "$parallel_skill"
require_pattern '[Ii]mpact closure|影响面闭包|reverse dependenc' "$implementer_prompt"
require_pattern 'investigat.*implement.*test.*review.*fix.*re-?verif|调查.*实现.*测试.*审查.*修复.*复验' \
  "$subagent_skill"
require_pattern '[Oo]wn task tree|自身任务树|worker.*dispatch.*review' "$subagent_skill"
require_pattern 'attention_required' "$subagent_skill"
require_pattern 'completed.*failed.*blocked|COMPLETED.*FAILED.*BLOCKED' "$subagent_skill"
require_pattern '[Tt]erminal receipt|终态收据' "$implementer_prompt"
require_pattern '[Ss]uccess.*controller.*must not.*redo|成功.*controller.*不得.*重做' "$subagent_skill"
require_pattern '[Tt]akeover.*failed|failed.*takeover|失败.*接管' "$subagent_skill"
forbid_pattern 'CONTINUE Task N\+1|controller-approval-required|controller approves same-agent continuation' \
  "$subagent_skill"
forbid_pattern 'Never begin Task N\+1.*controller|After reporting, wait' "$implementer_prompt"
forbid_pattern '[Ii]nspect only the named paths|Do NOT change other code|[Ss]pecific scope:.*[Oo]ne test file' \
  "$parallel_skill"
forbid_pattern '[Ii]nspect only the named paths|Do NOT change other code|forbidden scope' \
  "$implementer_prompt"

require_pattern 'Goal|目标' "$implementer_prompt"
require_pattern 'Paths|路径|Git range' "$implementer_prompt"
require_pattern 'Source contract|source contract|源合同' "$implementer_prompt"
require_pattern 'Test strategy|测试策略' "$implementer_prompt"
require_pattern 'Verification|验证命令' "$implementer_prompt"
require_pattern 'Stop boundary|停止边界' "$implementer_prompt"
require_pattern 'Expected report|期望回报' "$implementer_prompt"
require_pattern 'attention_required' "$implementer_prompt"
require_pattern 'use-sangfor-sop.*Status.*Todo.*Memory|SOP.*Status.*Todo.*Memory' "$implementer_prompt"
require_pattern '[Pp]rovided.*test strategy|[Tt]est strategy.*provided|supplied.*test strategy|给定.*测试策略' "$implementer_prompt"
require_pattern 'do not.*full.*plan.*design.*diff.*log.*chat|不得.*完整.*plan.*design.*diff.*日志.*对话' "$implementer_prompt"
require_max_lines "$implementer_prompt" 110

# Test strategy is three-tiered. Only test-first loads the full TDD skill;
# test-required and verification-only retain evidence without RED ceremony.
require_pattern 'test-first' "$entry_skill"
require_pattern 'test-required' "$entry_skill"
require_pattern 'verification-only' "$entry_skill"
require_pattern '[Ll]oad.*sangfor-test-driven-development.*test-first|test-first.*load.*sangfor-test-driven-development' \
  "$entry_skill"
require_pattern 'test-first' "$tdd_skill"
require_pattern 'test-required' "$tdd_skill"
require_pattern 'verification-only' "$tdd_skill"
require_pattern '[Vv]erification-only.*does not mean.*no verification|verification-only.*不.*不验证' \
  "$tdd_skill"
require_pattern '[Tt]est-required.*automated test|test-required.*自动测试' "$tdd_skill"
require_pattern '[Rr]isk-scaled validation|风险分级验证' "$writing_skills_skill"
require_pattern 'test-first.*test-required.*verification-only|test-first.*verification-only' \
  "$skills_root/sangfor-writing-plans/SKILL.md"
forbid_pattern 'Before writing Steps.*load.*sangfor-test-driven-development|Classify.*every implementation Task.*sangfor-test-driven-development' \
  "$skills_root/sangfor-writing-plans/SKILL.md"
forbid_pattern 'uncertain.*falls back to TDD|required.*tdd-skip.*verification-only|verification-only.*tdd-skip' \
  "$skills_root/sangfor-writing-plans/SKILL.md"
forbid_pattern 'TDD cycle complete for this task|Observable order.*test-path write preceded' \
  "$skills_root/sangfor-writing-plans/references/plan-execution-envelope.md"
require_pattern 'test-first.*TDD|TDD.*test-first' \
  "$skills_root/sangfor-writing-plans/references/plan-execution-envelope.md"
require_pattern 'test-required.*verification-only|verification-only.*test-required' \
  "$skills_root/sangfor-writing-plans/references/plan-execution-envelope.md"

# Final coverage remains a hard gate; TDD order is an independent per-slice
# strategy. The same separation must reach plan authoring, execution, compact
# plans, and completion receipts.
coverage_policy_files=(
  "$skills_root/sangfor-writing-plans/SKILL.md"
  "$skills_root/sangfor-writing-plans/references/plan-body-sections.md"
  "$skills_root/sangfor-writing-plans/references/plan-execution-envelope.md"
  "$profile"
  "$verify_skill"
)
for coverage_file in "${coverage_policy_files[@]}"; do
  require_pattern '100%.*production file|production file.*100%' "$coverage_file"
  require_pattern '[Ee]very.*changed production file.*evidence|each.*changed production file.*evidence' "$coverage_file"
done
require_pattern '[Ii]ndependent of test order|独立.*测试顺序' "$skills_root/sangfor-writing-plans/SKILL.md"
require_pattern 'test-required.*implement.*before.*tests|test-required.*先.*实现.*测试' "$skills_root/sangfor-writing-plans/SKILL.md"
require_pattern 'test-first.*RED|RED.*test-first' "$skills_root/sangfor-writing-plans/references/plan-body-sections.md"
require_pattern '[Cc]overage.*does not replace.*runtime.*integration.*deploy|覆盖率.*不得替代.*运行时.*集成.*部署' \
  "$skills_root/sangfor-writing-plans/references/plan-body-sections.md"
require_pattern '[Ll]ow-risk.*mapping|低风险.*映射' \
  "$skills_root/sangfor-writing-plans/references/plan-body-sections.md"
require_pattern '[Ss]tate machine|状态机' \
  "$skills_root/sangfor-writing-plans/references/plan-body-sections.md"
require_pattern '[Ss]ecurity.*compatibility|安全.*兼容' \
  "$skills_root/sangfor-writing-plans/references/plan-body-sections.md"

# Full verification is once per candidate delivery state. Evidence-only
# artifact reconciliation may supplement, but not silently invalidate or widen,
# a receipt.
require_pattern '[Oo]nce.*candidate delivery state|候选交付状态.*一次' "$verify_skill"
require_pattern 'evidence-only artifact reconciliation' "$verify_skill"
require_pattern 'requirements/AC.*impact-scope.*source.*tests.*configuration.*lockfiles.*generated.*command set.*deployment target' \
  "$verify_skill"
require_pattern 'artifact.*fingerprint|补充指纹' "$verify_skill"
require_pattern '[Ff]ail closed|缺一.*失效' "$verify_skill"
require_pattern 'evidence-only artifact reconciliation' "$entry_skill"
require_pattern 'evidence-only artifact reconciliation' "$finish_skill"

if rg --hidden -ni --glob '*.md' \
  --glob '!compact-coordination-profile.md' \
  'light-sop-lane\.md|SOP mode: light|SOP mode: full|SOP 模式：精简流程|Light-Assess|Light-Change|Light-Verify|light SOP|full SOP|Light-SOP|Full-SOP|light-SOP|full-SOP|轻量 SOP' \
  "$skills_root" "$repo_root/hooks"; then
  fail "current skill rules still generate or reference legacy light/精简 terminology"
fi

if rg --hidden -ni --glob '*.md' \
  --glob '!compact-coordination-profile.md' \
  --glob '!test-pressure-*.md' \
  'minimal([ /-])(code|implementation|fix|verify|verification|tier|check|checks|evidence|change|skill|subset)|minimal is green|minimal diff|light outcome scope|test minimally|MINIMAL only|Minimal vs full|Minimal Verification Checklist' \
  "$skills_root"; then
  fail "engineering or verification guidance still uses scope-bearing minimal/light wording"
fi

require_pattern 'SOP coordination profile.*compact.*standard' "$repo_root/hooks/sangfor-sop-session-start"
require_pattern 'Assess/Change/Verify' "$repo_root/hooks/sangfor-sop-session-start"
require_pattern 'requested outcome' "$repo_root/hooks/sangfor-sop-session-start"
require_pattern 'SOP coordination profile.*compact.*standard' "$repo_root/hooks/sangfor-sop-session-start.ps1"
require_pattern 'Assess/Change/Verify' "$repo_root/hooks/sangfor-sop-session-start.ps1"
require_pattern 'requested outcome' "$repo_root/hooks/sangfor-sop-session-start.ps1"
require_pattern 'compact.*Assess / Change / Verify.*standard.*L-Entry.*L-Artifacts' "$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"
require_pattern 'Compact coordination requires completed.*Verify.*standard coordination requires.*L-Review.*L-Artifacts' "$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"
require_pattern 'mandatory.*both compact and standard coordination' "$skills_root/use-sangfor-sop/references/cursor-tools.md"

for ordered_file in \
  "$skills_root/use-sangfor-sop/references/auto-entry-when-no-skill.md" \
  "$skills_root/use-sangfor-sop/references/platform-todo-sync.md" \
  "$skills_root/use-sangfor-sop/references/sop-lifecycle-todo-gate.md"; do
  require_tokens_in_order "$(cat "$ordered_file")" "${ordered_file#$repo_root/}" \
    'requested outcome' 'sibling surfaces' 'source-of-truth contracts' \
    'technical surfaces' 'impact-scope' 'full ship/pre-merge' 'coordination profile'
done

contract_home=$(mktemp -d)
trap 'rmdir "$contract_home"' EXIT
runtime_output=$(HOME="$contract_home" bash "$repo_root/hooks/sangfor-sop-session-start" codex SessionStart)
require_max_bytes "$runtime_output" 4000 'Codex SessionStart runtime output'
require_content_absent "$runtime_output" 'Codex SessionStart runtime output' \
  'Below is the full content' 'Palace map excerpt' 'Active memory-index rows' \
  '<EXTREMELY-IMPORTANT>' '# Platform Todo gate (SessionStart / Copilot instructions)'
require_tokens_in_order "$runtime_output" 'Codex SessionStart runtime output' \
  'requested outcome' 'sibling surfaces' 'source-of-truth contracts' \
  'technical surfaces' 'impact-scope' 'full ship/pre-merge' 'SOP coordination profile'
require_content_pattern 'MANDATORY ENTRY GATE' "$runtime_output" 'Codex SessionStart runtime output'
require_content_pattern 'If the Skill is unavailable.*stop before edits' "$runtime_output" 'Codex SessionStart runtime output'
require_content_absent "$runtime_output" 'Codex SessionStart runtime output' \
  'continue fail-open for ordinary work'

runtime_reentry_output=$(HOME="$contract_home" bash "$repo_root/hooks/sangfor-sop-session-start" codex UserPromptSubmit)
require_max_bytes "$runtime_reentry_output" 1600 'Codex UserPromptSubmit runtime output'
require_content_absent "$runtime_reentry_output" 'Codex UserPromptSubmit runtime output' \
  'Palace map excerpt' 'Active memory-index rows' '<EXTREMELY-IMPORTANT>' \
  '# Platform Todo gate (SessionStart / Copilot instructions)' \
  'classification affects work'
require_tokens_in_order "$runtime_reentry_output" 'Codex UserPromptSubmit narrow-load route' \
  'Clear classifications do not load' 'ambiguity' 'invalidation' 'recovery'
require_pattern '[Cc]lear.*classif.*(do not|without).*load|明确.*分类.*不.*加载' \
  "$repo_root/hooks/sangfor-sop-session-start"
require_tokens_in_order "$runtime_reentry_output" 'Codex UserPromptSubmit runtime output' \
  'new scope re-locks Path' 'requested outcome' 'sibling surfaces' \
  'source-of-truth contracts' 'technical surfaces' 'impact-scope' 'full ship/pre-merge' \
  'compact | standard' "profile's todos"
require_content_pattern 'MANDATORY RE-ENTRY GATE' "$runtime_reentry_output" 'Codex UserPromptSubmit runtime output'
require_content_pattern 'Only explicitly pure Q&A/read-only work may bypass' "$runtime_reentry_output" 'Codex UserPromptSubmit runtime output'
require_pattern '[Uu]nchanged authorized push retry|未变化.*已授权.*重推' "$repo_root/hooks/sangfor-sop-session-start"
require_pattern 'do not reload.*phase skills.*Memory|不得重载.*阶段 Skill.*Memory' "$repo_root/hooks/sangfor-sop-session-start"
require_pattern '[Uu]nchanged authorized push retry|未变化.*已授权.*重推' "$repo_root/hooks/sangfor-sop-session-start.ps1"
require_pattern '[Uu]nchanged authorized push retry|未变化.*已授权.*重推' "$repo_root/hooks/cursor-sangfor-sop-entry.user-rule.md"
require_pattern '[Uu]nchanged authorized push retry|未变化.*已授权.*重推' "$repo_root/hooks/copilot-sangfor-sop-entry.instructions.md"

if command -v pwsh >/dev/null 2>&1; then
  powershell_session_output=$(HOME="$contract_home" pwsh -NoProfile -File \
    "$repo_root/hooks/sangfor-sop-session-start.ps1" codex SessionStart)
  require_max_bytes "$powershell_session_output" 4000 'PowerShell SessionStart runtime output'
  require_content_absent "$powershell_session_output" 'PowerShell SessionStart runtime output' \
    'Below is the full content' 'Palace map excerpt' 'Active memory-index rows' \
    '<EXTREMELY-IMPORTANT>'
  require_tokens_in_order "$powershell_session_output" 'PowerShell SessionStart runtime output' \
    'requested outcome' 'sibling surfaces' 'source-of-truth contracts' \
    'technical surfaces' 'impact-scope' 'full ship/pre-merge' 'SOP coordination profile'
  require_content_pattern 'MANDATORY ENTRY GATE' "$powershell_session_output" \
    'PowerShell SessionStart runtime output'
  require_content_pattern 'If the Skill is unavailable.*stop before edits' "$powershell_session_output" \
    'PowerShell SessionStart runtime output'
  require_content_absent "$powershell_session_output" 'PowerShell SessionStart runtime output' \
    'continue fail-open for ordinary work'

  powershell_reentry_output=$(HOME="$contract_home" pwsh -NoProfile -File \
    "$repo_root/hooks/sangfor-sop-session-start.ps1" codex UserPromptSubmit)
  require_max_bytes "$powershell_reentry_output" 1600 'PowerShell UserPromptSubmit runtime output'
  require_content_absent "$powershell_reentry_output" 'PowerShell UserPromptSubmit runtime output' \
    'Palace map excerpt' 'Active memory-index rows' '<EXTREMELY-IMPORTANT>'
  require_tokens_in_order "$powershell_reentry_output" 'PowerShell UserPromptSubmit narrow-load route' \
    'Clear classifications do not load' 'ambiguity' 'invalidation' 'recovery'
  require_tokens_in_order "$powershell_reentry_output" 'PowerShell UserPromptSubmit runtime output' \
    'new scope re-locks Path' 'requested outcome' 'sibling surfaces' \
    'source-of-truth contracts' 'technical surfaces' 'impact-scope' 'full ship/pre-merge' \
    'compact | standard' "profile's todos"
  require_content_pattern 'MANDATORY RE-ENTRY GATE' "$powershell_reentry_output" \
    'PowerShell UserPromptSubmit runtime output'
  require_content_pattern 'Only explicitly pure Q&A/read-only work may bypass' "$powershell_reentry_output" \
    'PowerShell UserPromptSubmit runtime output'
else
  powershell_source=$(cat "$repo_root/hooks/sangfor-sop-session-start.ps1")
  require_content_absent "$powershell_source" 'PowerShell source fallback (pwsh unavailable)' \
    'Below is the full content' 'Palace map excerpt' 'Active memory-index rows' \
    '<EXTREMELY-IMPORTANT>'
  require_tokens_in_order "$powershell_source" \
    'PowerShell UserPromptSubmit source fallback (pwsh unavailable)' \
    'new scope re-locks Path' 'requested outcome' 'sibling surfaces' \
    'source-of-truth contracts' 'technical surfaces' 'impact-scope' 'full ship/pre-merge' \
    'compact | standard' "profile's todos"
  require_content_pattern 'MANDATORY ENTRY GATE' "$powershell_source" \
    'PowerShell source fallback (pwsh unavailable)'
  require_content_pattern 'If the Skill is unavailable.*stop before edits' "$powershell_source" \
    'PowerShell source fallback (pwsh unavailable)'
  require_content_pattern 'MANDATORY RE-ENTRY GATE' "$powershell_source" \
    'PowerShell source fallback (pwsh unavailable)'
  require_content_pattern 'Only explicitly pure Q&A/read-only work may bypass' "$powershell_source" \
    'PowerShell source fallback (pwsh unavailable)'
  require_content_absent "$powershell_source" 'PowerShell source fallback (pwsh unavailable)' \
    'continue fail-open for ordinary work'
fi

require_pattern 'New scope/path.*requested outcome.*sibling surfaces.*source-of-truth contracts.*technical surfaces.*impact-scope.*full ship/pre-merge.*choose profile.*compact.*Assess / Change / Verify.*standard.*Wave 1' \
  "$skills_root/use-sangfor-sop/references/cursor-tools.md"
require_pattern '提交/push/done.*Compact.*Verify.*standard.*L-Verify' \
  "$skills_root/use-sangfor-sop/references/cursor-tools.md"

require_pattern 'full ship/pre-merge' "$skills_root/sangfor-verification-before-completion/SKILL.md"
require_pattern '## Verify.*Full ship/pre-merge command set' "$skills_root/sangfor-verification-before-completion/SKILL.md"
require_pattern 'sibling surface|sibling-surface' "$skills_root/use-sangfor-sop/references/mid-session-addition-gates.md"
require_pattern 'source-of-truth' "$skills_root/sangfor-writing-plans/SKILL.md"
require_pattern 'invalidate.*receipt|receipt.*invalidate' "$skills_root/sangfor-verification-before-completion/SKILL.md"

verification_skill="$skills_root/sangfor-verification-before-completion/SKILL.md"
plan_sections="$skills_root/sangfor-writing-plans/references/plan-body-sections.md"
finish_skill="$skills_root/sangfor-finishing-a-development-branch/SKILL.md"

require_pattern 'impact-scope' "$verification_skill"
require_pattern '[Rr]everse dependency.*transitive closure|反向依赖.*传递闭包' "$verification_skill"
require_pattern 'affected-services' "$verification_skill"
require_pattern '[Ff]ail closed.*full-repo|回退.*全量' "$verification_skill"
require_pattern '[Aa]uthoritative.*whole-repo|权威.*全仓' "$verification_skill"
require_pattern 'receipt.*impact-scope|impact-scope.*receipt' "$verification_skill"
require_pattern 'impact-scope' "$profile"
require_pattern 'impact-scope' "$plan_sections"
require_pattern 'impact-scope' "$skills_root/sangfor-writing-plans/SKILL.md"
require_pattern 'impact-scope' "$skills_root/use-sangfor-sop/SKILL.md"
require_pattern 'impact-scope' "$skills_root/references/evidence-and-verification-tiers.md"
require_pattern 'impact-scope' "$finish_skill"

printf 'PASS: compact coordination profile contract\n'
