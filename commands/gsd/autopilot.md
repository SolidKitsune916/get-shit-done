---
name: gsd:autopilot
description: Run GSD in continuous loop mode until milestone complete (Ralph Wiggum style)
argument-hint: "[--max-iterations N] [--phase-only] [--unattended]"
allowed-tools:
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - Bash
  - Task
  - SlashCommand
---

<objective>
Execute GSD in a continuous loop until the current milestone is complete or an escape condition is hit.

Inspired by the Ralph Wiggum Loop: each iteration gets fresh context, progress accumulates in files, and the loop continues until verifiable completion.

**Key behaviors:**
- Forces YOLO mode internally (no confirmation prompts)
- Tracks iteration count in STATE.md
- Detects stuck loops (same position for N iterations)
- Supports BLOCKED sentinel for manual escape
- Fresh subagent context per phase execution
- `--unattended` mode auto-approves human verification (UAT) prompts
- **Reads LEARNINGS.md at start** (Ralph-style compounding knowledge)
- **Updates LEARNINGS.md with discoveries** (patterns accumulate)
</objective>

<execution_context>
@~/.claude/get-shit-done/workflows/autopilot.md
</execution_context>

<process>
**Follow the autopilot workflow** from `@~/.claude/get-shit-done/workflows/autopilot.md`.

The workflow handles all loop logic including:

1. Argument parsing (--max-iterations, --phase-only, --unattended)
2. **Load LEARNINGS.md** (Ralph-style accumulated wisdom)
3. STATE.md position detection
4. Route to appropriate action (plan/execute/transition)
5. Execute action with forced YOLO mode (pass learnings to subagents)
6. **Update LEARNINGS.md** with any discoveries
7. Update iteration tracking
8. Loop back or exit based on conditions

**Flags:**
- `--max-iterations N` — Stop after N iterations (default: 50)
- `--phase-only` — Stop after current phase completes
- `--unattended` — Auto-approve human verification prompts (no manual UAT)

**Escape conditions:**
- Milestone complete
- Max iterations reached
- BLOCKED sentinel in STATE.md
- Stuck detection (same position for 3+ iterations)
- Critical error during execution

**Learnings (Ralph-style context compacting):**

The workflow reads `.planning/LEARNINGS.md` at the start of each iteration and passes accumulated knowledge to subagents. This enables:
- Patterns compound across iterations (not just in-context)
- Fresh context per iteration (no context rot)
- Explicit "Prompt Tuning Signs" guide future behavior
- Codebase discoveries persist across context resets

**External Ralph Loop (Full Ralph Mode):**

For even more context isolation, use the external bash loop:

```bash
./scripts/ralph-gsd.sh [max-iterations] [--unattended]
```

This gives complete context reset between iterations by spawning fresh Claude instances. The LEARNINGS.md file bridges iterations.

**When to Use Each Mode:**

| Mode | Command | Best For |
|------|---------|----------|
| **Internal (Level 1)** | `/gsd:autopilot --unattended` | 3-5 phases, interactive observation |
| **External (Level 2)** | `./scripts/ralph-gsd.sh 100` | 10+ phases, survives context limits |
| **Multi-Agent (Level 3)** | `./scripts/ralph-gastown.sh 100` | Parallel work with Gas Town |

**Internal vs External:**

| Aspect | Internal (`--unattended`) | External (`ralph-gsd.sh`) |
|--------|---------------------------|---------------------------|
| Context | Subagents fresh, orchestrator persists | Everything fresh per iteration |
| Memory | ~500K context shared | ~200K fresh per iteration |
| Failure mode | Context rot after many phases | None (fresh each time) |
| Cost | Lower (reuses orchestrator) | Higher (full context reload) |
| Recovery | Manual restart if stuck | Auto-continues from STATE.md |

**Multi-Agent with Gas Town:**

For parallel execution using Gas Town's multi-agent system:

```bash
./scripts/ralph-gastown.sh [max-iterations] [--unattended]
```

Features:
- Mayor health monitoring and auto-restart
- Convoy status tracking for multi-agent progress
- 30s sleep between iterations for coordination
- Per-polecat learnings compiled to main LEARNINGS.md

**Monitoring Ralph Loops:**

```bash
# Check current position
cat .planning/STATE.md

# Check accumulated learnings
cat .planning/LEARNINGS.md

# For Gastown loops
gt convoy list
gt agents
```
</process>
