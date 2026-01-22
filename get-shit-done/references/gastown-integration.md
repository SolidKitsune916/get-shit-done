# GSD + Gas Town Integration Guide

Complete guide to the handoff workflow from GSD planning to Gas Town multi-agent execution.

## Overview

GSD handles **planning and roadmapping**. Gas Town handles **multi-agent orchestration**. This integration lets you:

1. Use GSD for deep questioning, research, requirements, and roadmap creation
2. Hand off completed planning artifacts to Gas Town's Mayor
3. Execute via Gas Town's multi-agent system with persistent work tracking

---

## Complete Workflow: GSD → Gas Town → Mayor

### Phase 1: GSD Creates Planning Artifacts

When you run `/gsd:new-project` or `/gsd:new-milestone`:

**GSD creates planning documents:**
- `.planning/PROJECT.md` — Project vision, core value, requirements
- `.planning/REQUIREMENTS.md` — All requirements with REQ-IDs
- `.planning/ROADMAP.md` — Phase breakdown with goals and success criteria
- `.planning/research/SUMMARY.md` — Research insights (if research was done)
- `.planning/STATE.md` — Project memory and current position

**After roadmap approval, GSD prompts:**
```
Gas Town Integration
"Hand off planning artifacts to The Mayor for multi-agent execution?"
- Yes, hand off to Mayor (interactive)
- Yes, autopilot (unattended)
- No, continue with GSD
```

---

### Phase 2: GSD Handoff Process (if you choose "Yes")

The `gastown-handoff.md` workflow executes automatically:

#### Step 1: Package Artifacts

- Reads all planning files
- Creates `.planning/GASTOWN-HANDOFF.md` with:
  - **Project Overview** — Core value, description, current milestone
  - **Requirements Summary** — All REQ-IDs and descriptions
  - **Roadmap Structure** — All phases with goals, requirements, success criteria
  - **Research Insights** — Stack recommendations, architecture patterns, pitfalls
  - **File References** — Where to find full documentation

#### Step 2: Create Convoy (Optional)

- Creates a Gas Town convoy: `gt convoy create "[Project Name] Roadmap" --notify --human`
- If bead formulas exist, creates beads for each phase
- Convoy tracks all work items together

#### Step 3: Notify Mayor

- Sends handoff document to Mayor via:
  - `gt mail send mayor` (preferred), OR
  - Copies to Mayor workspace, OR
  - Uses `gt prime --context` to inject into next session

#### Step 4: Present Completion

```
✓ Handoff document: .planning/GASTOWN-HANDOFF.md
✓ Convoy created: "[Project Name] Roadmap"
✓ Mayor notified

Next: Run `gt mayor attach`
```

---

### Phase 3: Starting the Mayor Session (`gt mayor attach`)

When you run `gt mayor attach`:

#### 1. Mayor Startup Protocol (Propulsion Principle)

The Mayor follows Gas Town's "Propulsion Principle":

```bash
# Step 1: Check hook for assigned work
gt hook

# Step 2: If work is hooked → EXECUTE IMMEDIATELY (no waiting)
# Step 3: If hook empty → Check mail for handoff messages
gt mail inbox

# Step 4: If mail has 🤝 HANDOFF subject → Read and continue that work
# Step 5: Otherwise → Wait for user instructions
```

**Key principle:** If work is on your hook, you execute it. No confirmation. No waiting. The hook IS your assignment.

#### 2. Mayor Receives Context

- Reads `.planning/GASTOWN-HANDOFF.md` (from mail or file)
- Has access to all `.planning/` files:
  - `PROJECT.md` — Full project context
  - `REQUIREMENTS.md` — All requirements
  - `ROADMAP.md` — Complete phase structure
  - `research/` — Research documents

#### 3. Mayor's Role

The Mayor is the **coordinator**. It:

- Reviews the roadmap and requirements
- Creates execution plans for each phase
- Spawns worker agents (Polecats) for execution
- Tracks progress via convoy
- Coordinates multi-agent work

---

### Phase 4: Mayor Orchestrates Execution

