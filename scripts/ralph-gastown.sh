#!/bin/bash
#
# ralph-gastown.sh - True Ralph Wiggum loop for GSD + Gastown
#
# This script implements the Ralph Wiggum pattern for multi-agent execution:
# - Each iteration gets fresh Mayor context
# - Progress accumulates in files (LEARNINGS.md, STATE.md)
# - Polecats contribute learnings, Mayor compiles
# - Convoy status tracks multi-agent progress
#
# Usage:
#   ./ralph-gastown.sh [max-iterations] [--unattended]
#
# Examples:
#   ./ralph-gastown.sh              # Default 50 iterations
#   ./ralph-gastown.sh 100          # 100 iterations max
#   ./ralph-gastown.sh 50 --unattended  # Auto-approve UAT prompts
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
SLEEP_BETWEEN=30  # Longer sleep for multi-agent coordination

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  RALPH GASTOWN LOOP - Multi-Agent Autopilot                  ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  Max iterations: $MAX_ITERATIONS"
echo "║  Unattended: $([ -n "$UNATTENDED_FLAG" ] && echo "Yes" || echo "No")"
echo "║  Sleep between: ${SLEEP_BETWEEN}s"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verify GSD project exists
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

# Main loop
while [ $ITERATION -lt $MAX_ITERATIONS ]; do
  ITERATION=$((ITERATION + 1))

  echo ""
  echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
  echo -e "${BLUE}  Ralph-Gastown Iteration $ITERATION of $MAX_ITERATIONS${NC}"
  echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
  echo ""

  # Record iteration start
  START_TIME=$(date +%s)

  # Check Mayor health, restart if needed
  MAYOR_STATUS=$(gt mayor status 2>/dev/null || echo "not running")
  if echo "$MAYOR_STATUS" | grep -q "not running"; then
    echo -e "${YELLOW}Starting Mayor session...${NC}"
    gt mayor start
    sleep 5
  fi

  # Feed iteration to Mayor
  echo -e "${YELLOW}Nudging Mayor to progress...${NC}"
  if [ -n "$UNATTENDED_FLAG" ]; then
    # Unattended mode: run single iteration of autopilot
    gt nudge mayor "/gsd:autopilot --max-iterations=1 --unattended" 2>&1 || true
  else
    # Interactive mode: just check progress
    gt nudge mayor "/gsd:progress" 2>&1 || true
  fi

  # Wait for convoy progress
  echo -e "${YELLOW}Waiting ${SLEEP_BETWEEN}s for convoy progress...${NC}"
  sleep $SLEEP_BETWEEN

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

  # Check convoy status
  CONVOY_STATUS=$(gt convoy list --json 2>/dev/null | jq -r '.convoys[0].status' 2>/dev/null || echo "unknown")
  if [ "$CONVOY_STATUS" = "blocked" ]; then
    echo ""
    echo -e "${RED}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  CONVOY BLOCKED - Human intervention needed                  ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Run: gt convoy show"
    exit 1
  fi

  # Check for BLOCKED sentinel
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
    echo "  3. Run ./ralph-gastown.sh again"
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

  # Show convoy status
  if command -v gt &> /dev/null; then
    POLECAT_COUNT=$(gt polecat list 2>/dev/null | grep -c "polecat" || echo "0")
    echo -e "${BLUE}Active polecats: $POLECAT_COUNT${NC}"
  fi

  # Show learnings count
  if [ -f .planning/LEARNINGS.md ]; then
    LEARNING_COUNT=$(grep -c "^- " .planning/LEARNINGS.md 2>/dev/null || echo "0")
    echo -e "${BLUE}Accumulated learnings: $LEARNING_COUNT entries${NC}"
  fi

  echo ""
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
echo "  1. Run again with higher limit: ./ralph-gastown.sh 100"
echo "  2. Check .planning/STATE.md for current position"
echo "  3. Check .planning/LEARNINGS.md for patterns"
echo "  4. Run gt convoy list to see multi-agent status"
exit 0
