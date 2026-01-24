<purpose>

Hand off GSD planning artifacts (PROJECT.md, REQUIREMENTS.md, ROADMAP.md, research) to Gas Town's Mayor for multi-agent orchestration.

This workflow runs after roadmap creation in `/gsd:new-project` or `/gsd:new-milestone`. It packages all planning documents and hands them off to The Mayor, who can then orchestrate execution using Gas Town's multi-agent system.

**Modes:**
- **interactive** (default): Package artifacts, user starts Mayor manually
- **autopilot**: Package artifacts, auto-start Mayor session in background

</purpose>

<required_reading>

**Read these files NOW:**

1. `.planning/PROJECT.md`
2. `.planning/REQUIREMENTS.md`
3. `.planning/ROADMAP.md`
4. `.planning/STATE.md`
5. `.planning/research/SUMMARY.md` (if exists)

</required_reading>

<process>

<step name="determine_mode">

Determine handoff mode from calling workflow context:

**Mode detection:**
- If calling workflow specifies "mode=autopilot" → autopilot mode
- If calling workflow specifies "mode=interactive" → interactive mode  
- Default (if not specified) → interactive mode

**Mode options:**
- **interactive**: Package artifacts, user starts Mayor manually with `gt mayor attach`
- **autopilot**: Package artifacts, auto-start Mayor session with `gt mayor start`

**Note:** The calling workflow (new-project.md or new-milestone.md) indicates the mode based on user's prompt selection. Check the workflow invocation context to determine which mode to use.

</step>

<step name="check_gastown_available">

Check if Gas Town is installed and available:

```bash
# Check multiple locations (PATH, common Go bin locations)
if command -v gt > /dev/null 2>&1 || [ -f "$HOME/go/bin/gt" ] || [ -f "/usr/local/go/bin/gt" ]; then
  echo "available"
else
  echo "not_available"
fi
```

**If not available:**
- Skip handoff silently (Gas Town integration is optional)
- Return to calling workflow
- No error or warning — just skip

**If available:** Continue to next step.

</step>

<step name="detect_rig">

Determine if current project is a Gas Town rig:

```bash
# Check if we're in a Gas Town rig directory
# Gas Town rigs typically have .gt/ or are in ~/gt/rigs/
if [ -d ".gt" ] || [ -d "../.gt" ] || echo "$PWD" | grep -q "gt/rigs/"; then
  echo "in_rig"
else
  echo "not_in_rig"
fi
```

**If not in rig:**
- Note: Handoff can still work without a rig (Mayor can read files directly)
- Continue to next step (rig creation is optional)

**If in rig:** Continue to next step.

</step>

<step name="package_planning_artifacts">

Create a handoff document that summarizes all planning artifacts for The Mayor.

**Read all planning files:**

```bash
cat .planning/PROJECT.md
cat .planning/REQUIREMENTS.md
cat .planning/ROADMAP.md
cat .planning/STATE.md
[ -f .planning/research/SUMMARY.md ] && cat .planning/research/SUMMARY.md
```

**Extract key information:**

From PROJECT.md:
- Project name
- Core value
- What this is (description)
- Current milestone (if applicable)

From REQUIREMENTS.md:
- Total requirement count
- Categories
- Key requirements with REQ-IDs

From ROADMAP.md:
- Phase count
- Phase range (first to last)
- Each phase: number, name, goal, requirements, success criteria

From research/SUMMARY.md (if exists):
- Stack recommendations
- Architecture patterns
- Pitfalls to avoid

**Create handoff document:**

Write to `.planning/GASTOWN-HANDOFF.md`:

```markdown
# Gas Town Handoff: [Project Name / Milestone Name]

**Created:** [date]
**Source:** GSD Roadmap Creation
**Status:** Ready for Mayor orchestration

## Project Overview

[Extract from PROJECT.md:]
- **Core Value:** [one sentence]
- **What This Is:** [2-3 sentences]
- **Current Milestone:** [if applicable]

## Requirements Summary

**Total Requirements:** [count]
**Categories:** [list categories]

[Extract key requirements from REQUIREMENTS.md - show REQ-IDs and descriptions]

## Roadmap Structure

**Phases:** [N]
**Phase Range:** [first] - [last]

### Phase Breakdown

[For each phase in ROADMAP.md:]

**Phase [N]: [Name]**
- **Goal:** [goal]
- **Requirements:** [REQ-IDs]
- **Success Criteria:**
  1. [criterion]
  2. [criterion]
  3. [criterion]

## Research Insights

[If research exists, extract key findings from SUMMARY.md:]
- **Stack Recommendations:** [key points]
- **Architecture Patterns:** [key points]
- **Pitfalls to Avoid:** [key points]

## Execution Context

**Project Root:** `[PWD]`
**Git Repo:** `[git remote get-url origin 2>/dev/null || echo "local"]`
**Planning Files Location:** `.planning/`

## Next Steps

The Mayor should:
1. Review all planning artifacts in `.planning/`
2. Create beads for each phase (or plan, depending on granularity)
3. Create convoy for milestone execution
4. Orchestrate agent execution via Gas Town

## Files Reference

- **PROJECT.md:** `.planning/PROJECT.md` (full project context)
- **REQUIREMENTS.md:** `.planning/REQUIREMENTS.md` (all requirements with REQ-IDs)
- **ROADMAP.md:** `.planning/ROADMAP.md` (phase structure and mappings)
- **Research:** `.planning/research/` (if exists)
- **State:** `.planning/STATE.md` (current position)

---

*This handoff was automatically generated by GSD after roadmap creation.*
```

</step>

<step name="create_beads_for_phases">

Create Gas Town beads for each phase in the roadmap (optional, if bead formula exists).

**Read ROADMAP.md to extract phases:**

```bash
# Extract phase numbers and names
grep -E "^### Phase [0-9]" .planning/ROADMAP.md | head -20
```

**Check if phase formula exists:**

```bash
[ -f .beads/formulas/phase.formula.toml ] && echo "exists" || echo "missing"
```

**If formula exists, create beads for each phase:**

```bash
# For each phase, create a bead
# Example for Phase 1:
bd mol pour phase \
  --var phase=1 \
  --var name="[Phase Name]" \
  --var goal="[Phase Goal]" \
  --var requirements="[REQ-IDs]"
```

**If formula doesn't exist:**
- Skip bead creation (not required for handoff)
- Note: Mayor can create beads manually if needed

**Collect bead IDs** for convoy creation (if beads were created).

</step>

<step name="create_convoy">

Create a Gas Town convoy with all phase beads (or without beads if skipped):

**Determine gt command path:**

```bash
# Find gt command (check PATH first, then common locations)
GT_CMD=$(command -v gt 2>/dev/null || [ -f "$HOME/go/bin/gt" ] && echo "$HOME/go/bin/gt" || [ -f "/usr/local/go/bin/gt" ] && echo "/usr/local/go/bin/gt" || echo "")
```

**If beads were created:**

```bash
# Get all bead IDs created in previous step
BEAD_IDS=$(bd mol list 2>/dev/null | grep "gsd-phase\|phase-" | awk '{print $1}' | tr '\n' ' ')

# Create convoy using found gt path
"$GT_CMD" convoy create "[Project/Milestone Name] Roadmap" $BEAD_IDS --notify --human
```

**If bead creation skipped:**

```bash
# Create convoy without beads (can add later)
"$GT_CMD" convoy create "[Project/Milestone Name] Roadmap" --notify --human
```

**Note convoy ID** for reference.

</step>

<step name="notify_mayor">

Send handoff document to The Mayor.

**Determine gt command path:**

```bash
GT_CMD=$(command -v gt 2>/dev/null || [ -f "$HOME/go/bin/gt" ] && echo "$HOME/go/bin/gt" || [ -f "/usr/local/go/bin/gt" ] && echo "/usr/local/go/bin/gt" || echo "")
```

**If mode=interactive:**

Send notification mail to Mayor:

```bash
# Option A: Via Gas Town mail (preferred)
"$GT_CMD" mail send mayor/ -s "GSD Handoff: [Project/Milestone Name]" -m "$(cat .planning/GASTOWN-HANDOFF.md)"

# Option B: Create handoff file in Mayor's workspace (fallback)
MAYOR_WORKSPACE="$HOME/gt/mayor"
mkdir -p "$MAYOR_WORKSPACE" 2>/dev/null
cp .planning/GASTOWN-HANDOFF.md "$MAYOR_WORKSPACE/GSD-HANDOFF-$(date +%Y%m%d).md" 2>/dev/null || true
```

