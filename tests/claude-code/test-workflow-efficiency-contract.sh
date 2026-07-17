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
SDD_WORKSPACE="$REPO_ROOT/skills/subagent-driven-development/scripts/sdd-workspace"
SKILL_TEST_RUNNER="$REPO_ROOT/tests/claude-code/run-skill-tests.sh"
README="$REPO_ROOT/README.md"

echo "Workflow efficiency contract tests"

assert_contains "$SKILL_TEST_RUNNER" '"test-workflow-efficiency-contract.sh"' \
  "default skill runner includes the workflow efficiency contract"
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
    assert_contains "$file" "$trigger" "$label documents the $trigger risk trigger"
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
assert_contains "$IMPLEMENTER" "If self-review changes" \
  "implementers invalidate evidence after self-review changes"
assert_contains "$IMPLEMENTER" "replace invalidated evidence before reporting" \
  "implementers replace self-review-stale evidence before reporting"
assert_not_contains "$IMPLEMENTER" "unedited output" \
  "implementer evidence permits secret redaction"
assert_contains "$IMPLEMENTER" "[REDACTED]" \
  "implementer evidence uses explicit redaction markers"

assert_contains "$REVIEWER" "Validate the evidence identity" \
  "task reviewers verify evidence before relying on it"
assert_contains "$EXECUTING" "deliverable-sized task" \
  "executing-plans consumes deliverable-sized tasks"
assert_contains "$EXECUTING" "At an R1/R2 boundary" \
  "executing-plans reviews risk boundaries"
assert_contains "$EXECUTING" "mandatory final whole-change" \
  "executing-plans preserves final review"
assert_contains "$EXECUTING" "repeat the final whole-change review" \
  "executing-plans repeats final review after fixes"
assert_contains "$REQUESTING_REVIEW" "R1 and R2 deliverable boundaries" \
  "requesting-code-review follows risk-scaled cadence"
assert_contains "$REQUESTING_REVIEW" "INTEGRATION_BASE_REF" \
  "requesting-code-review uses the recorded integration target"
assert_not_contains "$REQUESTING_REVIEW" "git merge-base main HEAD" \
  "requesting-code-review does not hardcode main"
assert_contains "$REQUESTING_REVIEW" "reviewer subagent is unavailable" \
  "requesting-code-review supports no-subagent platforms"
assert_contains "$REQUESTING_REVIEW" "cannot approve its own review checkpoint" \
  "requesting-code-review preserves independent approval"
assert_contains "$REQUESTING_REVIEW" "{REVIEW_GATE}" \
  "requesting-code-review identifies task and final gates"
assert_contains "$REQUESTING_REVIEW" "REVIEW_GATE: task" \
  "requesting-code-review example supplies the task review gate"
assert_contains "$REQUESTING_REVIEW" "VALIDATOR_EVIDENCE: <task evidence path or records>" \
  "requesting-code-review example supplies task validator evidence"
assert_not_contains "$REQUESTING_REVIEW" 'git log --oneline | grep "Task 1"' \
  "requesting-code-review example uses the recorded task base"
assert_contains "$FINAL_REVIEWER" "Treat missing, stale, failed, narrower, mismatched, or expired evidence" \
  "final reviewer fails closed on invalid evidence"
assert_contains "$FINAL_REVIEWER" "[REVIEW_GATE]" \
  "reviewer receives the active gate"
assert_contains "$FINAL_REVIEWER" "For a task gate" \
  "reviewer scopes task evidence to task claims"
assert_contains "$FINAL_REVIEWER" "For the final gate" \
  "reviewer requires all final claims"
assert_contains "$FINAL_REVIEWER" "required for this gate" \
  "reviewer fails closed only on gate-required evidence"
assert_contains "$FINAL_REVIEWER" "task-or-final evidence records" \
  "reviewer placeholder documents evidence for both review gates"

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
assert_contains "$VERIFYING" "Uncommitted fresh verification is not reusable evidence" \
  "verification distinguishes immediate from reusable evidence"
