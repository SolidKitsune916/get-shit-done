Plan: Fix Context Compacting for GSD Autopilot (Ralph-Style)
Problem Statement
GSD autopilot doesn't achieve true Ralph Wiggum context reset because:

No learnings file - Ralph's progress.txt compounds knowledge; GSD lacks this
SUMMARY.md is output, not input - Written after execution, not read at start
Orchestrator context accumulates - Internal autopilot keeps orchestrator running
No structured task status - Ralph's prd.json has explicit pass/fail per story
Gap Analysis
Ralph Wiggum	GSD Current	Gap
progress.txt - Learnings read at START	SUMMARY.md - Written at END	No iteration-start briefing
prd.json - Explicit pass/fail per story	ROADMAP.md - Checkboxes, no pass/fail	No structured task status
AGENTS.md - Permanent patterns	Nothing	No codebase-level patterns
Bash loop - Complete context reset	Internal loop - Orchestrator persists	Orchestrator context rot
prompt.md - Compact iteration prompt	None	No standardized entry point
Implementation Plan
Phase 1: Add LEARNINGS.md
Purpose: A compounding file read at the START of each iteration.

File: .planning/LEARNINGS.md

Structure:


# Learnings Log

## Iteration Patterns (Auto-Updated)

### What Works
- [Pattern discovered that led to success]
- [Approach that solved a recurring issue]

### What Doesn't Work
- [Anti-pattern that caused failures]
- [Approach to avoid]

### Prompt Tuning Signs
- "Always search codebase before assuming not implemented"
- "FULL IMPLEMENTATIONS ONLY. NO PLACEHOLDERS."
- "Do ONE task per iteration, not multiple"

## Per-Phase Learnings

### Phase 1: [name]
- [Specific learning from this phase]

### Phase 2: [name]
- [Specific learning]

---

*Updated: [timestamp] after iteration [N]*
Integration points:

Executor writes learnings after each plan execution
Autopilot reads learnings at start of each iteration
Subagents receive learnings in their context prompt
Learnings persist across context resets (file on disk)
Phase 2: Add Explicit Task Status Tracking
Enhance STATE.md with Ralph-style pass/fail:


## Task Status (prd.json style)

| Phase | Plan | Status | Passes | Last Attempt |
|-------|------|--------|--------|--------------|
| 01 | 01 | complete | ✓ | 2025-01-20 |
| 01 | 02 | complete | ✓ | 2025-01-20 |
| 02 | 01 | in_progress | - | 2025-01-20 |
| 02 | 02 | blocked | ✗ | 2025-01-20 |
Benefits:

Machine-readable status per task
Clear pass/fail for verification
Enables smarter retry logic
Phase 3: Create PROMPT.md Entry Point
Purpose: Compact prompt for external Ralph loop.

File: .planning/PROMPT.md

Template:


# GSD Autopilot Iteration

You are resuming GSD autopilot for project: {{PROJECT_NAME}}

## Current Position
{{Read from STATE.md}}

## Learnings (Read This First)
{{Read from LEARNINGS.md}}

## Your Task
1. Read STATE.md to determine current position
2. Read LEARNINGS.md to avoid repeating mistakes
3. Determine action: PLAN | EXECUTE | VERIFY | TRANSITION
4. Execute ONE action
5. Update LEARNINGS.md with any new patterns
6. Update STATE.md with new position
7. Exit (bash loop will restart you with fresh context)

## Success Criteria
- ONE task completed per iteration
- LEARNINGS.md updated if new pattern discovered
- STATE.md reflects new position
- Git commit if code changed

## Stop Conditions
Output `<promise>COMPLETE</promise>` when milestone is done.
Output `<promise>BLOCKED</promise>` if stuck (add BLOCKED: to STATE.md).
Phase 4: External Ralph Loop Script
File: scripts/ralph-gsd.sh


#!/bin/bash
# ralph-gsd.sh - True Ralph Wiggum loop for GSD

MAX_ITERATIONS=${1:-50}
ITERATION=0

