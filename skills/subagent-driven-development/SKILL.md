---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

Execute a plan with a fresh implementer subagent per deliverable,
risk-triggered task reviews, and evidence-triggered final specialist routing.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh context per deliverable + review only where independent
judgment closes a documented gap + valid evidence for the current tree

**Narration:** between tool calls, narrate at most one short line — the
ledger and the tool results carry the record.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping. The only reasons to stop are: BLOCKED status you cannot resolve, ambiguity that genuinely prevents progress, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the plan, so execute it.

## When to Use

```dot
digraph when_to_use {
    "Have implementation plan?" [shape=diamond];
    "Tasks mostly independent?" [shape=diamond];
    "Stay in this session?" [shape=diamond];
    "subagent-driven-development" [shape=box];
    "executing-plans" [shape=box];
    "Manual execution or brainstorm first" [shape=box];

    "Have implementation plan?" -> "Tasks mostly independent?" [label="yes"];
    "Have implementation plan?" -> "Manual execution or brainstorm first" [label="no"];
    "Tasks mostly independent?" -> "Stay in this session?" [label="yes"];
    "Tasks mostly independent?" -> "Manual execution or brainstorm first" [label="no - tightly coupled"];
    "Stay in this session?" -> "subagent-driven-development" [label="yes"];
    "Stay in this session?" -> "executing-plans" [label="no - parallel session"];
}
```

**vs. Executing Plans (parallel session):**
- Same session (no context switch)
- Fresh subagent per task (no context pollution)
- Review R1 before risk amplification, R2 at meaningful boundaries, and final
  candidates only when routing requires it
- Faster iteration (no human-in-loop between tasks)

