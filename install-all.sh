#!/bin/bash
#
# install-all.sh - Install GSD + Gas Town + Ralph Wiggum
#
# Usage:
#   # Clone and install globally
#   curl -fsSL https://raw.githubusercontent.com/SolidKitsune916/GetGasDone/main/install-all.sh | bash
#
#   # Or after cloning:
#   ./install-all.sh [--local]
#
# Options:
#   --local    Install GSD to current project only (not globally)
#   --no-gt    Skip Gas Town installation
#   --help     Show this help
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
DIM='\033[2m'
NC='\033[0m'

# Parse args
INSTALL_LOCAL=false
SKIP_GT=false
SHOW_HELP=false

for arg in "$@"; do
  case $arg in
    --local|-l) INSTALL_LOCAL=true ;;
    --no-gt) SKIP_GT=true ;;
    --help|-h) SHOW_HELP=true ;;
  esac
done

if $SHOW_HELP; then
  echo "Usage: ./install-all.sh [options]"
  echo ""
  echo "Options:"
  echo "  --local, -l   Install GSD to current project only"
  echo "  --no-gt       Skip Gas Town (Go binary) installation"
  echo "  --help, -h    Show this help"
  echo ""
  echo "Components installed:"
  echo "  1. GSD (Claude Code commands) -> ~/.claude/ or ./.claude/"
  echo "  2. Gas Town (Go binary) -> ~/go/bin/gt"
  echo "  3. Ralph Wiggum scripts -> Copied to current directory"
  exit 0
fi

echo -e "${CYAN}"
cat << 'BANNER'
   ██████╗ ███████╗██████╗
  ██╔════╝ ██╔════╝██╔══██╗   + Gas Town
  ██║  ███╗███████╗██║  ██║   + Ralph Wiggum
  ██║   ██║╚════██║██║  ██║
  ╚██████╔╝███████║██████╔╝   Full Stack Install
   ╚═════╝ ╚══════╝╚═════╝
BANNER
echo -e "${NC}"

# Determine script location (works whether run from repo or piped from curl)
if [ -f "./bin/install.js" ]; then
  REPO_DIR="$(pwd)"
elif [ -f "$(dirname "$0")/bin/install.js" ]; then
  REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
else
  # Clone the repo if not present
  echo -e "${YELLOW}Cloning GetGasDone...${NC}"
  TEMP_DIR=$(mktemp -d)
  git clone --depth 1 https://github.com/SolidKitsune916/GetGasDone.git "$TEMP_DIR"
  REPO_DIR="$TEMP_DIR"
fi

echo -e "${BLUE}Installing from: ${DIM}$REPO_DIR${NC}"
echo ""

# ============================================
# Step 1: Install GSD (Claude Code commands)
# ============================================
echo -e "${CYAN}━━━ Step 1: Installing GSD (Claude Code commands) ━━━${NC}"
echo ""

cd "$REPO_DIR"

# Check Node.js
if ! command -v node &> /dev/null; then
  echo -e "${RED}Error: Node.js is required but not installed${NC}"
  echo "Install from: https://nodejs.org/"
  exit 1
fi

# Install npm dependencies and build hooks
echo -e "${YELLOW}Building hooks...${NC}"
npm install --silent 2>/dev/null || npm install
npm run build:hooks

# Install GSD
if $INSTALL_LOCAL; then
  echo -e "${YELLOW}Installing GSD locally to ./.claude/${NC}"
  node bin/install.js --local
else
  echo -e "${YELLOW}Installing GSD globally to ~/.claude/${NC}"
  node bin/install.js --global
fi

echo -e "${GREEN}✓ GSD installed${NC}"
echo ""

# ============================================
# Step 2: Install Gas Town (Go binary)
# ============================================
if ! $SKIP_GT; then
  echo -e "${CYAN}━━━ Step 2: Installing Gas Town (Go binary) ━━━${NC}"
  echo ""

  # Check Go
  if ! command -v go &> /dev/null; then
    echo -e "${YELLOW}Go not installed - skipping Gas Town${NC}"
    echo "Install Go from: https://go.dev/dl/"
    echo "Then run: go install ./cmd/gt"
    SKIP_GT=true
  else
    GO_VERSION=$(go version | grep -oE 'go[0-9]+\.[0-9]+' | head -1)
    echo -e "${DIM}Found: $GO_VERSION${NC}"

    # Build and install gt binary
    echo -e "${YELLOW}Building Gas Town...${NC}"
    cd "$REPO_DIR"
    go install ./cmd/gt

    # Verify installation
    if command -v gt &> /dev/null; then
      echo -e "${GREEN}✓ Gas Town installed: $(which gt)${NC}"
    else
      echo -e "${YELLOW}⚠ gt installed but not in PATH${NC}"
      echo "Add to your shell config: export PATH=\"\$PATH:\$HOME/go/bin\""
    fi
  fi
  echo ""
fi

# ============================================
# Step 3: Copy Ralph Wiggum scripts
# ============================================
echo -e "${CYAN}━━━ Step 3: Ralph Wiggum scripts ━━━${NC}"
echo ""

# Go back to original directory if we were invoked from there
ORIGINAL_DIR="${ORIGINAL_PWD:-$(pwd)}"
if [ "$REPO_DIR" != "$ORIGINAL_DIR" ] && [ -d "$ORIGINAL_DIR" ]; then
  cd "$ORIGINAL_DIR"
fi

# Copy scripts if not already in repo
if [ ! -f "./ralph-gsd.sh" ] && [ -f "$REPO_DIR/scripts/ralph-gsd.sh" ]; then
  cp "$REPO_DIR/scripts/ralph-gsd.sh" ./
  chmod +x ./ralph-gsd.sh
  echo -e "${GREEN}✓ Copied ralph-gsd.sh${NC}"
fi

if [ ! -f "./ralph-gastown.sh" ] && [ -f "$REPO_DIR/scripts/ralph-gastown.sh" ]; then
  cp "$REPO_DIR/scripts/ralph-gastown.sh" ./
  chmod +x ./ralph-gastown.sh
  echo -e "${GREEN}✓ Copied ralph-gastown.sh${NC}"
fi

echo ""

# ============================================
# Summary
# ============================================
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  Installation Complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  ${CYAN}GSD Commands:${NC}     /gsd:help"
if ! $SKIP_GT; then
  echo -e "  ${CYAN}Gas Town:${NC}         gt --help"
fi
echo -e "  ${CYAN}Ralph Wiggum:${NC}     ./ralph-gsd.sh --help"
echo ""
echo -e "${YELLOW}Quick Start:${NC}"
echo ""
echo "  # Start a new project"
echo "  /gsd:new-project"
echo ""
echo "  # Run autonomously"
echo "  /gsd:autopilot --unattended"
echo ""
echo "  # Or use Ralph Wiggum loop (10+ phases)"
echo "  ./ralph-gsd.sh 100 --unattended"
echo ""

# Cleanup temp dir if we cloned
if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
  rm -rf "$TEMP_DIR"
fi