while [ $ITERATION -lt $MAX_ITERATIONS ]; do
  ITERATION=$((ITERATION + 1))
  echo "═══════════════════════════════════════════"
  echo "  Ralph Iteration $ITERATION of $MAX_ITERATIONS"
  echo "═══════════════════════════════════════════"

  # Feed prompt to fresh Claude instance
  cat .planning/PROMPT.md | claude --dangerously-skip-permissions

  # Check for completion
  if grep -q "<promise>COMPLETE</promise>" .planning/STATE.md 2>/dev/null; then
    echo "✓ Milestone complete!"
    break
  fi

  # Check for blocked
  if grep -q "^BLOCKED:" .planning/STATE.md 2>/dev/null; then
    echo "✗ Blocked - see STATE.md for reason"
    break
  fi

  # Brief pause
  sleep 5
done

echo "═══════════════════════════════════════════"
echo "  Ralph finished after $ITERATION iterations"
echo "═══════════════════════════════════════════"
Phase 5: Update Autopilot Workflow
Modify: get-shit-done/workflows/autopilot.md

Changes:

Read LEARNINGS.md at start of each iteration
Pass learnings to subagents
Update LEARNINGS.md after execution
Add --ralph flag for external loop mode
New step after parse_arguments:


<step name="load_learnings">
Read learnings file if exists:

if [ -f .planning/LEARNINGS.md ]; then
  LEARNINGS=$(cat .planning/LEARNINGS.md)
else
  LEARNINGS=""
fi

Include in subagent context:
- Append to executor prompt
- Append to planner prompt
- Append to verifier prompt
</step>
New step after execute_action:


<step name="update_learnings">
After each action completes, check for new patterns:

Executor should write to LEARNINGS.md:
- If a search-before-implement pattern emerged
- If a specific approach worked well
- If an anti-pattern was discovered
- If prompt tuning is needed

Format for appending:
[timestamp] - Phase X Plan Y: [learning]
</step>
Phase 6: Gastown Integration
For Mayor:

Read LEARNINGS.md when starting session
Pass learnings to Polecats via hook context
Compile learnings from multiple agents into single file
For Polecats:

Write learnings to per-agent file: LEARNINGS-{agent}.md
Mayor merges at end of convoy
New file: .planning/LEARNINGS-convoy.md

Aggregated learnings from all agents in convoy
Mayor compiles after each phase
Files to Create/Modify
File	Action	Purpose
.planning/LEARNINGS.md	Create	Compounding learnings file
.planning/PROMPT.md	Create	Entry point for external loop
scripts/ralph-gsd.sh	Create	External bash loop script
get-shit-done/workflows/autopilot.md	Modify	Add learnings read/write
get-shit-done/templates/learnings.md	Create	Template for learnings file
agents/gsd-executor.md	Modify	Add learnings write step
STATE.md format	Modify	Add explicit pass/fail table
Implementation Order
Create LEARNINGS.md template (get-shit-done/templates/learnings.md)
Modify executor agent to write learnings after execution
Modify autopilot workflow to read learnings at start
Create PROMPT.md template for external loop entry
Create ralph-gsd.sh script for external loop
Update autopilot command to support --ralph flag
Test internal mode with learnings
Test external mode with bash loop
Verification
After implementation:

Run /gsd:autopilot --unattended - Verify LEARNINGS.md created and grows
Run ./scripts/ralph-gsd.sh 10 - Verify fresh context per iteration
Verify subagents receive learnings in their prompts
Verify patterns compound (iteration 5 knows patterns from 1-4)
Verify Gastown integration (Mayor reads learnings)
Summary of Changes
Before (current GSD):


Autopilot → Subagent → SUMMARY.md → Loop (orchestrator persists)
                                     ↑
                                   context rot
After (Ralph-style GSD):


PROMPT.md → Fresh Claude → Read LEARNINGS.md → Execute → Write LEARNINGS.md → Exit
                                                                                ↓
                                                                           Bash loop
                                                                                ↓
                                                                          Fresh Claude