#### What the Mayor Does:

**1. Analyzes the Roadmap**
- Reads all phases from ROADMAP.md
- Understands dependencies between phases
- Identifies parallelizable work

**2. Creates Beads (Work Items)**
- Each phase (or plan) becomes a bead
- Beads are tracked in Gas Town's ledger
- Beads can be assigned to agents

**3. Spawns Agents**
- Uses `gt sling <bead-id> <rig>` to assign work
- Spawns Polecat agents for execution
- Each agent gets a hook with their assignment

**4. Tracks Progress**
- Monitors convoy status: `gt convoy list`
- Checks agent status: `gt agents`
- Reviews completed work

**5. Coordinates Multi-Agent Work**
- Manages dependencies between agents
- Handles handoffs between agents
- Ensures work completes in correct order

---

### Phase 5: Agent Execution (Polecats)

When Mayor spawns agents:

#### Each Polecat:

1. **Finds work on their hook** (`gt hook`)
2. **Executes immediately** (Propulsion Principle)
3. **Works in isolated sandbox** (git worktree)
4. **Commits work when complete**
5. **Signals completion to Mayor**

#### Work Persists:

- All work stored in git-backed hooks
- Survives agent restarts
- Can resume from any point

---

## Visual Workflow

```
┌─────────────────────────────────────────────────────────────┐
│ Phase 1: GSD Planning                                        │
├─────────────────────────────────────────────────────────────┤
│ /gsd:new-project                                             │
│   ↓                                                          │
│ Creates: PROJECT.md, REQUIREMENTS.md, ROADMAP.md            │
│   ↓                                                          │
│ Prompts: "Hand off to Mayor?"                               │
└─────────────────────────────────────────────────────────────┘
                        ↓
                        │ Yes
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 2: GSD Handoff                                        │
├─────────────────────────────────────────────────────────────┤
│ gastown-handoff.md workflow:                                │
│   1. Creates GASTOWN-HANDOFF.md                             │
│   2. Creates convoy                                          │
│   3. Sends mail to Mayor                                    │
│   4. Presents: "Run gt mayor attach"                        │
└─────────────────────────────────────────────────────────────┘
                        ↓
                        │
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 3: Mayor Session                                      │
├─────────────────────────────────────────────────────────────┤
│ gt mayor attach                                             │
│   ↓                                                          │
│ Mayor checks hook (gt hook)                                 │
│   ↓                                                          │
│ Mayor checks mail (gt mail inbox)                           │
│   ↓                                                          │
│ Mayor reads GASTOWN-HANDOFF.md                              │
│   ↓                                                          │
│ Mayor analyzes roadmap & requirements                       │
└─────────────────────────────────────────────────────────────┘
                        ↓
                        │
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 4: Mayor Orchestration                                │
├─────────────────────────────────────────────────────────────┤
│ Mayor creates beads for each phase                          │
│   ↓                                                          │
│ Mayor spawns agents (gt sling bead-id rig)                  │
│   ↓                                                          │
│ Mayor tracks progress (gt convoy list)                       │
└─────────────────────────────────────────────────────────────┘
                        ↓
                        │
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 5: Agent Execution                                    │
├─────────────────────────────────────────────────────────────┤
│ Polecat agents:                                             │
│   - Find work on hook                                        │
│   - Execute in isolated sandbox                             │
│   - Commit when complete                                     │
│   - Signal to Mayor                                          │
└─────────────────────────────────────────────────────────────┘
                        ↓
                        │
                        ↓
                  Milestone Complete
```

---

## Key Commands for Mayor

### Starting Mayor Session

```bash
# Start Mayor session
gt mayor attach
```

### Checking Work Status

```bash
# Check what's on your hook (assigned work)
gt hook

# Check mail (handoff messages)
gt mail inbox
gt mail read <id>

# View convoy status
gt convoy list
gt convoy show <id>

# Check agent status
gt agents

# View town status
gt status
```

### Orchestrating Work