## The Process

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task";
        "Dispatch implementer subagent (./implementer-prompt.md)" [shape=box];
        "Implementer subagent asks questions?" [shape=diamond];
        "Answer questions, provide context" [shape=box];
        "Implementer subagent implements, commits, validates, self-reviews" [shape=box];
        "Task review required by risk or concerns?" [shape=diamond];
        "Write diff file, dispatch task reviewer subagent (./task-reviewer-prompt.md)" [shape=box];
        "Task reviewer reports spec ✅ and quality approved?" [shape=diamond];
        "Dispatch fix subagent for Critical/Important findings" [shape=box];
        "Mark task complete; record reviewed or deferred status and evidence" [shape=box];
    }

    "Read plan, note context and global constraints, create todos" [shape=box];
    "More tasks remain?" [shape=diamond];
    "Final correctness review required?" [shape=diamond];
    "Dispatch final code reviewer subagent (../requesting-code-review/code-reviewer.md)" [shape=box];
    "Run final validator set once on final clean reviewed tree" [shape=box];
    "Use superpowers:finishing-a-development-branch" [shape=box style=filled fillcolor=lightgreen];

    "Read plan, note context and global constraints, create todos" -> "Dispatch implementer subagent (./implementer-prompt.md)";
    "Dispatch implementer subagent (./implementer-prompt.md)" -> "Implementer subagent asks questions?";
    "Implementer subagent asks questions?" -> "Answer questions, provide context" [label="yes"];
    "Answer questions, provide context" -> "Dispatch implementer subagent (./implementer-prompt.md)";
    "Implementer subagent asks questions?" -> "Implementer subagent implements, commits, validates, self-reviews" [label="no"];
    "Implementer subagent implements, commits, validates, self-reviews" -> "Task review required by risk or concerns?";
    "Task review required by risk or concerns?" -> "Write diff file, dispatch task reviewer subagent (./task-reviewer-prompt.md)" [label="yes"];
    "Task review required by risk or concerns?" -> "Mark task complete; record reviewed or deferred status and evidence" [label="no - R0 or untriggered R1"];
    "Write diff file, dispatch task reviewer subagent (./task-reviewer-prompt.md)" -> "Task reviewer reports spec ✅ and quality approved?";
    "Task reviewer reports spec ✅ and quality approved?" -> "Dispatch fix subagent for Critical/Important findings" [label="no"];
    "Dispatch fix subagent for Critical/Important findings" -> "Write diff file, dispatch task reviewer subagent (./task-reviewer-prompt.md)" [label="re-review"];
    "Task reviewer reports spec ✅ and quality approved?" -> "Mark task complete; record reviewed or deferred status and evidence" [label="yes"];
    "Mark task complete; record reviewed or deferred status and evidence" -> "More tasks remain?";
    "More tasks remain?" -> "Dispatch implementer subagent (./implementer-prompt.md)" [label="yes"];
    "More tasks remain?" -> "Final correctness review required?" [label="no"];
    "Final correctness review required?" -> "Dispatch final code reviewer subagent (../requesting-code-review/code-reviewer.md)" [label="yes"];
    "Final correctness review required?" -> "Run final validator set once on final clean reviewed tree" [label="no"];
    "Dispatch final code reviewer subagent (../requesting-code-review/code-reviewer.md)" -> "Run final validator set once on final clean reviewed tree";
    "Run final validator set once on final clean reviewed tree" -> "Use superpowers:finishing-a-development-branch";
}
```

## Pre-Flight Plan Review

Before dispatching Task 1, scan the plan once for conflicts:

- tasks that contradict each other or the plan's Global Constraints
- anything the plan explicitly mandates that the review rubric treats as a
  defect (a test that asserts nothing, verbatim duplication of a logic block)

Present everything you find to your human partner as one batched question —
each finding beside the plan text that mandates it, asking which governs —
before execution begins, not one interrupt per discovery mid-plan. If the
scan is clean, proceed without comment. The review loop remains the net for
conflicts that only emerge from implementation.

## Review Cadence

Classify each deliverable from observable plan and diff facts. File count alone
neither triggers nor suppresses review.

### R0: bounded low risk

Use only when the deliverable is localized and has none of the R1/R2 triggers
below: exported or downstream-consumed interfaces, user-visible failure
behavior, shared formats or configuration, multi-module integration, auth,
permissions, secrets, money, tenant data, migrations, destructive operations,
queues, retries, idempotency, concurrency, production configuration, deployment
behavior, trust boundaries, or cross-service contracts.

- No task reviewer.
- Record `review not required` in the progress ledger.
- R0-only work does not require an independent final code review when evidence
  is complete and no concerns emerged.

### R1: meaningful risk

Use when the deliverable changes an exported interface, user-visible failure
behavior, shared format or configuration, multi-module integration, or an
interface consumed by a later task.

- R1 classification alone does not trigger review.
- Review before dependent work only when dependent work would amplify an unreviewed interface defect or unresolved correctness uncertainty remains.
- Routine R1 work gets at most one independent specialist gate across task and
  final routing. If the task review closed the unchanged risk, do not duplicate
  it at final.
- A triggered review requires both spec-compliance and task-quality verdicts.

### R2: high risk

Use for auth, permissions, secrets, money, tenant data, migrations, destructive
operations, queues, retries, idempotency, concurrency, production
configuration, deployment behavior, trust boundaries, or cross-service
contracts.

- Review a risk-bearing slice before dependent work only when the next step is
  irreversible, high blast radius, or would make the defect materially harder
  to isolate.
- Add a specialist only for a concrete changed boundary or evidence gap.
- R2 final correctness review remains mandatory.

Unknown classification defaults to R1. A plan cannot suppress an observable
trigger by labeling the task R0. `DONE_WITH_CONCERNS`, unresolved assumptions,
unexpected architecture changes, or reviewer-requested follow-up force task
review. Downgrading a trigger requires an approved plan amendment.

## Model Selection

Use the least powerful model that can handle each role to conserve cost and increase speed.

**Mechanical implementation tasks** (isolated functions, clear specs, 1-2 files): use a fast, cheap model. Most implementation tasks are mechanical when the plan is well-specified.

**Integration and judgment tasks** (multi-file coordination, pattern matching, debugging): use a standard model.

**Architecture and design tasks**: use the most capable available model.
A triggered high-risk final review may need the most capable available model;
routine R1 review should scale to the actual diff and uncertainty.

**Review tasks**: choose the model with the same judgment, scaled to the
diff's size, complexity, and risk. A small mechanical diff does not need the
most capable model; a subtle concurrency change does.

**Always specify the model explicitly when dispatching a subagent.** An
omitted model inherits your session's model — often the most capable and
most expensive — which silently defeats this section.

**Turn count beats token price.** Wall-clock and context cost scale with how
many turns a subagent takes, and the cheapest models routinely take 2-3× the
turns on multi-step work — costing more overall. Use a mid-tier model as the
floor for reviewers and for implementers working from prose descriptions.
When the task's contract removes all design judgment and leaves mechanical
implementation plus testing, use the cheapest tier for that implementer.
Single-file mechanical fixes also take the cheapest tier.

**Task complexity signals (implementation tasks):**
- Touches 1-2 files with a complete behavioral contract → cheap model
- Touches multiple files with integration concerns → standard model
- Requires design judgment or broad codebase understanding → most capable model

## Handling Implementer Status

Implementer subagents report one of four statuses. Handle each appropriately:

**DONE:** Check the task's R0/R1/R2 classification against the actual diff and
validate the implementer's evidence identity. When the cadence above triggers a
task review, generate the review package (`scripts/review-package BASE HEAD`,
from this skill's directory; it prints the unique file path it wrote; BASE is
the commit you recorded before dispatching the implementer. Never use `HEAD~1`,
which silently drops all but the last commit of a multi-commit task), then
dispatch the task reviewer with the printed path. Otherwise record
`review not required` and continue.

**DONE_WITH_CONCERNS:** The implementer completed the work but flagged doubts.
Read the concerns, address correctness or scope questions, and dispatch a task
review regardless of the original tier.

**NEEDS_CONTEXT:** The implementer needs information that wasn't provided. Provide the missing context and re-dispatch.

**BLOCKED:** The implementer cannot complete the task. Assess the blocker:
1. If it's a context problem, provide more context and re-dispatch with the same model
2. If the task requires more reasoning, re-dispatch with a more capable model
3. If the task is too large, break it into smaller pieces
4. If the plan itself is wrong, escalate to the human

**Never** ignore an escalation or force the same model to retry without changes. If the implementer said it's stuck, something needs to change.

## Handling Reviewer ⚠️ Items

The task reviewer may report "⚠️ Cannot verify from diff" items — requirements
that live in unchanged code or span tasks. These do not block the rest of the
review, but you must resolve each one yourself before marking the task
complete: you hold the plan and cross-task context the reviewer
lacks. If you confirm an item is a real gap, treat it as a failed spec
review — send it back to the implementer and re-review.

## Validator Evidence Handoff

Use the evidence contract from `superpowers:verification-before-completion`.

- Implementers record focused validator evidence after the task is committed.
- Validate current clean HEAD/tree, command, working directory, scope, claim
  IDs, environment, exit status, result, supporting output, and expiry before
  relying on it.
- A task reviewer consumes valid evidence and runs only a focused challenge
  check for a specific unanswered doubt.
- After all deliverables, apply final specialist routing from the plan and the
  actual diff. Review the final candidate before broad final validation when a
  correctness gate is triggered. The reviewer consumes focused evidence for the
  candidate; broad runtime claims may still be pending.
- After the candidate is review-clean, or when no final review is required, run
  the plan's final validator set once on the final clean reviewed tree. Before
  writing evidence, run this skill's
  `scripts/sdd-workspace`: resolve it from this skill's directory while keeping
  the target repository as the working directory, then use the returned path to
  record `final-evidence.md` for every final claim.
- The final validator set may be empty when valid exact-tree evidence already
  proves every declared final claim and the plan requires no broader runtime,
  integration, build, or repository-wide claim. Record reuse; do not invent a
  broad suite merely because work reached the final phase.
- Code or generated-file changes, review fixes, dependency or configuration
  changes, merge, rebase, and cherry-pick invalidate affected evidence. Use the
  verification skill's carry-forward record only when the complete intervening
  diff provably cannot affect an evidence scope or claim.
- Missing or uncertain identity means rerun. Never promote focused task
  evidence into a broader final claim.

## Constructing Reviewer Prompts

Triggered task reviews are task-scoped gates. A triggered broad final review
happens once before broad final validation. When you fill a reviewer template:

- Do not add open-ended directives like "check all uses" or "run race tests
  if useful" without a concrete, task-specific reason
- Do not ask a reviewer to re-run a validator with valid matching evidence.
  The implementer's report carries task evidence; the controller carries final
  evidence.
- Do not pre-judge findings for the reviewer — never instruct a reviewer to
  ignore or not flag a specific issue. If you believe a finding would be a
  false positive, let the reviewer raise it and adjudicate it in the review
  loop. If the prompt you are writing contains "do not flag," "don't treat X
  as a defect," "at most Minor," or "the plan chose" — stop: you are
  pre-judging, usually to spare yourself a review loop.
- The global-constraints block you hand the reviewer is its attention
  lens. Copy the binding requirements verbatim from the plan's Global
  Constraints section or the spec: exact values, exact formats, and the
  stated relationships between components ("same layout as X", "matches
  Y"). The reviewer's template already carries the process rules (YAGNI,
  test hygiene, review method) — the constraints block is for what THIS
  project's spec demands.
- Hand the reviewer its diff as a file: run this skill's
  `scripts/review-package BASE HEAD` and pass the reviewer the file path
  it prints (or, without bash: `git log --oneline`, `git diff --stat`,
  and `git diff -U10` for the range, redirected to one uniquely named
  file). The output never enters your own context, and the reviewer sees
  the commit list, stat summary, and full diff with context in one Read
  call. Use the BASE you recorded before dispatching the implementer —
  never `HEAD~1`, which silently truncates multi-commit tasks.
- A dispatch prompt describes one task, not the session's history. Do not
  paste accumulated prior-task summaries ("state after Tasks 1-3") into
  later dispatches — a real session's dispatch hit 42k chars of which 99%
  was pasted history. A fresh subagent needs its task, the interfaces it
  touches, and the global constraints. Nothing else.
- Dispatch fix subagents for Critical findings and Important findings that
  violate acceptance criteria, block release, or are high-confidence material
  defects in the authorized scope. Record non-blocking hardening and Minor
  findings in the progress ledger as follow-ups; they do not authorize scope
  expansion.
- A finding labeled plan-mandated — or any finding that conflicts with
  what the plan's text requires — is the human's decision, like any plan
  contradiction: present the finding and the plan text, ask which governs.
  Do not dismiss the finding because the plan mandates it, and do not
  dispatch a fix that contradicts the plan without asking.
- A triggered final whole-change review gets a package too: run
  `scripts/review-package MERGE_BASE HEAD` (MERGE_BASE = the commit the
  branch started from relative to the recorded intended integration target;
  if that target is unknown, ask rather than infer it) and include the
  printed path in the final review dispatch, so the final reviewer reads
  one file instead of re-deriving the branch diff with git commands.
- Every fix dispatch carries the implementer contract: the fix subagent
  re-runs the tests covering its change and reports the results. Name the
  covering test files in the dispatch — a one-line fix does not need the
  whole suite. Before re-dispatching the reviewer, confirm the fix report
  contains the covering tests, the command run, and the output; dispatch
  the re-review once all three are present.
- If the final whole-change review returns findings, dispatch ONE fix
  subagent with the complete blocking and authorized findings list — not one
  fixer per finding.
  Per-finding fixers each rebuild context and re-run suites; a real
  session's final-review fix wave cost more than all its tasks combined.
  Rerun affected focused validators, regenerate the review package from the
  original merge base to the current HEAD when the whole-change gate remains
  triggered, and re-review only the affected scope. Once review is clean, run
  broad final validation once.

## File Handoffs

Everything you paste into a dispatch prompt — and everything a subagent
prints back — stays resident in your context for the rest of the session
and is re-read on every later turn. Hand artifacts over as files:

- **Task brief:** before dispatching an implementer, run this skill's
  `scripts/task-brief PLAN_FILE N` — it extracts the task's full text to a
  uniquely named file and prints the path. Compose the dispatch so the
  brief stays the single source of requirements. Your dispatch should
  contain: (1) one line on where this task fits in the project; (2) the
  brief path, introduced as "read this first — it is your requirements,
  with the exact values to use verbatim"; (3) interfaces and decisions
  from earlier tasks that the brief cannot know; (4) your resolution of
  any ambiguity you noticed in the brief; (5) the report-file path and
  report contract. Exact values (numbers, magic strings, signatures, test
  cases) appear only in the brief.
- **Report file:** name the implementer's report file after the brief
  (brief `…/task-N-brief.md` → report `…/task-N-report.md`) and put it in
  the dispatch prompt. The implementer writes the full report there and
  returns only status, commits, a one-line test summary, and concerns.
- **Reviewer inputs:** the task reviewer gets three paths — the same brief
  file, the report file, and the review package — plus the global
  constraints that bind the task.
- **Final reviewer inputs:** when triggered, the final reviewer gets the plan,
  whole-change review package, focused candidate evidence, any already-valid
  broader evidence, and unresolved follow-ups from the progress ledger.
- Fix dispatches append their fix report (with test results) to the same
  report file and return a short summary; re-reviews read the updated file.

## Durable Progress

Conversation memory does not survive compaction. In real sessions,
controllers that lost their place have re-dispatched entire completed task
sequences — the single most expensive failure observed. Track progress in
a ledger file, not only in todos.

- At skill start, check for a ledger:
  `cat "$(git rev-parse --show-toplevel)/.superpowers/sdd/progress.md"`. Tasks listed there
  as complete are DONE — do not re-dispatch them; resume at the first task
  not marked complete.
- When a task reaches its required gate, append one line to the ledger in the
  same message as your other bookkeeping:
  `Task N: complete (R0, commits <base7>..<head7>, review not required,
  evidence <report path>)` or
  `Task N: complete (R1/R2, commits <base7>..<head7>, review clean or not
  triggered,
  evidence <report path>)`.
- The ledger is your recovery map: the commits it names exist in git even
  when your context no longer remembers creating them. After compaction,
  trust the ledger and `git log` over your own recollection.
- `git clean -fdx` will destroy the ledger (it's git-ignored scratch); if
  that happens, recover from `git log`.

## Prompt Templates

- [implementer-prompt.md](implementer-prompt.md) - Dispatch implementer subagent
- [task-reviewer-prompt.md](task-reviewer-prompt.md) - Dispatch task reviewer subagent (spec compliance + code quality)
- Triggered final whole-change review: use superpowers:requesting-code-review's [code-reviewer.md](../requesting-code-review/code-reviewer.md)

## Example Workflow

```
You: I'm using Subagent-Driven Development to execute this plan.

