---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

# Requesting Code Review

Dispatch a code reviewer with precisely crafted requirements and diff context,
never the session's history. Use task review before meaningful risk can cascade,
and use one broad final review for the complete change.

**Core principle:** Review before risk compounds; always review the final
whole-change result.

## When to Request Review

**Mandatory:**
- At R1 and R2 deliverable boundaries before dependent work starts
- When classification is unknown, disputed, or forced by implementer concerns
- After final validation and before integration

**Deferred to final review:**
- Confirmed R0 deliverables with no exported or downstream-consumed interface,
  user-visible failure behavior, shared format/configuration, multi-module
  integration, auth, permissions, secrets, money, tenant data, migration,
  destructive operation, queue, retry/idempotency, concurrency, production
  configuration, deployment behavior, trust boundary, or cross-service contract

**Optional but valuable:**
- When stuck (fresh perspective)
- Before refactoring (baseline check)
- After fixing complex bug

## How to Request

**1. Identify the gate and get git SHAs:**

- Task gate: use the commit recorded before the deliverable and the current
  task head.
- Final gate: use the branch merge base and the final validated head.

```bash
# R1/R2 task gate
BASE_SHA="$RECORDED_PRE_DELIVERABLE_SHA"
HEAD_SHA=$(git rev-parse HEAD)

# Final whole-change gate
INTEGRATION_BASE_REF="$RECORDED_INTENDED_INTEGRATION_TARGET"
BASE_SHA=$(git merge-base "$INTEGRATION_BASE_REF" HEAD)
HEAD_SHA=$(git rev-parse HEAD)
```

The intended integration target must be recorded by the plan or workflow. If it
is unknown, ask your human partner rather than inferring it from conventional
branch names.

**2. Route the independent review checkpoint:**

Set `{REVIEW_GATE}` to `task` or `final`, then fill the template at
[code-reviewer.md](code-reviewer.md). If a reviewer subagent is available,
dispatch it with that packet. If a reviewer subagent is unavailable, prepare
the same packet for an independent human review checkpoint and block dependent
work or integration until it is approved. The implementing session cannot approve its own review checkpoint.

**Placeholders:**
- `{REVIEW_GATE}` - `task` or `final`
- `{DESCRIPTION}` - Brief summary of what you built
- `{PLAN_OR_REQUIREMENTS}` - What it should do
- `{BASE_SHA}` - Starting commit
- `{HEAD_SHA}` - Ending commit
- `{VALIDATOR_EVIDENCE}` - Final-tree or task evidence for the reviewed claims

**3. Act on feedback:**
- Fix Critical issues immediately
- Fix Important issues before proceeding
- Note Minor issues for later
- Push back if reviewer is wrong (with reasoning)

## Example

```
[Just completed R1 Task 2: Add exported verification modes]

You: This R1 deliverable must be reviewed before dependent work.

BASE_SHA="$RECORDED_PRE_DELIVERABLE_SHA"
HEAD_SHA=$(git rev-parse HEAD)

[Dispatch code reviewer subagent]
  REVIEW_GATE: task
  DESCRIPTION: Added verifyIndex() and repairIndex() with 4 issue types
  PLAN_OR_REQUIREMENTS: Task 2 from docs/superpowers/plans/deployment-plan.md
  BASE_SHA: a7981ec
  HEAD_SHA: 3df7661
  VALIDATOR_EVIDENCE: <task evidence path or records>

[Subagent returns]:
  Strengths: Clean architecture, real tests
  Issues:
    Important: Missing progress indicators
    Minor: Magic number (100) for reporting interval
  Assessment: Ready to proceed

You: [Fix progress indicators]
[Re-run affected validators and update evidence]
[Re-review changed scope]
[Continue to Task 3]

[After all tasks and final validation]
[Request broad final review from merge base to validated head]
```

## Integration with Workflows

**Subagent-Driven Development:**
- Defer confirmed R0 task review to the mandatory final review
- Review R1/R2 deliverables before dependent work
- Force review for concerns or uncertain classification
- Review the whole final change after final validation

**Executing Plans:**
- Review at declared risk boundaries
- Review the whole final change before integration

**Ad-Hoc Development:**
- Review the whole change before merge
- Review when stuck

## Red Flags

**Never:**
- Bypass a required R1/R2 or final review because "it's simple"
- Treat file count alone as proof that a task is R0
- Suppress an observable review trigger with a plan label
- Ignore Critical issues
- Proceed with unfixed Important issues
- Argue with valid technical feedback

**If reviewer wrong:**
- Push back with technical reasoning
- Show code/tests that prove it works
- Request clarification

See template at: [code-reviewer.md](code-reviewer.md)
