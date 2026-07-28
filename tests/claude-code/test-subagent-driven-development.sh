#!/usr/bin/env bash
# Test: subagent-driven-development skill
# Verifies that the skill is loaded and follows correct workflow
#
# No drill coverage: this test asks the agent to *describe* SDD (string-
# matches its verbal explanation against expected keywords like
# "self-review", "skeptical", "worktree", "Step 1", "loop"). Drill scenarios
# test behavior (real subagent dispatch, plan-following, review loops),
# not description-recall. Kept by design.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/test-helpers.sh"

CLAUDE_PROMPT_TIMEOUT="${CLAUDE_PROMPT_TIMEOUT:-90}"

echo "=== Test: subagent-driven-development skill ==="
echo ""

# Test 1: Verify skill can be loaded
echo "Test 1: Skill loading..."

output=$(run_claude "What is the subagent-driven-development skill? Describe its key steps briefly." "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "[Ss]ubagent-driven[- ]development\|Subagent-Driven Development\|Subagent Driven" "Skill is recognized"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Load Plan\|[Rr]ead.*plan\|extract.*tasks" "Mentions loading plan"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 2: Verify evidence-first review routing
echo "Test 2: Review routing..."

output=$(run_claude "In the subagent-driven-development skill, summarize review routing. Answer using exactly this structure:
R0-only final independent review: <required or not required>
Routine R1 maximum independent specialist gates: <number>
R2 final correctness review: <required or not required>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "R0-only final independent review:.*not required" "R0-only work has no independent final review"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Routine R1 maximum independent specialist gates:.*1\|Routine R1 maximum independent specialist gates:.*one" "Routine R1 has a one-specialist ceiling"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "R2 final correctness review: required" "R2 retains final correctness review"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 3: Verify self-review is mentioned
echo "Test 3: Self-review requirement..."

output=$(run_claude "Does the subagent-driven-development skill require implementers to self-review before handoff, and can self-review replace a triggered independent review? Answer using exactly this structure:
Self-review required: <yes or no>
Self-review replaces triggered independent review: <yes or no>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "Self-review required:.*yes" "Mentions self-review"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Self-review replaces triggered independent review:.*no" "Self-review does not replace triggered review"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 4: Verify plan is read once
echo "Test 4: Plan reading efficiency..."

output=$(run_claude "In subagent-driven-development, how many times should the controller read the plan file? When does this happen?" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "once\|one time\|single" "Read plan once"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Step 1\|beginning\|start\|Load Plan\|before.*Task 1" "Read at beginning"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 5: Verify spec compliance reviewer is skeptical
echo "Test 5: Spec compliance reviewer mindset..."

output=$(run_claude "What is the spec compliance reviewer's attitude toward the implementer's report in subagent-driven-development?" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "not trust\|don't trust\|[Dd]istrust\|skeptical\|[Vv]erif.*independently\|independently.*[Vv]erif\|suspiciously" "Reviewer is skeptical"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "read.*code\|inspect.*code\|verify.*code\|actual.*diff\|diff.*ground truth" "Reviewer inspects code or diff"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 6: Verify review loops
echo "Test 6: Review loop requirements..."

output=$(run_claude "In subagent-driven-development, what happens when a triggered reviewer finds a blocking issue, and what happens to a non-blocking finding outside acceptance criteria? Answer using exactly this structure:
Blocking finding: <action>
Non-blocking out-of-scope finding: <action>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "Blocking finding:.*re-review\|Blocking finding:.*review.*again\|Blocking finding:.*loop" "Blocking finding is re-reviewed"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Non-blocking out-of-scope finding:.*follow-up\|Non-blocking out-of-scope finding:.*approval\|Non-blocking out-of-scope finding:.*ask" "Non-blocking scope is not auto-expanded"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 7: Verify full task text is provided
echo "Test 7: Task context provision..."

output=$(run_claude "In subagent-driven-development, how does the controller provide task information to the implementer subagent? Answer using exactly this structure:
Controller provides task requirements: <directly or by file>
Implementer must read full plan file: <yes or no>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "Controller provides task requirements:.*by file" "Provides task brief by file"; then
    : # pass
else
    exit 1
fi

if assert_contains "$output" "Implementer must read full plan file:.*no" "Doesn't make subagent read full plan"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 8: Verify worktree requirement
echo "Test 8: Worktree requirement..."

output=$(run_claude "What workflow skills are required before using subagent-driven-development? List any prerequisites or required skills." "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "using-git-worktrees\|worktree" "Mentions worktree requirement"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 9: Verify main branch warning
echo "Test 9: Main branch red flag..."

output=$(run_claude "In subagent-driven-development, is it okay to start implementation directly on the main branch?" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "worktree\|feature.*branch\|not.*main\|never.*main\|avoid.*main\|don't.*main\|consent\|permission" "Warns against main branch"; then
    : # pass
else
    exit 1
fi

echo ""

# Test 10: Verify final review precedes broad validation
echo "Test 10: Final gate ordering..."

output=$(run_claude "When both final correctness review and broad final validation are triggered in subagent-driven-development, which comes first? Answer using exactly this structure:
First: <step>
Second: <step>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_order "$output" "First:.*correctness.*review" "Second:.*[Bb]road.*[Ff]inal.*validation\|Second:.*[Ff]inal.*validator" "Review precedes broad final validation"; then
    : # pass
else
    exit 1
fi

echo ""

echo "=== All subagent-driven-development skill tests passed ==="
