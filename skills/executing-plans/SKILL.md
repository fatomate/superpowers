---
name: executing-plans
description: Use when you have a written implementation plan to execute in a separate session with review checkpoints
---

# Executing Plans

## Overview

Load plan, review critically, execute all tasks, report when complete.

**Announce at start:** "I'm using the executing-plans skill to implement this plan."

**Note:** Tell your human partner that Superpowers works much better with access to subagents. The quality of its work will be significantly higher if run on a platform with subagent support (Claude Code, Codex CLI, Codex App, and Copilot CLI all qualify; see the per-platform tool refs in `../using-superpowers/references/`). If subagents are available, use superpowers:subagent-driven-development instead of this skill.

## The Process

### Step 1: Load and Review Plan
1. Read plan file
2. Review critically - identify any questions or concerns about the plan
3. If concerns: Raise them with your human partner before starting
4. If no concerns: Create todos for the plan items and proceed

### Step 2: Execute Tasks

For each task:
1. Mark as in_progress
2. Follow the deliverable-sized task contract: behavior, interfaces,
   dependencies, acceptance tests, failure handling, and review triggers
3. Use RED-GREEN-REFACTOR for behavior changes
4. Run the focused task validators and record their evidence
5. At a declared review boundary, use `superpowers:requesting-code-review`
   before dependent work. R1 requires this only when dependent work would
   amplify an unreviewed interface defect or unresolved correctness uncertainty
   remains. R2 uses meaningful risk boundaries. For confirmed R0, record that no
   independent review is required.
6. Mark as completed

### Step 3: Complete Development

After all tasks complete and verified:
- Apply the plan's final review routing before broad final validation. R0-only
  work needs no independent final review; routine R1 review requires an
  observable correctness trigger; R2 final correctness review remains
  mandatory.
- If review fixes change the tree, replace invalidated final evidence and
  re-review only the affected scope. Regenerate the complete final range only
  when the final whole-change gate itself remains triggered.
- Run the plan's final validator set once on the final clean reviewed tree and
  record the evidence for every final claim in the current execution report or
  an existing git-ignored evidence file; if neither is available, keep it inline
  rather than creating an unignored artifact. If valid exact-tree evidence
  already proves every declared final claim, record reuse and run no additional
  command; do not invent a broad suite for the final phase.
- Announce: "I'm using the finishing-a-development-branch skill to complete this work."
- **REQUIRED SUB-SKILL:** Use superpowers:finishing-a-development-branch
- Follow that skill; it should reuse matching final evidence, present options,
  and execute the chosen integration path

## When to Stop and Ask for Help

**STOP executing immediately when:**
- Hit a blocker (missing dependency, test fails, instruction unclear)
- Plan has critical gaps preventing starting
- You don't understand an instruction
- Verification fails repeatedly

**Ask for clarification rather than guessing.**

## When to Revisit Earlier Steps

**Return to Review (Step 1) when:**
- Partner updates the plan based on your feedback
- Fundamental approach needs rethinking

**Don't force through blockers** - stop and ask.

## Remember
- Review plan critically first
- Follow each deliverable contract exactly
- Don't skip verifications
- Reference skills when plan says to
- Stop when blocked, don't guess
- Never start implementation on main/master branch without explicit user consent

## Integration

**Required workflow skills:**
- **superpowers:using-git-worktrees** - Ensures isolated workspace (creates one or verifies existing)
- **superpowers:writing-plans** - Creates the plan this skill executes
- **superpowers:finishing-a-development-branch** - Complete development after all tasks
