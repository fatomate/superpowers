#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

FAILURES=0

pass() {
  echo "  [PASS] $1"
}

fail() {
  echo "  [FAIL] $1"
  FAILURES=$((FAILURES + 1))
}

assert_contains() {
  local file="$1"
  local text="$2"
  local description="$3"

  if grep -Fq "$text" "$file"; then
    pass "$description"
  else
    fail "$description"
  fi
}

assert_not_contains() {
  local file="$1"
  local text="$2"
  local description="$3"

  if grep -Fq "$text" "$file"; then
    fail "$description"
  else
    pass "$description"
  fi
}

WRITING_PLANS="$REPO_ROOT/skills/writing-plans/SKILL.md"
PLAN_REVIEWER="$REPO_ROOT/skills/writing-plans/plan-document-reviewer-prompt.md"
SDD="$REPO_ROOT/skills/subagent-driven-development/SKILL.md"
IMPLEMENTER="$REPO_ROOT/skills/subagent-driven-development/implementer-prompt.md"
REVIEWER="$REPO_ROOT/skills/subagent-driven-development/task-reviewer-prompt.md"
EXECUTING="$REPO_ROOT/skills/executing-plans/SKILL.md"
REQUESTING_REVIEW="$REPO_ROOT/skills/requesting-code-review/SKILL.md"
FINAL_REVIEWER="$REPO_ROOT/skills/requesting-code-review/code-reviewer.md"
VERIFYING="$REPO_ROOT/skills/verification-before-completion/SKILL.md"
FINISHING="$REPO_ROOT/skills/finishing-a-development-branch/SKILL.md"
WORKTREES="$REPO_ROOT/skills/using-git-worktrees/SKILL.md"
README="$REPO_ROOT/README.md"

echo "Workflow efficiency contract tests"

assert_contains "$WRITING_PLANS" "independently reviewable deliverable" \
  "plans use deliverable-sized tasks"
assert_contains "$WRITING_PLANS" "**Behavioral Contract:**" \
  "tasks define behavioral contracts"
assert_contains "$WRITING_PLANS" "**Review Triggers:**" \
  "tasks declare observable review triggers"
assert_contains "$WRITING_PLANS" "**Final Claims:**" \
  "tasks map focused work to final claims"
assert_not_contains "$WRITING_PLANS" "Each step is one action (2-5 minutes)" \
  "plans do not require action-level microsteps"
assert_not_contains "$WRITING_PLANS" "Complete code in every step" \
  "plans do not duplicate complete implementation code"
assert_not_contains "$WRITING_PLANS" "review between tasks" \
  "planning handoff does not restore unconditional task review"
assert_contains "$PLAN_REVIEWER" "A plan cannot label a task R0" \
  "plan review rejects suppressed risk triggers"
for file in "$WRITING_PLANS" "$PLAN_REVIEWER" "$SDD" "$REQUESTING_REVIEW"; do
  label="${file#"$REPO_ROOT/"}"
  for trigger in "money" "tenant data" "destructive" "idempotency"; do
    assert_contains "$file" "$trigger" "$label keeps $trigger out of R0"
  done
done

assert_contains "$SDD" "R0: bounded low risk" \
  "SDD defines the low-risk review tier"
assert_contains "$SDD" "R1: meaningful risk" \
  "SDD defines the meaningful-risk review tier"
assert_contains "$SDD" "R2: high risk" \
  "SDD defines the high-risk review tier"
assert_contains "$SDD" "Final whole-change review is mandatory" \
  "SDD preserves final whole-change review"
assert_contains "$SDD" "Unknown classification defaults to R1" \
  "SDD fails closed on unknown review risk"
assert_not_contains "$SDD" "Skip task review" \
  "SDD no longer forbids all review deferral"

assert_contains "$IMPLEMENTER" "focused validators" \
  "implementers own focused task validation"
assert_contains "$IMPLEMENTER" "**Validator Evidence**" \
  "implementers report reusable validator evidence"
assert_not_contains "$IMPLEMENTER" "full suite once before committing" \
  "implementers do not run the final suite per task"

assert_contains "$REVIEWER" "Validate the evidence identity" \
  "task reviewers verify evidence before relying on it"
assert_contains "$EXECUTING" "deliverable-sized task" \
  "executing-plans consumes deliverable-sized tasks"
assert_contains "$EXECUTING" "At an R1/R2 boundary" \
  "executing-plans reviews risk boundaries"
assert_contains "$EXECUTING" "mandatory final whole-change" \
  "executing-plans preserves final review"
assert_contains "$REQUESTING_REVIEW" "R1 and R2 deliverable boundaries" \
  "requesting-code-review follows risk-scaled cadence"
assert_contains "$FINAL_REVIEWER" "Treat missing, stale, failed, narrower, mismatched, or expired evidence" \
  "final reviewer fails closed on invalid evidence"

for field in head_sha tree_sha working_tree_clean command cwd scope environment claim_ids completed_at exit_status result_summary output_ref expires_at; do
  assert_contains "$VERIFYING" "$field" "validator evidence includes $field"
done
assert_contains "$VERIFYING" "Reuse is allowed only when" \
  "verification defines fail-closed evidence reuse"
assert_contains "$VERIFYING" "Never create an" \
  "verification preserves clean-tree evidence identity"
assert_contains "$VERIFYING" "scripts/sdd-workspace" \
  "SDD evidence uses a self-ignoring workspace"
assert_not_contains "$VERIFYING" ".superpowers/validation/" \
  "verification does not invent an unignored evidence directory"
assert_contains "$FINISHING" "valid final-tree validator evidence" \
  "branch finishing reuses valid final evidence"
assert_contains "$WORKTREES" "cannot prove" \
  "baseline evidence cannot prove the changed tree"

assert_not_contains "$README" "2-5 minutes each" \
  "README no longer promises microstep plans"
assert_not_contains "$README" "review after each task" \
  "README no longer promises unconditional task review"

if [[ "$FAILURES" -gt 0 ]]; then
  echo "STATUS: FAILED ($FAILURES failure(s))"
  exit 1
fi

echo "STATUS: PASSED"
