# Using GSD to Improve an Existing Project

A practical guide for applying the GSD (Get Shit Done) workflow to brownfield codebases.

---

## Overview

GSD isn't just for greenfield projects. Its systematic approach shines when improving existing codebases: adding features, fixing technical debt, refactoring, or modernizing legacy code.

**Key difference from greenfield:** You have existing code, conventions, and constraints. GSD's codebase analysis tools help Claude understand your project before making changes.

---

## Quick Start (TL;DR)

```bash
# 1. Understand your codebase (parallel agents analyze it)
/gsd:map-codebase

# 2. Initialize project with improvement goals
/gsd:new-project

# 3. Check what's next
/gsd:progress

# 4. Plan and execute phases
/gsd:plan-phase 1
/gsd:execute-phase 1

# 5. Or run autonomously
/gsd:autopilot --unattended
```

---

## Phase 1: Understand Your Codebase

Before planning improvements, GSD needs to understand what exists. Two commands help with this:

### Option A: Deep Codebase Mapping (Recommended)

```bash
/gsd:map-codebase
```

Spawns 4 parallel agents that analyze different aspects of your codebase:

| Agent | Focus | Output |
|-------|-------|--------|
| Tech | Stack, dependencies, config | `STACK.md`, `INTEGRATIONS.md` |
| Architecture | Patterns, layers, data flow | `ARCHITECTURE.md`, `STRUCTURE.md` |
| Quality | Code style, naming, patterns | `CONVENTIONS.md`, `TESTING.md` |
| Concerns | Tech debt, bugs, fragile areas | `CONCERNS.md` |

**Creates:** `.planning/codebase/` with 7 structured documents

**Best for:**
- Unfamiliar codebases
- Before major refactoring
- Complex projects with multiple subsystems

### Option B: Quick Index Scan

```bash
/gsd:analyze-codebase
```

Faster, lighter analysis that creates a file index and convention summary.

**Creates:**
- `.planning/intel/index.json` - File exports and imports
- `.planning/intel/conventions.json` - Detected patterns
- `.planning/intel/summary.md` - Concise context (< 500 tokens)
- `.planning/intel/entities/*.md` - Semantic documentation (optional)

**Best for:**
- Familiar codebases
- Smaller projects
- When you just need the index for navigation

### When to Use Each

| Scenario | Command |
|----------|---------|
| First time seeing this codebase | `/gsd:map-codebase` |
| Adding features to familiar code | `/gsd:analyze-codebase` |
| Major refactoring planned | `/gsd:map-codebase` |
| Quick bug fix cycle | Skip both, go straight to `/gsd:new-project` |

---

## Phase 2: Define Your Improvement Goals

```bash
/gsd:new-project
```

GSD's questioning phase helps you articulate what you want to improve. With existing codebases, focus on:

### Types of Improvements

**1. Feature Additions**
- "Add user authentication"
- "Implement dark mode"
- "Add export to CSV functionality"

**2. Technical Debt**
- "Refactor the payment module"
- "Replace deprecated dependencies"
- "Improve test coverage"

**3. Performance**
- "Optimize database queries"
- "Add caching layer"
- "Reduce bundle size"

**4. Modernization**
- "Migrate from JavaScript to TypeScript"
- "Upgrade React from class components to hooks"
- "Replace REST with GraphQL"

### The Questioning Phase

GSD will ask clarifying questions to understand:

1. **What exists:** "I see you have a React frontend with Express backend..."
2. **What you want:** "You want to add authentication - OAuth, JWT, or session-based?"
3. **Constraints:** "Should this be backwards compatible with existing users?"
4. **Scope:** "Is this a complete auth system or just login/logout?"

**Tip:** The codebase map (from Phase 1) gives Claude context to ask better questions.

### Artifacts Created

After questioning, GSD creates:

```
.planning/
├── PROJECT.md       # Vision, requirements, constraints
├── REQUIREMENTS.md  # Detailed requirements with REQ-IDs
├── ROADMAP.md       # Phase breakdown with success criteria
├── STATE.md         # Living memory (updated as you work)
└── config.json      # Workflow settings
```

---

## Phase 3: Plan Improvements

For each phase in your roadmap:

```bash
/gsd:plan-phase 1
```

### Optional: Discuss First

If you're uncertain about the approach:

