---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

# Writing Plans

## Overview

Write implementation contracts assuming the engineer has zero context for our
codebase and questionable taste. Document the behavior, boundaries, exact paths
and symbols, tests, dependencies, failure handling, review triggers, and
validation needed to build each deliverable without rediscovering the design.
DRY. YAGNI. TDD. Frequent commits.

Assume they are a skilled developer, but know almost nothing about our toolset or problem domain. Assume they don't know good test design very well.

**Announce at start:** "I'm using the writing-plans skill to create the implementation plan."

**Context:** If working in an isolated worktree, it should have been created via the `superpowers:using-git-worktrees` skill at execution time.

**Save plans to:** `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md`
- (User preferences for plan location override this default)

## Scope Check

If the spec covers multiple independent subsystems, it should have been broken into sub-project specs during brainstorming. If it wasn't, suggest breaking this into separate plans — one per subsystem. Each plan should produce working, testable software on its own.

## File Structure

Before defining tasks, map out which files will be created or modified and what each one is responsible for. This is where decomposition decisions get locked in.

- Design units with clear boundaries and well-defined interfaces. Each file should have one clear responsibility.
- You reason best about code you can hold in context at once, and your edits are more reliable when files are focused. Prefer smaller, focused files over large ones that do too much.
- Files that change together should live together. Split by responsibility, not by technical layer.
- In existing codebases, follow established patterns. If the codebase uses large files, don't unilaterally restructure - but if a file you're modifying has grown unwieldy, including a split in the plan is reasonable.

This structure informs the task decomposition. Each task should produce self-contained changes that make sense independently.

## Task Right-Sizing

A task is one coherent, independently reviewable deliverable with its own
complete test cycle. Fold setup, configuration, scaffolding, documentation, and
the RED-GREEN-REFACTOR cycle into the deliverable that needs them. Split only
when one result can be accepted or rejected without rejecting its neighbor.

## Deliverable-Sized Contract Granularity

Do not turn setup, one test, one implementation edit, one validator command, and
one commit into separate plan tasks. Keep those ordered actions inside the
deliverable's contract. A task boundary should reduce coordination or review
risk, not create another dispatch merely because five minutes elapsed.

## Plan Document Header

**Every plan MUST start with this header:**

```markdown
# [Feature Name] Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

## Global Constraints

[The spec's project-wide requirements — version floors, dependency limits,
naming and copy rules, platform requirements — one line each, with exact
values copied verbatim from the spec. Every task's requirements implicitly
include this section.]

## Workflow Contract

| Claim ID | Required final outcome | Validator command | Expected result |
|----------|------------------------|-------------------|-----------------|
| C1 | [observable outcome] | `[exact command]` | [exit status and signal] |

- Observable high-risk surfaces that require task-boundary review
- Final specialist routing: `none`, correctness review, runtime/QA evidence, or
  triggered security review, with the observable evidence gap for each
- Integration validator commands for any merge, rebase, cherry-pick, or other
  operation that creates a new tree
- Expiry conditions for external-service or runtime evidence, if applicable

---
```

## Task Structure

````markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py:123-145`
- Test: `tests/exact/path/to/test.py`

**Interfaces:**
- Consumes: [what this task uses from earlier tasks — exact signatures]
- Produces: [what later tasks rely on — exact function names, parameter
  and return types. A task's implementer sees only their own task; this
  block is how they learn the names and types neighboring tasks use.]

**Behavioral Contract:**
- Inputs and preconditions: [exact values, states, or events]
- Outputs and state transitions: [observable behavior]
- Invariants and failure behavior: [errors, retries, rollback, compatibility]

**Acceptance Tests:**
- RED: `[exact command]` → [specific expected failure before implementation]
- GREEN: `[exact command]` → [specific expected passing result]
- Edge cases: [named behaviors and expected outcomes]

**Dependencies:**
- Requires: [earlier task, existing helper, external prerequisite]
- Enables: [later task or consumer]

**Failure / Rollback:**
- [how partial work fails safely and how to revert this deliverable]

**Review Triggers:**
- [R0, R1, or R2 plus every observable risk; use `R0: none` only when no
  exported or downstream-consumed interface, user-visible failure behavior,
  shared format/configuration, multi-module integration, auth, permissions,
  secrets, money, tenant data, migration, destructive operation, queue,
  retry/idempotency, concurrency, production configuration, deployment effect,
  trust boundary, or cross-service contract changes. Then state `review: none`
  unless dependent work would amplify an unreviewed R1 interface defect,
  correctness uncertainty remains, or an R2 boundary requires review.]

**Focused Validation:**
- `[exact task-slice command]` → [claim it proves]

**Final Claims:**
- [IDs from the top-level Workflow Contract covered by this task]

**Implementation Notes:**
- [existing helpers, constraints, algorithms, or protocol shapes to reuse]
- Include an exact code snippet only when an algorithm, protocol, migration, or
  generated text would otherwise be ambiguous. Do not duplicate the complete
  production implementation by default.

- [ ] Implement this deliverable with RED-GREEN-REFACTOR and commit it.
````

## No Placeholders

Every step must contain the actual content an engineer needs. These are **plan failures** — never write them:
- "TBD", "TODO", "implement later", "fill in details"
- "Add appropriate error handling" / "add validation" / "handle edge cases"
- "Write tests for the above" (without named behavior, command, and expected result)
- "Similar to Task N" (name the exact dependency or reusable interface)
- Contracts that describe what to do without exact paths, symbols, behavior,
  commands, or observable outcomes
- References to types, functions, or methods not defined in any task

## Remember
- Exact file paths always
- Exact symbols, interfaces, behavioral contracts, and failure behavior
- Exact commands with expected output
- Explicit dependencies, review triggers, and final claim IDs
- Production code only when it removes real ambiguity
- DRY, YAGNI, TDD, frequent commits

## Self-Review

After writing the complete plan, look at the spec with fresh eyes and check the plan against it. This is a checklist you run yourself — not a subagent dispatch.

**1. Spec coverage:** Skim each section/requirement in the spec. Can you point to a task that implements it? List any gaps.

**2. Placeholder scan:** Search your plan for red flags — any of the patterns from the "No Placeholders" section above. Fix them.

**3. Type consistency:** Do the types, method signatures, and property names you used in later tasks match what you defined in earlier tasks? A function called `clearLayers()` in Task 3 but `clearFullLayers()` in Task 7 is a bug.

**4. Contract coverage:** Does every task include behavior, acceptance tests,
dependencies, failure handling, review triggers, focused validation, and final
claim IDs? Does every final claim have a validator command?

**5. Review classification and budget:** Does an R0 task actually have none of
the complete R1/R2 risks listed in the task template? Unknown or disputed
classification defaults to R1. Routine R1 uses at most one specialist gate and
does not require review merely because it is R1. Does final specialist routing
name an observable unresolved gap rather than a tier label?

If you find issues, fix them inline. No need to re-review — just fix and move on. If you find a spec requirement with no task, add the task.

## Execution Handoff

After saving the plan, offer execution choice:

**"Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Two execution options:**

**1. Subagent-Driven (recommended)** - I dispatch a fresh subagent per
deliverable and apply evidence-triggered task and final review routing

**2. Inline Execution** - Execute tasks in this session using executing-plans, batch execution with checkpoints

**Which approach?"**

**If Subagent-Driven chosen:**
- **REQUIRED SUB-SKILL:** Use superpowers:subagent-driven-development
- Fresh subagent per deliverable + evidence-triggered task and final review

**If Inline Execution chosen:**
- **REQUIRED SUB-SKILL:** Use superpowers:executing-plans
- Batch execution with checkpoints for review