[Read plan file once: docs/superpowers/plans/feature-plan.md]
[Create todos for all tasks]

Task 1: Hook installation script

[Run task-brief for Task 1; dispatch implementer with brief + report paths + context]

Implementer: "Before I begin - should the hook be installed at user or system level?"

You: "User level (~/.config/superpowers/hooks/)"

Implementer: "Got it. Implementing now..."
[Later] Implementer:
  - Implemented install-hook command
  - Added tests, 5/5 passing
  - Self-review: Found I missed --force flag, added it
  - Committed
  - Reran affected focused validators, 5/5 passing on the new clean committed tree
  - Replaced invalidated validator evidence

[Confirm R1: install-hook adds a user-facing CLI interface]
[Confirm review trigger: Task 2 will consume this CLI contract]
[Run review-package, dispatch task reviewer with the printed path]
Task reviewer: Spec ✅. Task quality: Approved.
[Mark Task 1 complete: review clean]

Task 2: Recovery modes

[Run task-brief for Task 2; dispatch implementer with brief + report paths + context]

Implementer: [No questions, proceeds]
Implementer:
  - Added verify/repair modes
  - 8/8 tests passing
  - Recorded focused validator evidence for the committed tree
  - Self-review: All good
  - Committed

[Confirm R1: exported modes are consumed by later tasks]
[Run review-package, dispatch task reviewer with the printed path]
Task reviewer: Spec ❌:
  - Missing: Progress reporting (spec says "report every 100 items")
  - Extra: Added --json flag (not requested)
  Issues (Important): Magic number (100)

