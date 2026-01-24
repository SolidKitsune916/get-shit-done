Plan: Ralph Wiggum Philosophy with GSD and GSD+Gastown
Summary
This plan documents how to apply the Ralph Wiggum Loop philosophy to GSD (Get Shit Done) in two configurations:

GSD Standalone - Single-agent execution with internal autopilot
GSD + Gastown - Multi-agent orchestration with Mayor coordination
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

User approved the plan
The plan has been approved and documents how to apply the Ralph Wiggum philosophy to both GSD standalone and GSD + Gastown.

---

## IMPLEMENTATION COMPLETE

The following Ralph Wiggum-style context compacting features have been implemented:

### 1. LEARNINGS.md - Compounding Knowledge File

**Template:** [get-shit-done/templates/learnings.md](get-shit-done/templates/learnings.md)

Structure:
- **Iteration Patterns** - What Works, What Doesn't Work, Prompt Tuning Signs
- **Technical Discoveries** - Codebase patterns, dependencies, gotchas
- **Phase Learnings** - Per-phase specific knowledge
- **Iteration Log** - Brief log of each iteration's outcome

### 2. Executor Agent Updated

**File:** [agents/gsd-executor.md](agents/gsd-executor.md)

Changes:
- New `<update_learnings>` step after execution
- Writes discoveries to LEARNINGS.md
- Includes LEARNINGS.md in final commit

### 3. Autopilot Workflow Updated

**File:** [get-shit-done/workflows/autopilot.md](get-shit-done/workflows/autopilot.md)

Changes:
- New `<load_learnings>` step at iteration start
- Reads LEARNINGS.md and extracts key sections
- Passes learnings to subagents
- Creates LEARNINGS.md if missing (first iteration)

### 4. PROMPT.md Template

**File:** [get-shit-done/templates/ralph-prompt.md](get-shit-done/templates/ralph-prompt.md)

Compact entry point for external Ralph loop.

### 5. External Ralph Loop Script

**File:** [scripts/ralph-gsd.sh](scripts/ralph-gsd.sh)

Usage:
```bash
./scripts/ralph-gsd.sh              # Default 50 iterations
./scripts/ralph-gsd.sh 100          # 100 iterations max
./scripts/ralph-gsd.sh 50 --unattended  # Auto-approve UAT
```

### 6. Autopilot Command Updated

**File:** [commands/gsd/autopilot.md](commands/gsd/autopilot.md)

Documents learnings feature and external Ralph loop option.

---

## How to Use

### Internal Autopilot (with learnings):
```bash
/gsd:autopilot --unattended
```
- Reads LEARNINGS.md at start
- Passes to subagents
- Updates after execution
- Fresh subagent context per plan

### External Ralph Loop (complete context reset):
```bash
./scripts/ralph-gsd.sh 50 --unattended
```
- Complete context reset between iterations
- LEARNINGS.md bridges iterations
- PROMPT.md fed to fresh Claude each time

---

## Key Files Reference

| File | Purpose |
|------|---------|
| `.planning/LEARNINGS.md` | Compounding knowledge (created on first autopilot run) |
| `.planning/PROMPT.md` | Entry point for external loop (generated by ralph-gsd.sh) |
| `.planning/STATE.md` | Current position tracking |
| `scripts/ralph-gsd.sh` | External bash loop script |

---

## What you now have:

The plan at warm-seeking-hollerith.md serves as a reference guide covering:

GSD Standalone - 3 Levels:

/gsd:autopilot --unattended - Internal loop, fresh subagent context
External bash loop wrapping GSD - Survives context exhaustion
Multi-milestone extended loop - Chains milestones automatically
GSD + Gastown - 3 Modes:

Interactive handoff → gt mayor attach
Autopilot handoff → Auto-starts Mayor in background
Full Gastown Ralph loop → Bash monitoring convoy status
Key Insight: The existing systems already implement Ralph Wiggum principles:

GSD's STATE.md = progress accumulates in files
GSD's subagent spawning = fresh context per action
Gastown's hooks = work persists across restarts
Gastown's convoy = verifiable completion tracking