```bash
# Spawn agents for work
gt sling <bead-id> <rig>

# Create convoy
gt convoy create "<name>" [bead-ids...] --notify --human

# List rigs
gt rig list

# View beads
bd mol list
bd show <bead-id>
```

---

## Differences: GSD vs Gas Town Execution

| Aspect | GSD Native | Gas Town (Mayor) |
|--------|------------|------------------|
| **Orchestration** | Single agent (Claude) | Multi-agent (Mayor + Polecats) |
| **Work Tracking** | ROADMAP.md + STATE.md | Convoy + Beads ledger |
| **Persistence** | Git commits | Git-backed hooks (survives restarts) |
| **Parallelization** | Limited (one agent) | True parallel (multiple agents) |
| **Scale** | Good for small-medium projects | Scales to 20-30 agents |
| **Context** | Lost on restart | Persists in hooks |
| **Best For** | Sequential phases, single focus | Complex projects, parallel work |

---

## Autopilot Mode

Select **"Yes, autopilot (unattended)"** to have GSD automatically:

1. Package planning artifacts into `GASTOWN-HANDOFF.md`
2. Create convoy for tracking
3. Send work to Mayor as a **task** (not just notification)
4. Start Mayor session in background (`gt mayor start`)

The Mayor will then:
- Read the handoff document automatically
- Create execution plans for each phase
- Spawn agents (Polecats) for parallel execution
- Execute autonomously without user intervention

### Interactive vs Autopilot

| Mode | User Action | Mayor Startup | Best For |
|------|------------|---------------|----------|
| **Interactive** | Run `gt mayor attach` manually | Manual start | Want to observe/control Mayor session |
| **Autopilot** | None (automatic) | Auto-starts in background | Set-and-forget execution |

### Monitoring Autopilot

```bash
# Track overall progress
gt convoy list

# See active workers
gt agents

# Attach to Mayor session (interactive view)
gt mayor attach

# Check Mayor status
gt mayor status
```

### Stopping Autopilot

```bash
# Stop Mayor session
gt mayor stop
```

**Note:** Stopping the Mayor doesn't lose work. All work is persisted in git-backed hooks and can be resumed later.

### Autopilot Completion Message

When autopilot mode completes, you'll see:

```
GSD + GAS TOWN HANDOFF COMPLETE (AUTOPILOT)

Planning artifacts handed off to Gas Town:
- Handoff document: .planning/GASTOWN-HANDOFF.md
- Convoy created: "[Project Name] Roadmap"
- Mayor notified with task
- Mayor session: RUNNING (background)

The Mayor is now orchestrating execution autonomously.

Monitor progress:
  gt convoy list      — Track overall progress
  gt agents           — See active workers
  gt mayor attach     — Attach to Mayor session (interactive)
  gt mayor status     — Check Mayor status
```

---

## When to Use Each Approach

### Use GSD Native (`/gsd:plan-phase` → `/gsd:execute-phase`)

- **Small to medium projects** (< 5 phases)
- **Sequential work** (phases depend on each other)
- **Single focus** (one thing at a time)
- **Simple coordination** (no complex dependencies)

### Use Gas Town Handoff (`gt mayor attach`)

- **Large projects** (5+ phases)
- **Parallel work** (independent phases can run simultaneously)
- **Complex coordination** (multiple agents, dependencies)
- **Long-running work** (need persistence across restarts)
- **Multi-agent orchestration** (20-30 agents)

---

## Handoff Document Structure

The `.planning/GASTOWN-HANDOFF.md` file contains:

```markdown
# Gas Town Handoff: [Project Name / Milestone Name]

**Created:** [date]
**Source:** GSD Roadmap Creation
**Status:** Ready for Mayor orchestration

## Project Overview
- Core Value: [one sentence]
- What This Is: [2-3 sentences]
- Current Milestone: [if applicable]

## Requirements Summary
- Total Requirements: [count]
- Categories: [list]
- Key requirements with REQ-IDs

## Roadmap Structure
- Phases: [N]
- Phase Range: [first] - [last]

### Phase Breakdown
[Each phase with:]
- Goal
- Requirements (REQ-IDs)
- Success Criteria

## Research Insights
- Stack Recommendations
- Architecture Patterns
- Pitfalls to Avoid

## Execution Context
- Project Root: [path]
- Git Repo: [url]
- Planning Files Location: `.planning/`

## Files Reference
- Links to all planning documents
```

