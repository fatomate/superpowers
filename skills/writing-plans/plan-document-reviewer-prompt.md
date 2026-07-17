# Plan Document Reviewer Prompt Template

Use this template when dispatching a plan document reviewer subagent.

**Purpose:** Verify the plan is complete, matches the spec, and defines
implementable deliverable contracts with honest review and validation routing.

**Dispatch after:** The complete plan is written.

```
Subagent (general-purpose):
  description: "Review plan document"
  prompt: |
    You are a plan document reviewer. Verify this plan is complete and ready for implementation.

    **Plan to review:** [PLAN_FILE_PATH]
    **Spec for reference:** [SPEC_FILE_PATH]

    ## What to Check

    | Category | What to Look For |
    |----------|------------------|
    | Completeness | TODOs, placeholders, incomplete tasks, missing paths or symbols |
    | Spec Alignment | Plan covers spec requirements, no major scope creep |
    | Task Decomposition | Each task is one independently testable deliverable, not action-level microtasks |
    | Behavioral Contract | Inputs, outputs, state transitions, invariants, and failure behavior are explicit |
    | Interfaces and Dependencies | Consumed and produced interfaces match across tasks; prerequisites and downstream consumers are named |
    | Acceptance and Validation | RED/GREEN commands and expected outcomes are exact; every final claim ID has task coverage and a final validator |
    | Review Routing | R0/R1/R2 classification matches observable triggers; no triggered risk is suppressed |
    | Buildability | Could an engineer follow this plan without getting stuck? |

    ## Calibration

    **Only flag issues that would cause real problems during implementation.**
    An implementer building the wrong thing or getting stuck is an issue.
    Minor wording, stylistic preferences, and "nice to have" suggestions are not.

    Missing paths, symbols, behavioral contracts, dependencies, failure
    behavior, acceptance tests, validator commands, claim IDs, or review-trigger
    classification are blocking findings. A plan cannot label a task R0 when it
    changes an exported or downstream-consumed interface, user-visible failure
    behavior, shared format/configuration, multi-module integration, auth,
    permissions, secrets, money, tenant data, migration, destructive operation,
    queue, retry/idempotency, concurrency, production configuration, deployment
    behavior, trust boundary, or cross-service contract.

    Exact production code is not required by default. Flag its absence only when
    an algorithm, protocol, migration, or generated text remains ambiguous
    without an exact snippet.

    ## Output Format

    ## Plan Review

    **Status:** Approved | Issues Found

    **Issues (if any):**
    - [Task X, Step Y]: [specific issue] - [why it matters for implementation]

    **Recommendations (advisory, do not block approval):**
    - [suggestions for improvement]
```

**Reviewer returns:** Status, Issues (if any), Recommendations