```bash
/gsd:discuss-phase 1
```

This gathers context and creates a `CONTEXT.md` before planning.

### Discovery Levels

GSD has 3 research depths for planning:

| Level | When to Use | Example |
|-------|-------------|---------|
| Quick | Known libraries, simple changes | "Add lodash for utilities" |
| Standard | Comparing options | "Choose between Redux and Zustand" |
| Deep | Architectural decisions | "Design the new auth system" |

### Plan Structure

Plans are created in `.planning/phases/{phase-name}/`:

```
01-authentication/
├── 01-PLAN.md      # User model and database schema
├── 02-PLAN.md      # Auth endpoints and middleware
├── 03-PLAN.md      # Login/logout UI components
└── 04-PLAN.md      # Session management and tokens
```

Each plan has:
- 2-3 focused tasks (keeps context tight)
- Wave number (for parallel execution)
- Success criteria (verifiable outcomes)

---

## Phase 4: Execute Improvements

```bash
/gsd:execute-phase 1
```

### What Happens

1. **Wave-based execution:** Wave 1 plans run in parallel, Wave 2 waits for Wave 1
2. **Atomic commits:** Each task gets its own commit
3. **Deviation handling:** Auto-fixes bugs, asks about architectural changes
4. **Summary creation:** Each plan produces a `SUMMARY.md`

### Execution Rules for Existing Code

GSD follows these principles when modifying existing codebases:

**Match existing patterns:**
- Use the same naming conventions
- Follow established file organization
- Respect existing error handling patterns

**Minimal changes:**
- Only modify what's necessary
- Don't refactor unrelated code
- Preserve backwards compatibility unless told otherwise

**Test preservation:**
- Don't break existing tests
- Add new tests for new code
- Run the full test suite

### Monitoring Progress

```bash
/gsd:progress
```

Shows:
- Visual progress bar
- Recent work completed
- Current position
- What's next

---

## Phase 5: Verify Improvements

```bash
/gsd:verify-work 1
```

GSD's verifier checks that:
- Success criteria from plans were met
- Code actually exists (not just claimed)
- Tests pass
- No regressions introduced

### Gap Handling

If verification finds gaps:

```bash
/gsd:plan-phase 1 --gaps
```

Creates additional plans to address what's missing.

---

## Autonomous Execution

For larger improvement projects, let GSD run autonomously.

### Level 1: Internal Autopilot

```bash
/gsd:autopilot --unattended
```

- Single Claude session orchestrates everything
- Best for 3-5 phases
- Subagents get fresh context

### Level 2: Ralph Wiggum Loop

```bash
./scripts/ralph-gsd.sh 100 --unattended
```

- Bash loop spawns fresh Claude per iteration
- Best for 10+ phases
- Survives context exhaustion
- Progress accumulates in `STATE.md` and `LEARNINGS.md`

### Level 3: Multi-Agent (with Gas Town)

```bash
/gsd:new-project
# Select "Hand off to Mayor" when prompted
gt mayor attach
```

- Multiple agents work in parallel
- Mayor coordinates, Polecats execute
- Best for parallelizable work streams

---

## Common Improvement Scenarios

### Scenario 1: Add a New Feature

```bash
# 1. Quick codebase scan
/gsd:analyze-codebase

# 2. Plan the feature
/gsd:new-project
# Describe: "Add user profile editing with avatar upload"

# 3. Execute
/gsd:autopilot --unattended
```

### Scenario 2: Refactor a Module

```bash
# 1. Deep analysis of the module
/gsd:map-codebase api

# 2. Plan refactoring phases
/gsd:new-project
# Describe: "Refactor the API layer to use repository pattern"

# 3. Execute incrementally
/gsd:plan-phase 1
/gsd:execute-phase 1
/gsd:verify-work 1
# Repeat for each phase
```

### Scenario 3: Fix Technical Debt

```bash
# 1. Map codebase to find debt
/gsd:map-codebase
# Review .planning/codebase/CONCERNS.md

# 2. Create debt-focused project
/gsd:new-project
# Describe priorities from CONCERNS.md

# 3. Execute with verification
/gsd:autopilot --unattended
```

### Scenario 4: Migrate Technology

