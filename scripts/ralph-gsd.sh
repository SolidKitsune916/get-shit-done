#!/bin/bash
#
# ralph-gsd.sh - True Ralph Wiggum loop for GSD
#
# This script implements the Ralph Wiggum pattern:
# - Each iteration gets completely fresh Claude context
# - Progress accumulates in files (LEARNINGS.md, STATE.md)
# - Failures get thrown away, fresh context continues
#
# Usage:
#   ./ralph-gsd.sh [max-iterations] [--unattended]
#
# Examples:
#   ./ralph-gsd.sh              # Default 50 iterations
#   ./ralph-gsd.sh 100          # 100 iterations max
#   ./ralph-gsd.sh 50 --unattended  # Auto-approve UAT prompts
#

set -e

# Configuration
MAX_ITERATIONS="${1:-50}"
UNATTENDED_FLAG=""
if [[ "$2" == "--unattended" ]] || [[ "$1" == "--unattended" ]]; then
  UNATTENDED_FLAG="--unattended"
  if [[ "$1" == "--unattended" ]]; then
    MAX_ITERATIONS="${2:-50}"
  fi
fi

ITERATION=0
SLEEP_BETWEEN=5  # Seconds between iterations

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  RALPH WIGGUM LOOP - GSD AUTOPILOT                           ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  Max iterations: $MAX_ITERATIONS"
echo "║  Unattended: $([ -n "$UNATTENDED_FLAG" ] && echo "Yes" || echo "No")"
echo "║  Sleep between: ${SLEEP_BETWEEN}s"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verify we're in a GSD project
if [ ! -f .planning/STATE.md ]; then
  echo -e "${RED}Error: No GSD project found (.planning/STATE.md missing)${NC}"
  echo "Run /gsd:new-project first to initialize."
  exit 1
fi

if [ ! -f .planning/ROADMAP.md ]; then
  echo -e "${RED}Error: No ROADMAP.md found${NC}"
  echo "Run /gsd:new-milestone to create a roadmap."
  exit 1
fi

# Check if PROMPT.md exists, generate if not
if [ ! -f .planning/PROMPT.md ]; then
  echo -e "${YELLOW}Generating .planning/PROMPT.md...${NC}"
  cat > .planning/PROMPT.md << 'PROMPT_EOF'
# GSD Autopilot Iteration

You are resuming GSD autopilot. This is a Ralph Wiggum-style loop where each iteration gets fresh context.

## Your First Actions (Do These NOW)

1. **Read learnings** - Accumulated wisdom from previous iterations:
   ```bash
   cat .planning/LEARNINGS.md
   ```
   APPLY these learnings. They prevent repeating mistakes.

2. **Read current state** - Where we are in the project:
   ```bash
   cat .planning/STATE.md
   ```

3. **Read roadmap** - What needs to be done:
   ```bash
   cat .planning/ROADMAP.md
   ```

## Determine Your Action

Based on STATE.md, determine what action is needed:

| Current State | Action |
|---------------|--------|
| No plans exist for current phase | Run `/gsd:plan-phase` |
| Plans exist, not all executed | Run `/gsd:execute-phase` |
| All plans executed, no verification | Spawn verifier |
| Phase complete, more phases remain | Transition to next phase |
| All phases complete | Output `<promise>COMPLETE</promise>` |

## Execute ONE Action

Do ONE thing per iteration. This keeps context tight and failures isolated.

**Important:**
- Follow learnings from LEARNINGS.md
- Update LEARNINGS.md if you discover new patterns
- Update STATE.md with new position
- Commit if code changed
- Exit when action completes (bash loop restarts you)

## Stop Conditions

**Success:** Output `<promise>COMPLETE</promise>` when milestone is done.
**Blocked:** Output `<promise>BLOCKED</promise>` and add `BLOCKED: reason` to STATE.md if stuck.

## Remember

- Each iteration gets fresh context (this is intentional)
- LEARNINGS.md is your memory across iterations
- STATE.md tells you where you are
- Do ONE thing, do it well, exit
PROMPT_EOF
fi