**If mode=autopilot:**

Send handoff as a TASK (not just notification) and start Mayor:

```bash
# Send as task mail with notify flag
"$GT_CMD" mail send mayor/ \
  -s "GSD Handoff: [Project/Milestone Name]" \
  -m "$(cat .planning/GASTOWN-HANDOFF.md)" \
  --type task \
  --notify

# Start Mayor session in background (detached tmux)
"$GT_CMD" mayor start

# Verify Mayor is running
"$GT_CMD" mayor status
```

**Use Option A for interactive mode if available, fallback to Option B.**

</step>

<step name="present_completion">

Present handoff completion based on mode:

**If mode=interactive:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 GSD ► GAS TOWN HANDOFF COMPLETE ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Planning artifacts handed off to Gas Town:**

✓ Handoff document: `.planning/GASTOWN-HANDOFF.md`
✓ Convoy created: "[Project/Milestone Name] Roadmap"
✓ Mayor notified

───────────────────────────────────────────────────────────────

## ▶ Next Up

**Start Mayor Session** — Orchestrate execution via Gas Town

`gt mayor attach`

The Mayor now has full context:
- PROJECT.md (PRD equivalent)
- REQUIREMENTS.md (all requirements with REQ-IDs)
- ROADMAP.md (phase structure)
- Research summaries (if available)

The Mayor can now:
- Create detailed execution plans
- Spawn agents for each phase
- Track progress via convoy
- Coordinate multi-agent work

───────────────────────────────────────────────────────────────

**Also available:**
- Continue with GSD: `/gsd:plan-phase 1`
- Review handoff: `cat .planning/GASTOWN-HANDOFF.md`
- Check convoy: `gt convoy list`

───────────────────────────────────────────────────────────────
```

**If mode=autopilot:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 GSD ► GAS TOWN HANDOFF COMPLETE (AUTOPILOT) ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Planning artifacts handed off to Gas Town:**

✓ Handoff document: `.planning/GASTOWN-HANDOFF.md`
✓ Convoy created: "[Project/Milestone Name] Roadmap"
✓ Mayor notified with task
✓ Mayor session: RUNNING (background)

The Mayor is now orchestrating execution autonomously.

───────────────────────────────────────────────────────────────

## Monitor Progress

`gt convoy list`      — Track overall progress
`gt agents`           — See active workers
`gt mayor attach`     — Attach to Mayor session (interactive)
`gt mayor status`     — Check Mayor status

───────────────────────────────────────────────────────────────

**To stop autopilot:**

`gt mayor stop`

───────────────────────────────────────────────────────────────

**Also available:**
- Continue with GSD: `/gsd:plan-phase 1`
- Review handoff: `cat .planning/GASTOWN-HANDOFF.md`

───────────────────────────────────────────────────────────────
```

</step>

</process>

<success_criteria>

Handoff is successful when:

- [ ] Mode determined (interactive or autopilot)
- [ ] Gas Town availability checked (gracefully skipped if not available)
- [ ] Handoff document created (`.planning/GASTOWN-HANDOFF.md`)
- [ ] Beads created for phases (if formula exists, optional)
- [ ] Convoy created in Gas Town
- [ ] Mayor notified of handoff (notification or task, depending on mode)
- [ ] If autopilot: Mayor session started (`gt mayor start`)
- [ ] If autopilot: Mayor status verified (`gt mayor status`)
- [ ] User knows next steps (Mayor session or continue with GSD)

**Note:** All steps gracefully skip if Gas Town is not available. Integration is optional.

**Post-Convoy:** When convoy completes, Mayor follows the Convoy Completion Protocol (see `<convoy_completion>` section) to compile learnings and archive convoy state.

</success_criteria>

<convoy_completion>

## Convoy Completion Protocol

This section defines the executable steps Mayor runs after convoy completes. Mayor should run these steps when:
- All Polecats have finished their assigned work (`gt convoy status` shows complete)
- Convoy is marked as done (`gt convoy done`)

### Trigger Detection

Mayor should check for convoy completion:

```bash
# Check convoy status
CONVOY_STATUS=$(gt convoy status 2>/dev/null | grep -E "Status:|Complete:" | head -1)

# Check if all beads are done
BEADS_REMAINING=$(bd list 2>/dev/null | grep -c "pending\|in_progress" || echo "0")

if [ "$BEADS_REMAINING" -eq 0 ]; then
  echo "CONVOY_COMPLETE"
fi
```

### Step 1: Collect Polecat Learnings

Check for learnings written by individual Polecats:

```bash
# Check main learnings file for polecat entries
cat .planning/LEARNINGS.md 2>/dev/null | grep -A10 "Polecat"

# Check for per-polecat learnings files
for f in .planning/LEARNINGS-polecat-*.md; do
  [ -f "$f" ] && cat "$f"
done
```

### Step 2: Create LEARNINGS-convoy.md

If multiple Polecats worked in parallel, compile cross-agent discoveries:

```bash
CONVOY_LEARNINGS=".planning/LEARNINGS-convoy.md"

if [ ! -f "$CONVOY_LEARNINGS" ]; then
  # Create from template
  GSD_TEMPLATES="${HOME}/.claude/get-shit-done/templates"
  if [ -f "${GSD_TEMPLATES}/learnings-convoy.md" ]; then
    cp "${GSD_TEMPLATES}/learnings-convoy.md" "$CONVOY_LEARNINGS"
  else
    # Create minimal structure
    cat > "$CONVOY_LEARNINGS" << 'EOF'
# Convoy Learnings

## Cross-Agent Discoveries

### Coordination Patterns
<!-- What worked for multi-agent execution -->

### Shared Blockers
<!-- Issues that affected multiple agents -->

### Integration Lessons
<!-- How agent outputs connected -->

## Per-Polecat Notes

| Polecat | Outcome | Key Learning | Duration |
|---------|---------|--------------|----------|

## Patterns to Promote
<!-- Move these to main LEARNINGS.md -->
EOF
  fi
fi

echo "Created: $CONVOY_LEARNINGS"
```

Template location: `get-shit-done/templates/learnings-convoy.md`

### Step 3: Promote Patterns to Main LEARNINGS.md

After reviewing convoy learnings:

1. Identify patterns that apply to future phases (not just this convoy)
2. Format for main LEARNINGS.md:

```markdown
### Convoy: Phase N-M (MULTI-AGENT)
- **Cross-Agent Discovery:** {patterns that emerged from parallel work}
- **Integration Lesson:** {how agent outputs connected}
- **Coordination Pattern:** {what worked for multi-agent execution}
```

3. Append to main LEARNINGS.md:

```bash
if [ -f .planning/LEARNINGS.md ]; then
  echo "" >> .planning/LEARNINGS.md
  echo "### Convoy: Phase ${PHASE_RANGE} (MULTI-AGENT)" >> .planning/LEARNINGS.md
  # Add patterns...
fi
```

### Step 4: Archive Convoy Learnings

```bash
PHASE_RANGE="${FIRST_PHASE}-${LAST_PHASE}"
mkdir -p .planning/archive

if [ -f .planning/LEARNINGS-convoy.md ]; then
  mv .planning/LEARNINGS-convoy.md ".planning/archive/LEARNINGS-convoy-${PHASE_RANGE}.md"
  echo "Archived: .planning/archive/LEARNINGS-convoy-${PHASE_RANGE}.md"
fi

# Archive per-polecat learnings
for f in .planning/LEARNINGS-polecat-*.md; do
  [ -f "$f" ] && mv "$f" .planning/archive/
done
```

### Step 5: Update STATE.md

Record convoy completion:

```bash
# Add convoy completion to STATE.md session log
echo "- $(date -u +"%Y-%m-%dT%H:%M:%SZ"): Convoy complete (Phases ${PHASE_RANGE})" >> .planning/STATE.md
```

### Success Criteria for Convoy Completion

- [ ] All Polecats finished (no pending beads)
- [ ] Per-polecat learnings collected
- [ ] LEARNINGS-convoy.md created with cross-agent patterns
- [ ] Valuable patterns promoted to main LEARNINGS.md
- [ ] Convoy learnings archived with phase reference
- [ ] STATE.md updated with convoy completion

</convoy_completion>