assert_contains "$VERIFYING" "rerun the required validators on the clean committed tree" \
  "verification records reusable evidence only after commit"
assert_not_contains "$VERIFYING" "unedited output" \
  "verification permits sanitized evidence output"
assert_contains "$VERIFYING" "[REDACTED]" \
  "verification requires explicit secret redaction markers"
assert_not_contains "$VERIFYING" "without having run verification" \
  "verification red flags permit matching reusable evidence"
assert_contains "$VERIFYING" "without valid verification evidence" \
  "verification red flags require evidence rather than a duplicate run"
assert_contains "$FINISHING" "valid final-tree validator evidence" \
  "branch finishing reuses valid final evidence"
assert_contains "$FINISHING" "affected final and integration validators" \
  "branch finishing revalidates changed integration trees"
assert_contains "$FINISHING" "before cleanup" \
  "branch finishing validates the merged tree before cleanup"
assert_not_contains "$FINISHING" "Proceed with failing tests" \
  "branch finishing red flags do not narrow the gate to tests"
assert_not_contains "$FINISHING" "Merge without verifying tests on result" \
  "branch finishing merge guard covers all final claims"
assert_not_contains "$FINISHING" "Verify tests before offering options" \
  "branch finishing checklist does not narrow final evidence to tests"
assert_contains "$FINISHING" "valid final evidence before offering options" \
  "branch finishing checklist requires valid final evidence"
assert_not_contains "$FINISHING" "all tests pass" \
  "branch finishing trigger does not imply tests alone are sufficient"
assert_contains "$FINISHING" "description: Use when development work has reached an integration, pull-request, retention, or discard decision point" \
  "branch finishing description is a trigger-only decision point"
assert_contains "$WORKTREES" "cannot prove" \
  "baseline evidence cannot prove the changed tree"
assert_contains "$SDD" "resolve it from this skill's directory" \
  "SDD resolves the workspace helper from the skill directory"
assert_contains "$SDD" "the target repository as the working directory" \
  "SDD keeps workspace helper execution in the target repository"
assert_not_contains "$SDD" "[Confirm R0: local command only, no exported contract or downstream dependency]" \
  "SDD does not classify a new CLI command as R0"
assert_contains "$SDD" "[Confirm R1: install-hook adds a user-facing CLI interface]" \
  "SDD classifies the CLI command example as R1"
assert_contains "$SDD" "Reran affected focused validators" \
  "SDD example reruns validators after a self-review fix"
assert_contains "$SDD" "Replaced invalidated validator evidence" \
  "SDD example replaces stale evidence after a self-review fix"
assert_contains "$SDD" "original merge base to the current HEAD" \
  "SDD rebuilds the whole-change review range after fixes"
assert_contains "$SDD" "repeat the final whole-change review" \
  "SDD repeats whole-change review after final fixes"
assert_not_contains "$SDD" "git merge-base main HEAD" \
  "SDD does not hardcode main as the integration base"

assert_not_contains "$README" "2-5 minutes each" \
  "README no longer promises microstep plans"
assert_not_contains "$README" "review after each task" \
  "README no longer promises unconditional task review"

tmp_repo="$(mktemp -d)"
if (
  cd "$tmp_repo" &&
  git init -q &&
  workspace="$("$SDD_WORKSPACE")" &&
  printf 'kind: validator\n' > "$workspace/final-evidence.md" &&
  git check-ignore -q ".superpowers/sdd/final-evidence.md" &&
  [[ -z "$(git status --porcelain)" ]]
); then
  pass "sdd-workspace keeps final evidence ignored and the tree clean"
else
  fail "sdd-workspace keeps final evidence ignored and the tree clean"
fi
rm -rf "$tmp_repo"

if [[ "$FAILURES" -gt 0 ]]; then
  echo "STATUS: FAILED ($FAILURES failure(s))"
  exit 1
fi

echo "STATUS: PASSED"