# Main loop
while [ $ITERATION -lt $MAX_ITERATIONS ]; do
  ITERATION=$((ITERATION + 1))

  echo ""
  echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
  echo -e "${BLUE}  Ralph Iteration $ITERATION of $MAX_ITERATIONS${NC}"
  echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
  echo ""

  # Record iteration start
  START_TIME=$(date +%s)

  # Feed prompt to fresh Claude instance
  # Using --dangerously-skip-permissions for true autonomy
  echo -e "${YELLOW}Starting fresh Claude instance...${NC}"

  if [ -n "$UNATTENDED_FLAG" ]; then
    # Unattended mode: use /gsd:autopilot with unattended flag
    echo "/gsd:autopilot --max-iterations=1 --unattended" | claude --dangerously-skip-permissions 2>&1 || true
  else
    # Interactive mode: just feed the prompt
    cat .planning/PROMPT.md | claude --dangerously-skip-permissions 2>&1 || true
  fi

  # Record iteration end
  END_TIME=$(date +%s)
  DURATION=$((END_TIME - START_TIME))

  echo ""
  echo -e "${YELLOW}Iteration $ITERATION completed in ${DURATION}s${NC}"

  # Check for completion markers
  if grep -q "<promise>COMPLETE</promise>" .planning/STATE.md 2>/dev/null; then
    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  MILESTONE COMPLETE!                                         ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Completed in $ITERATION iterations."
    echo ""
    echo "Next steps:"
    echo "  /gsd:complete-milestone — Archive and tag release"
    echo "  /gsd:new-milestone — Start next milestone"
    exit 0
  fi

  if grep -q "Result: Milestone complete" .planning/STATE.md 2>/dev/null; then
    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  MILESTONE COMPLETE!                                         ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Completed in $ITERATION iterations."
    exit 0
  fi

  # Check for blocked state
  if grep -q "^BLOCKED:" .planning/STATE.md 2>/dev/null; then
    BLOCK_REASON=$(grep "^BLOCKED:" .planning/STATE.md | head -1 | cut -d: -f2-)
    echo ""
    echo -e "${RED}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  BLOCKED - Human intervention needed                         ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Reason: $BLOCK_REASON"
    echo ""
    echo "To resume:"
    echo "  1. Fix the blocking issue"
    echo "  2. Remove 'BLOCKED:' line from .planning/STATE.md"
    echo "  3. Run ./ralph-gsd.sh again"
    exit 1
  fi

  if grep -q "<promise>BLOCKED</promise>" .planning/STATE.md 2>/dev/null; then
    echo ""
    echo -e "${RED}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  BLOCKED - Human intervention needed                         ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Check .planning/STATE.md for details."
    exit 1
  fi

  # Show current progress
  if [ -f .planning/STATE.md ]; then
    CURRENT_PHASE=$(grep "^Phase:" .planning/STATE.md | head -1 || echo "Unknown")
    echo -e "${BLUE}Current position: $CURRENT_PHASE${NC}"
  fi

  # Show learnings count
  if [ -f .planning/LEARNINGS.md ]; then
    LEARNING_COUNT=$(grep -c "^- " .planning/LEARNINGS.md 2>/dev/null || echo "0")
    echo -e "${BLUE}Accumulated learnings: $LEARNING_COUNT entries${NC}"
  fi

  # Sleep before next iteration
  echo ""
  echo -e "${YELLOW}Sleeping ${SLEEP_BETWEEN}s before next iteration...${NC}"
  sleep $SLEEP_BETWEEN
done

# Max iterations reached
echo ""
echo -e "${YELLOW}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║  MAX ITERATIONS REACHED                                      ║${NC}"
echo -e "${YELLOW}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Completed $ITERATION iterations without finishing milestone."
echo ""
echo "Options:"
echo "  1. Run again with higher limit: ./ralph-gsd.sh 100"
echo "  2. Check .planning/STATE.md for current position"
echo "  3. Check .planning/LEARNINGS.md for patterns"
echo "  4. Run /gsd:progress to see detailed status"
exit 0
