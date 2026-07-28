---
name: requesting-code-review
description: Use when a planned review boundary has unresolved correctness risk, dependent work would amplify an interface defect, or high-risk work is ready for final approval
---

# Requesting Code Review

Dispatch a code reviewer with precisely crafted requirements and diff context,
never the session's history. Review only when independent judgment closes an
observable correctness trigger.

**Core principle:** Review before risk compounds, not because a task or final
milestone exists.

## When to Request Review

**Mandatory:**
- When classification is unknown, disputed, or forced by implementer concerns
- At an R1 boundary only when dependent work would amplify an unreviewed
  interface defect or unresolved correctness uncertainty remains
- At an R2 boundary before dependent irreversible or high-blast-radius work
- For the final R2 whole-change result after implementation and focused
  evidence, before broad final validation
- When the approved plan or user explicitly requires deep review

**No independent review by default:**
- Confirmed R0 deliverables with no exported or downstream-consumed interface,
  user-visible failure behavior, shared format/configuration, multi-module
  integration, auth, permissions, secrets, money, tenant data, migration,
  destructive operation, queue, retry/idempotency, concurrency, production
  configuration, deployment behavior, trust boundary, or cross-service contract
- R0-only work needs no independent final review when evidence is complete and
  no concerns emerged
- Routine R1 work with complete evidence, no dependent amplification, and no
  unresolved correctness uncertainty

**Optional but valuable:**
- When stuck (fresh perspective)
- Before refactoring (baseline check)
- After fixing complex bug

Routine R1 work gets at most one independent specialist gate. If runtime or
platform evidence is the unresolved gap, route QA instead of code review. Use
both only when separate documented gaps require both.

## How to Request

**1. Identify the gate and get git SHAs:**

- Task gate: use the commit recorded before the deliverable and the current
  task head.
- Final gate: use the branch merge base and the focused-validated final
  candidate head.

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
dispatch it with that packet. If a required reviewer subagent is unavailable,
prepare the same packet for an independent human review checkpoint and block
only the dependent work or integration covered by that gate until it is
approved. The implementing session cannot approve its own review checkpoint
when independent review is required.

**Placeholders:**
- `{REVIEW_GATE}` - `task` or `final`
- `{DESCRIPTION}` - Brief summary of what you built
- `{PLAN_OR_REQUIREMENTS}` - What it should do
- `{BASE_SHA}` - Starting commit
- `{HEAD_SHA}` - Ending commit
- `{VALIDATOR_EVIDENCE}` - Candidate-tree task or final evidence for the
  reviewed correctness claims

**3. Act on feedback:**
- Fix Critical issues immediately
- Fix Important issues when they violate acceptance criteria, block release, or
  present a high-confidence material defect in the authorized scope
- Note Minor issues for later
- A non-blocking finding outside the acceptance criteria does not authorize scope expansion. Record it as a follow-up or ask before implementing it.
- Push back if reviewer is wrong (with reasoning)

## Example

```
[Just completed R1 Task 2: Add verification modes consumed by Task 3]

You: Task 3 will build on this interface, so a defect would amplify. This R1
deliverable needs one task review before dependent work.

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

[After all tasks and focused validation, before broad final validation]
[Request broad final review from merge base to the focused-validated candidate]
```

## Integration with Workflows

**Subagent-Driven Development:**
- Skip task and final review for confirmed R0-only work with complete evidence
- Review R1 only before dependent amplification or for unresolved correctness
- Review R2 at meaningful risk boundaries and at final
- Force review for concerns or uncertain classification
- Apply the plan's final specialist routing before broad final validation

**Executing Plans:**
- Review at declared risk boundaries
- Apply the plan's final specialist routing before integration

**Ad-Hoc Development:**
- Review only for an observable correctness trigger
- Review when stuck

## Red Flags

**Never:**
- Bypass a required R1/R2 review because "it's simple"
- Dispatch review solely because work is R1, multi-file, user-visible, final, or
  ready to merge
- Treat file count alone as proof that a task is R0
- Suppress an observable review trigger with a plan label
- Ignore Critical issues
- Proceed with an unfixed acceptance-violating or release-blocking Important
  issue
- Turn non-blocking hardening into implementation without scope authorization
- Argue with valid technical feedback

**If reviewer wrong:**
- Push back with technical reasoning
- Show code/tests that prove it works
- Request clarification

See template at: [code-reviewer.md](code-reviewer.md)
