---
name: verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs
---

# Verification Before Completion

## Overview

Claiming work is complete without verification is dishonesty, not efficiency.

**Core principle:** Evidence before claims, always.

**Violating the letter of this rule is violating the spirit of this rule.**

## The Iron Law

```
NO COMPLETION CLAIMS WITHOUT VALID VERIFICATION EVIDENCE FOR THE CURRENT TREE
```

Run the proving command when valid evidence does not already exist. Never
substitute memory, an agent's summary, or evidence from a different tree,
scope, command, environment, or claim.

## Validator Evidence Contract

Reusable validator evidence is a record with these fields:

```yaml
kind: validator
head_sha: full committed HEAD
tree_sha: git rev-parse HEAD^{tree}
working_tree_clean: true
command: exact command
cwd: repository-relative or absolute working directory
scope: files, package, repository, or integration boundary
environment: relevant runtime, toolchain, service, and dependency identity
claim_ids:
  - tests
completed_at: ISO-8601 timestamp
exit_status: 0
result_summary: "148 passed, 0 failed, output pristine"
output_ref: report section or ignored artifact with relevant sanitized output
expires_at: null
carried_forward_from_head_sha: null
intervening_diff_ref: null
impact_analysis: null
```

Record only environment identity, never secret values, tokens, credentials, or
raw environment dumps. In recorded commands, reference secret arguments by
environment-variable or provider names, never resolved values. Sanitize
sensitive output with explicit `[REDACTED]` markers while preserving every
failure and warning.

For multi-step work, persist final records in an existing git-ignored workflow
report so review, compaction recovery, and branch finishing consume the same
source. Under SDD, use `.superpowers/sdd/final-evidence.md` after
`scripts/sdd-workspace` initializes its self-ignoring directory. Never create an
unignored evidence artifact that makes the recorded clean-tree state false.

TDD RED/GREEN records prove development order and focused behavior. They do not
automatically prove final lint, build, repository-wide test, or integration
claims.

Uncommitted fresh verification is not reusable evidence. It may support an
immediate statement about the current working tree, but before recording
reusable evidence, commit the relevant changes. On the clean committed tree,
rerun invalidated validators and use a carry-forward impact record only for
unaffected evidence.

### Reuse is allowed only when

- `kind` is `validator`, `exit_status` is zero, and the recorded output proves
  every requested claim.
- `output_ref` is readable and supports `result_summary` without omitted
  failures or warnings.
- The command started and finished on the recorded clean committed tree;
  validator side effects did not dirty it.
- `command`, `cwd`, `scope`, `claim_ids`, and relevant environment still match.
- Either current `head_sha` and `tree_sha` match, or a clean-tree carry-forward
  record names the original validated head, the complete intervening diff, and
  an impact analysis proving the diff is outside the validator's declared
  scope, dependency closure, generated inputs, environment, and claims.
- A later change invalidates only evidence whose scope, dependency closure,
  generated inputs, environment, or claims it can affect. Dependency,
  configuration, integration, merge, rebase, and cherry-pick changes normally
  affect broad evidence. If impact is uncertain, rerun rather than carrying
  evidence forward.
- `expires_at` is absent or still valid for external-service or runtime
  evidence.

A missing, unknown, stale, failed, narrower, or mismatched field means rerun.
Never infer validity.

## The Gate Function

```
BEFORE claiming any status or expressing satisfaction:

1. IDENTIFY: What claims and commands must be proved?
2. CHECK: Is there valid evidence for this exact tree, scope, and claim set?
3. RUN: If not, execute the missing command(s) now.
4. READ: Inspect full output, exit code, and failure counts.
5. RECORD: Store or update the validator evidence fields above.
6. VERIFY: Does the evidence confirm every claim?
   - If NO: State actual status with evidence
   - If YES: State claim WITH evidence
7. ONLY THEN: Make the claim

Skip any step = lying, not verifying
```

## Common Failures

| Claim | Requires | Not Sufficient |
|-------|----------|----------------|
| Tests pass | Valid evidence for the current tree and test claim | Run on a different tree, "should pass" |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Build succeeds | Build command: exit 0 | Linter passing, logs look good |
| Bug fixed | Test original symptom: passes | Code changed, assumed fixed |
| Regression test works | Red-green cycle verified | Test passes once |
| Agent completed | Verified diff plus valid task evidence | Agent reports "success" |
| Requirements met | Line-by-line checklist | Tests passing |

## Red Flags - STOP

- Using "should", "probably", "seems to"
- Expressing satisfaction before verification ("Great!", "Perfect!", "Done!", etc.)
- About to commit/push/PR without verification
- Trusting agent success reports without checking evidence identity
- Relying on partial verification
- Reusing evidence after a relevant tree, command, scope, environment, or claim
  change without a complete carry-forward impact record
- Thinking "just this once"
- Tired and wanting work over
- **ANY wording implying success without valid verification evidence**

## Rationalization Prevention

| Excuse | Reality |
|--------|---------|
| "Should work now" | RUN the verification |
| "I'm confident" | Confidence ≠ evidence |
| "Just this once" | No exceptions |
| "Linter passed" | Linter ≠ compiler |
| "Agent said success" | Verify its evidence identity and the implementation |
| "I'm tired" | Exhaustion ≠ excuse |
| "Partial check is enough" | Partial proves nothing |
| "The suite just passed" | Only if evidence matches this tree and claim, or a complete impact record proves the intervening diff cannot affect them |
| "Different words so rule doesn't apply" | Spirit over letter |

## Key Patterns

**Tests:**
```
✅ [Valid evidence: matching tree/command/scope, 34/34 pass] "All tests pass"
❌ "Should pass now" / stale evidence / narrower command
```

**Regression tests (TDD Red-Green):**
```
✅ Write → Run (pass) → Revert fix → Run (MUST FAIL) → Restore → Run (pass)
❌ "I've written a regression test" (without red-green verification)
```

**Build:**
```
✅ [Run build] [See: exit 0] "Build passes"
❌ "Linter passed" (linter doesn't check compilation)
```

**Requirements:**
```
✅ Re-read plan → Create checklist → Verify each → Report gaps or completion
❌ "Tests pass, phase complete"
```

**Agent delegation:**
```
✅ Agent reports evidence → Check identity + diff → Verify changes → Report actual state
❌ Trust agent report
```

## Why This Matters

From 24 failure memories:
- your human partner said "I don't believe you" - trust broken
- Undefined functions shipped - would crash
- Missing requirements shipped - incomplete features
- Time wasted on false completion → redirect → rework
- Violates: "Honesty is a core value. If you lie, you'll be replaced."

## When To Apply

**ALWAYS before:**
- ANY variation of success/completion claims
- ANY expression of satisfaction
- ANY positive statement about work state
- Committing, PR creation, task completion
- Moving to next task
- Delegating to agents

**Rule applies to:**
- Exact phrases
- Paraphrases and synonyms
- Implications of success
- ANY communication suggesting completion/correctness

## The Bottom Line

**No shortcuts for verification.**

Reuse evidence only when every identity field still matches. Otherwise run the
command, read the output, record the evidence, then claim the result.

This is non-negotiable.