[Dispatch fix subagent with all findings]
Fixer: Removed --json flag, added progress reporting, extracted PROGRESS_INTERVAL constant

[Task reviewer reviews again]
Task reviewer: Spec ✅. Task quality: Approved.

[Mark Task 2 complete]

...

[After all tasks]
[Apply final routing: R1 risks were already reviewed and no new correctness
uncertainty emerged, so no duplicate final code review]
[Run the final validator set once on the final clean reviewed tree and record
evidence]

Done!
```

## Advantages

**vs. Manual execution:**
- Subagents follow TDD naturally
- Fresh context per task (no confusion)
- Parallel-safe (subagents don't interfere)
- Subagent can ask questions (before AND during work)

**vs. Executing Plans:**
- Same session (no handoff)
- Continuous progress (no waiting)
- Review checkpoints triggered by observable risk

**Efficiency gains:**
- Controller curates exactly what context is needed; bulk artifacts move
  as files, not pasted text
- Subagent gets complete information upfront
- Questions surfaced before work begins (not after)

**Quality gates:**
- Self-review catches issues before handoff
- Triggered R1/R2 task review carries two verdicts: spec compliance and code
  quality
- R0-only work finishes without independent review when evidence is complete
- R2 retains final correctness review
- Review loops ensure fixes actually work
- Final validator evidence proves the current clean tree once
- Spec compliance prevents over/under-building
- Code quality ensures implementation is well-built

**Cost:**
- More subagent invocations only where R1/R2 evidence gaps justify them
- Controller does more prep work (extracting all tasks upfront)
- Triggered review loops add iterations where risk justifies them
- R0 deferral and evidence reuse avoid routine duplicate calls and suites

## Red Flags

**Never:**
- Start implementation on main/master branch without explicit user consent
- Bypass a triggered R1/R2 review, or accept it without both verdicts
- Classify an unknown or disputed task as R0
- Dispatch review solely because work is R1, multi-file, user-visible, final, or
  ready to merge
- Proceed with unfixed acceptance defects, release blockers, or high-confidence
  material defects in the authorized scope
- Implement non-blocking hardening outside acceptance criteria without scope
  authorization
- Dispatch multiple implementation subagents in parallel (conflicts)
- Make a subagent read the whole plan file (hand it its task brief —
  `scripts/task-brief` — instead)
- Skip scene-setting context (subagent needs to understand where task fits)
- Ignore subagent questions (answer before letting them proceed)
- Accept "close enough" on spec compliance (reviewer found spec issues = not done)
- Skip triggered review loops (reviewer found blocking issues = implementer
  fixes = affected scope re-reviewed)
- Let implementer self-review replace a triggered task or final review
- Tell a reviewer what not to flag, or pre-rate a finding's severity in the
  dispatch prompt ("treat it as Minor at most") — the plan's example code is
  a starting point, not evidence that its weaknesses were chosen
- Dispatch a task reviewer without a diff file — generate it first
  (`scripts/review-package BASE HEAD`) and name the printed path in the
  prompt
- Move to dependent work while a required review has open Critical/Important issues
- Reuse evidence after a relevant identity, scope, dependency, environment, or
  claim change without the verification skill's complete carry-forward record
- Re-dispatch a task the progress ledger already marks complete — check
  the ledger (and `git log`) after any compaction or resume

**If subagent asks questions:**
- Answer clearly and completely
- Provide additional context if needed
- Don't rush them into implementation

**If reviewer finds issues:**
- Implementer fixes blocking and authorized findings in one consolidated wave
- Reviewer re-reviews only the affected scope
- Record non-blocking out-of-scope hardening as follow-up
- Repeat only while a triggered gate has blocking findings

**If subagent fails task:**
- Dispatch fix subagent with specific instructions
- Don't try to fix manually (context pollution)

## Integration

**Required workflow skills:**
- **superpowers:using-git-worktrees** - Ensures isolated workspace (creates one or verifies existing)
- **superpowers:writing-plans** - Creates the plan this skill executes
- **superpowers:requesting-code-review** - Code review template when task or
  final routing triggers independent correctness review
- **superpowers:finishing-a-development-branch** - Complete development after all tasks

**Subagents should use:**
- **superpowers:test-driven-development** - Subagents follow TDD for each task

**Alternative workflow:**
- **superpowers:executing-plans** - Use for parallel session instead of same-session execution