Key improvement: Learnings compound in files, context resets completely.

Original Documentation (Reference)
Below is the original philosophy documentation for reference.

Ralph Wiggum Philosophy Core Principles
From OG_Ralph.md:

Principle	Description
Fresh Context Per Iteration	Each loop gets a clean context window, preventing "context rot"
Progress Accumulates in Files	Only code on disk and git history persist; failures are thrown away
Declarative Success Criteria	Describe end state, not steps; let Claude figure out the path
Verifiable Completion	Tasks must have objective success criteria (tests pass, types resolve, linter approves)
Persistence + Self-Correction	Beats single-shot perfection; multiple attempts converge on working solution
Configuration 1: GSD Standalone (Ralph Mode)
GSD already implements Ralph Wiggum principles via /gsd:autopilot. There are three levels of automation:

Level 1: Internal Autopilot (Default)
Command: /gsd:autopilot --unattended

How it works:

GSD's autopilot loop runs within a single Claude session
Iterates through: PLAN → EXECUTE → VERIFY → TRANSITION
Fresh subagent context per plan execution (200K token agents)
Progress tracked in .planning/STATE.md
Escape conditions: max iterations, stuck detection, BLOCKED sentinel
Best for:

Single milestones with 3-5 phases
Interactive development where you want to observe
Tasks that fit within one context window
Workflow:


# Initialize project
/gsd:new-project

# Start autopilot (auto-approves human verification)
/gsd:autopilot --unattended

# Monitor
cat .planning/STATE.md
Level 2: External Ralph Loop (Full Ralph Mode)
Command: External bash script wrapping GSD

How it works:

Bash loop feeds /gsd:autopilot to fresh Claude instances
Each Claude session gets completely fresh context
STATE.md bridges sessions (progress accumulates)
Survives context window exhaustion
Best for:

Large milestones (10+ phases)
Long-running tasks (days/weeks)
"Set and forget" execution
Workflow:


#!/bin/bash
# ralph-gsd.sh

while :; do
  echo "/gsd:autopilot --unattended --max-iterations=30" | claude

  # Check completion
  if grep -q "Result: Milestone complete" .planning/STATE.md; then
    echo "Milestone complete!"
    break
  fi

  # Check blocked
  if grep -q "^BLOCKED:" .planning/STATE.md; then
    echo "Blocked - human intervention needed"
    break
  fi

  sleep 10
done
Level 3: Multi-Milestone Ralph (Extended Ralph)
Command: Extended bash script that chains milestones

How it works:

Outer loop for milestones
Inner loop for autopilot iterations
Automatic milestone transitions
Full project completion tracking
Best for:

Multi-milestone projects
True autonomous development (like Huntley's "Cursed" compiler)
Workflow:


#!/bin/bash
# ralph-gsd-extended.sh

PROJECT_COMPLETE=false

while [ "$PROJECT_COMPLETE" = false ]; do
  # Run autopilot for current milestone
  echo "/gsd:autopilot --unattended" | claude

  if grep -q "Result: Milestone complete" .planning/STATE.md; then
    # Start next milestone
    echo "/gsd:new-milestone" | claude

    # Check if project marked complete
    if grep -q "Project Status: Complete" .planning/PROJECT.md; then
      PROJECT_COMPLETE=true
    fi
  fi

  sleep 30
done
Configuration 2: GSD + Gastown (Orchestrated Ralph)
Combines GSD planning with Gas Town's multi-agent execution. Three modes available:

Mode A: Interactive Handoff
Commands: /gsd:new-project → gt mayor attach

How it works:

GSD creates planning artifacts (PROJECT.md, REQUIREMENTS.md, ROADMAP.md)
User chooses "Hand off to Mayor (interactive)"
GSD packages artifacts into GASTOWN-HANDOFF.md
User starts Mayor session manually
Mayor spawns Polecat agents for parallel execution
Work persists in git-backed hooks (Ralph principle: progress in files)
Best for:

Complex projects with parallel work streams
When you want to observe multi-agent coordination
Projects requiring 5+ simultaneous agents
Workflow:


# GSD Planning Phase
/gsd:new-project
# Answer questions, approve roadmap
# Choose "Hand off to Mayor (interactive)"

# Gastown Execution Phase
gt mayor attach
# Mayor reads handoff, orchestrates execution

# Monitor
gt convoy list
gt agents
Mode B: Autopilot Handoff
Commands: /gsd:new-project → Auto-starts Mayor

How it works:

GSD creates planning artifacts
User chooses "Yes, autopilot (unattended)"
GSD packages artifacts and sends as TASK to Mayor
Mayor session starts automatically in background
Mayor spawns agents, tracks via convoy
Fully autonomous execution
Best for:

"Set and forget" multi-agent work
CI/CD integration
Large-scale parallel execution
Workflow:


# Single command starts everything
/gsd:new-project
# Choose "Yes, autopilot (unattended)"

# Monitor (optional)
gt convoy list
gt mayor status
gt agents
Mode C: Full Gastown Ralph Loop
Commands: External bash script with Gas Town

How it works:

Bash loop monitors convoy completion
Mayor sessions cycle via gt handoff
Fresh context for Mayor per phase (Ralph principle)
Hooks ensure work persists across restarts
Best for:

Maximum autonomy with multi-agent parallelism
Projects requiring weeks of autonomous work
When single-agent throughput isn't enough
Workflow:


#!/bin/bash
# ralph-gastown.sh

# Initial setup (run once)
/gsd:new-project
# Choose autopilot handoff

# Monitor loop
while :; do
  # Check convoy status
  CONVOY_STATUS=$(gt convoy list --json | jq -r '.convoys[0].status')

  if [ "$CONVOY_STATUS" = "complete" ]; then
    echo "Milestone complete!"
    break
  fi

  if [ "$CONVOY_STATUS" = "blocked" ]; then
    echo "Blocked - check gt convoy show"
    break
  fi

  # Mayor health check
  MAYOR_STATUS=$(gt mayor status)
  if echo "$MAYOR_STATUS" | grep -q "not running"; then
    echo "Restarting Mayor..."
    gt mayor start
  fi

  sleep 60
done
Comparison: When to Use Each Approach
Scenario	Approach	Reason
Simple milestone (3-5 phases)	GSD Standalone Level 1	Sufficient, lower overhead
Large milestone (10+ phases)	GSD Standalone Level 2	Survives context limits
Multi-milestone project	GSD Standalone Level 3	Chains work automatically
Parallel work streams	GSD + Gastown Mode A/B	Multiple agents in parallel
Maximum autonomy + scale	GSD + Gastown Mode C	Full Ralph + multi-agent
Key Implementation Notes
For GSD Standalone:
Existing /gsd:autopilot workflow already implements Ralph principles
--unattended flag auto-approves UAT prompts
STATE.md tracks iteration count, position, stuck detection
BLOCKED sentinel enables manual escape
For GSD + Gastown:
GASTOWN-HANDOFF.md packages planning artifacts
Mayor reads handoff via mail or file
Hooks persist agent work across restarts
Convoy tracks multi-agent progress
Success Criteria (Ralph-style):
Be brutally specific about "done"
Use checkpoints for complex tasks
Include escape valves for stuck loops
Set spending alerts (no built-in budget controls)
Files Reference
OG_Ralph.md - Original Ralph Wiggum philosophy
autopilot.md - GSD autopilot workflow
gastown-integration.md - GSD+Gastown integration guide
gastown-handoff.md - Handoff workflow
AUTOPILOT-GUIDE.md - Detailed autopilot guide
Next Steps (If Approved)
This is a documentation plan. No code changes are needed - the systems already exist and work together. The plan captures:

The Ralph Wiggum philosophy and how it maps to existing GSD features
Three levels of automation for GSD standalone
Three modes of operation for GSD + Gastown
When to use each approach
Sample scripts for external Ralph loops
If you want to create reusable scripts or additional documentation, that can be a follow-up task.