---

## Troubleshooting

### Gas Town Not Detected

**Problem:** GSD doesn't prompt for handoff

**Solution:**
```bash
# Check if gt is installed
which gt

# If not in PATH, check common locations
[ -f "$HOME/go/bin/gt" ] && echo "Found at $HOME/go/bin/gt"

# Add to PATH in ~/.zshrc or ~/.bashrc
export PATH="$PATH:$HOME/go/bin"
```

### Mayor Can't Find Handoff Document

**Problem:** Mayor session doesn't see planning artifacts

**Solution:**
```bash
# Check if handoff document exists
cat .planning/GASTOWN-HANDOFF.md

# Check mail
gt mail inbox

# Manually send to Mayor
gt mail send mayor "$(cat .planning/GASTOWN-HANDOFF.md)"
```

### Convoy Not Created

**Problem:** Handoff completes but no convoy visible

**Solution:**
```bash
# Check convoy list
gt convoy list

# Create convoy manually if needed
gt convoy create "[Project Name] Roadmap" --notify --human
```

---

## Best Practices

1. **Complete GSD Planning First**
   - Don't hand off until roadmap is approved
   - Ensure all requirements are mapped to phases
   - Research should be complete (if done)

2. **Review Handoff Document**
   - Check `.planning/GASTOWN-HANDOFF.md` before starting Mayor
   - Verify all phases are included
   - Confirm file references are correct

3. **Start Mayor in Project Root**
   - Run `gt mayor attach` from project directory
   - Mayor needs access to `.planning/` folder
   - Git repo should be initialized

4. **Monitor Progress**
   - Use `gt convoy list` to track overall progress
   - Use `gt agents` to see active workers
   - Check `gt status` for system health

5. **Use Hooks for Persistence**
   - Work assigned via hooks survives restarts
   - Agents resume from hooks automatically
   - Don't manually manage agent state

---

## Example Workflow

```bash
# 1. Setup project structure
/gsd:setup

# 2. Add research files
# (add files to docs/guides/)

# 3. Initialize project with GSD
/gsd:new-project
# ... questioning, research, requirements, roadmap ...

# 4. When prompted, choose handoff mode:
#    - "Yes, hand off to Mayor" (interactive)
#    - "Yes, autopilot (unattended)" (autonomous)

# 5a. If interactive: Start Mayor session manually
gt mayor attach

# 5b. If autopilot: Mayor starts automatically in background

# 6. Mayor reads handoff, creates execution plan
# (Mayor does this automatically)

# 7. Monitor progress
gt convoy list
gt agents
gt mayor status  # (for autopilot mode)

# 8. When complete, milestone is done
```

---

## Summary

**The Complete Flow:**

1. **GSD creates planning artifacts** (roadmap, requirements, research)
2. **You choose to hand off** to Gas Town (prompted after roadmap)
   - **Interactive**: Manual Mayor session start
   - **Autopilot**: Automatic Mayor session start
3. **GSD packages everything** into `GASTOWN-HANDOFF.md` and notifies Mayor
4. **Mayor session starts** (manually with `gt mayor attach` or automatically in autopilot)
5. **Mayor reads handoff**, analyzes roadmap, creates execution plan
6. **Mayor spawns multiple agents** (Polecats) to execute phases in parallel
7. **Agents work in isolated sandboxes**, commit when done
8. **Mayor tracks progress** via convoy until milestone complete

The handoff preserves all GSD planning work and enables multi-agent orchestration through Gas Town's persistent, git-backed system.

---

*For more information:*
- GSD Documentation: See `/gsd:help`
- Gas Town Documentation: `gt help` or visit [Gas Town GitHub](https://github.com/steveyegge/gastown)