```bash
# 1. Full codebase analysis
/gsd:map-codebase

# 2. Plan migration phases
/gsd:new-project
# Describe: "Migrate from JavaScript to TypeScript incrementally"

# 3. Execute phase by phase (migrations need careful verification)
/gsd:plan-phase 1
/gsd:execute-phase 1
/gsd:verify-work 1
```

---

## Configuration for Existing Projects

### Workflow Settings

Edit `.planning/config.json`:

```json
{
  "mode": "yolo",           // "yolo" for solo dev, "interactive" for checkpoints
  "depth": "standard",      // "quick", "standard", or "comprehensive"
  "parallelization": true,  // Run wave 1 plans in parallel
  "commit_docs": true,      // Commit .planning/ to git
  "model_profile": "balanced",  // "quality", "balanced", or "budget"
  "workflow": {
    "research": true,       // Research before planning
    "plan_check": true,     // Verify plans before execution
    "verifier": true        // Verify after execution
  }
}
```

### Model Profiles

| Profile | Best For | Cost |
|---------|----------|------|
| quality | Complex refactoring, architectural changes | Higher |
| balanced | Most improvements | Medium |
| budget | Simple additions, bug fixes | Lower |

```bash
/gsd:set-profile balanced
```

---

## The Learnings System

GSD accumulates wisdom across iterations in `.planning/LEARNINGS.md`:

```markdown
## What Works
- Running `npm run typecheck` before committing
- Checking for existing implementations before adding new ones

## What Doesn't Work
- Assuming tests will catch everything
- Modifying too many files in one commit

## Codebase Patterns
- Auth tokens in `src/lib/auth/tokens.ts`
- API routes follow `src/app/api/{resource}/route.ts`
```

Each execution reads learnings first, preventing repeated mistakes.

---

## Troubleshooting

### "GSD keeps breaking existing functionality"

1. Ensure you ran `/gsd:map-codebase` first
2. Check that `CONVENTIONS.md` was generated
3. Add explicit constraints in PROJECT.md: "Must maintain backwards compatibility"

### "Plans don't match our codebase structure"

1. Refresh the codebase map: `/gsd:map-codebase` (choose "Refresh")
2. Check `.planning/codebase/STRUCTURE.md` is accurate
3. Edit STRUCTURE.md manually if needed before planning

### "Autopilot keeps getting stuck"

1. Check `.planning/STATE.md` for blockers
2. Review recent `SUMMARY.md` files for failed steps
3. Add specific learnings to `LEARNINGS.md`
4. Consider switching from `--unattended` to interactive mode

### "Tests fail after execution"

1. Run `/gsd:verify-work` to identify gaps
2. Use `/gsd:plan-phase --gaps` to create fix plans
3. Add "run tests before commit" to workflow config

---

## Best Practices

1. **Map before modify:** Always run codebase analysis before major changes

2. **Start small:** Begin with one improvement goal, not a complete rewrite

3. **Verify incrementally:** Run `/gsd:verify-work` after each phase, not just at the end

4. **Commit the planning docs:** Keep `.planning/` in version control for context

5. **Review CONCERNS.md:** The codebase mapper finds issues you might miss

6. **Use learnings:** Update `LEARNINGS.md` with project-specific patterns

7. **Fresh context matters:** Use `/clear` between major phases to reset context

---

## Command Reference

| Command | Purpose |
|---------|---------|
| `/gsd:map-codebase` | Deep parallel analysis of existing code |
| `/gsd:analyze-codebase` | Quick index and convention scan |
| `/gsd:new-project` | Initialize project with improvement goals |
| `/gsd:progress` | Check status and get next action |
| `/gsd:discuss-phase N` | Gather context before planning |
| `/gsd:plan-phase N` | Create execution plans for a phase |
| `/gsd:execute-phase N` | Execute all plans in a phase |
| `/gsd:verify-work N` | Verify phase completion |
| `/gsd:autopilot` | Autonomous execution mode |
| `/gsd:settings` | Configure workflow options |
| `/gsd:help` | Full command reference |

---

## Next Steps

1. Run `/gsd:map-codebase` on your existing project
2. Review the generated documents in `.planning/codebase/`
3. Run `/gsd:new-project` and describe your improvement goals
4. Use `/gsd:progress` to navigate the workflow

GSD transforms "I need to improve this codebase" into a systematic, verifiable process with atomic commits, clear progress tracking, and accumulated learnings.
