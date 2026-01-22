# GetGasDone Installation Guide

Complete installation guide for GetGasDone - GSD (Get Shit Done) with Gas Town integration for multi-agent orchestration.

## Overview

GetGasDone combines:
- **GSD** - Planning, research, requirements, and roadmap creation
- **Gas Town** - Multi-agent orchestration with persistent work tracking

This guide will walk you through installing both systems and setting up the integration.

---

## Prerequisites

### Required

- **Node.js 18+** - [nodejs.org](https://nodejs.org/)
- **Git 2.25+** - [git-scm.com](https://git-scm.com/)
- **Go 1.23+** - [go.dev/dl](https://go.dev/dl/)
- **Claude Code CLI** - [claude.ai/code](https://claude.ai/code)

### Optional (for full Gas Town features)

- **beads (bd) 0.44.0+** - [github.com/steveyegge/beads](https://github.com/steveyegge/beads)
- **sqlite3** - Usually pre-installed on macOS/Linux
- **tmux 3.0+** - Recommended for full experience
- **Codex CLI** - [developers.openai.com/codex/cli](https://developers.openai.com/codex/cli)

---

## Step 1: Install GSD

### Option A: Install from npm (Recommended)

```bash
# Install globally
npm install -g get-shit-done-cc

# Or install locally in your project
npm install get-shit-done-cc
```

### Option B: Install from GitHub

```bash
# Clone the repository
git clone https://github.com/SolidKitsune916/GetGasDone.git
cd GetGasDone

# Install dependencies
npm install

# Build hooks
npm run build:hooks

# Install globally
node bin/install.js --global

# Or install locally
node bin/install.js --local
```

### Verify GSD Installation

```bash
# Check if GSD commands are available
/gsd:help

# Or check version
cat ~/.claude/get-shit-done/version 2>/dev/null || echo "GSD installed"
```

---

## Step 2: Install Gas Town

### Install Gas Town CLI

```bash
# Install via Go
go install github.com/steveyegge/gastown/cmd/gt@latest

# Add Go binaries to PATH (add to ~/.zshrc or ~/.bashrc)
export PATH="$PATH:$HOME/go/bin"

# Verify installation
gt --version
```

**Expected output:** `gt version 0.5.0` (or similar)

### Install Beads (Optional but Recommended)

```bash
# Install beads
go install github.com/steveyegge/beads/cmd/bd@latest

# Verify installation
bd --version
```

---

## Step 3: Configure PATH

Add Go binaries to your PATH so both `gt` and `bd` commands are available:

### For zsh (macOS/Linux)

```bash
# Add to ~/.zshrc
echo 'export PATH="$PATH:$HOME/go/bin"' >> ~/.zshrc

# Reload shell
source ~/.zshrc
```

### For bash (Linux)

```bash
# Add to ~/.bashrc
echo 'export PATH="$PATH:$HOME/go/bin"' >> ~/.bashrc

# Reload shell
source ~/.bashrc
```

### Verify PATH Configuration

```bash
# Check if commands are available
which gt
which bd

# Both should show paths like /Users/yourname/go/bin/gt
```

---

## Step 4: Initialize Gas Town Workspace (Optional)

If you plan to use Gas Town's multi-agent features, initialize a workspace:

```bash
# Create Gas Town workspace
gt install ~/gt --git

# Navigate to workspace
cd ~/gt

# Verify installation
gt status
```

**Note:** This step is optional. GSD can work with Gas Town even without a full workspace setup, but a workspace enables advanced features like rigs, crews, and persistent agent sessions.

---

## Step 5: Verify Integration

### Check GSD Can Detect Gas Town

```bash
# Create a test project directory
mkdir -p ~/test-getgasdone
cd ~/test-getgasdone

# Initialize GSD project
/gsd:setup

# Start new project (will prompt for Gas Town handoff)
/gsd:new-project
```

When prompted with "Hand off planning artifacts to The Mayor?", you should see:
- "Yes, hand off to Mayor" (interactive)
- "Yes, autopilot (unattended)" (autonomous)
- "No, continue with GSD"

If you see these options, the integration is working correctly.

### Test Gas Town Commands

```bash
# Check Gas Town is accessible
gt help

# Check Mayor commands
gt mayor --help

# Check convoy commands
gt convoy --help
```

---

## Step 6: First Project Setup

### Quick Start Workflow

```bash
# 1. Setup project structure
/gsd:setup

# 2. Add research files (optional)
# Add markdown files to docs/guides/ with your research, PRDs, etc.

# 3. Initialize project
/gsd:new-project
# ... follow prompts for questioning, research, requirements, roadmap ...

# 4. When prompted, choose Gas Town handoff:
#    - "Yes, hand off to Mayor" (interactive)
#    - "Yes, autopilot (unattended)" (autonomous)

# 5a. If interactive: Start Mayor manually
gt mayor attach

# 5b. If autopilot: Mayor starts automatically in background
# Monitor with: gt convoy list, gt agents, gt mayor status
```

---

## Configuration

### GSD Configuration

GSD configuration is stored in `.planning/config.json`:

```json
{
  "mode": "interactive",
  "depth": "standard",
  "workflow": {
    "research": true,
    "plan_check": true,
    "verifier": true
  },
  "gastown": {
    "enabled": true,
    "auto_handoff": false,
    "convoy_prefix": "gsd"
  }
}
```

### Gas Town Configuration

Gas Town configuration is stored in `~/gt/config/` (if workspace initialized).

---

## Troubleshooting

### GSD Commands Not Found

**Problem:** `/gsd:help` or `/gsd:setup` not recognized

**Solution:**
```bash
# Reinstall GSD hooks
cd /path/to/GetGasDone
npm run build:hooks
node bin/install.js --global

# Or reinstall locally
node bin/install.js --local /path/to/your/project
```

### Gas Town Not Detected

**Problem:** GSD doesn't show Gas Town handoff options

**Solution:**
```bash
# Verify gt is in PATH
which gt

# If not found, add to PATH
export PATH="$PATH:$HOME/go/bin"

# Verify gt works
gt --version

# Check if GSD can detect it
cd /path/to/your/project
/gsd:new-project
# Should show Gas Town options after roadmap creation
```

### PATH Not Persisting

**Problem:** Commands work in current terminal but not in new terminals

**Solution:**
```bash
# For zsh
echo 'export PATH="$PATH:$HOME/go/bin"' >> ~/.zshrc
source ~/.zshrc

# For bash
echo 'export PATH="$PATH:$HOME/go/bin"' >> ~/.bashrc
source ~/.bashrc

# Verify
which gt
```

### Mayor Session Won't Start

**Problem:** `gt mayor start` fails or doesn't start

**Solution:**
```bash
# Check if tmux is installed
tmux -V

# Check if workspace is initialized
gt status

# Try starting with explicit path
$HOME/go/bin/gt mayor start

# Check for errors
gt mayor status
```

---

## Next Steps

After installation:

1. **Read the Integration Guide:**
   - See `get-shit-done/references/gastown-integration.md` for complete workflow documentation

2. **Try Your First Project:**
   ```bash
   /gsd:setup
   /gsd:new-project
   ```

3. **Explore Gas Town:**
   ```bash
   gt help
   gt mayor attach
   ```

4. **Read Documentation:**
   - GSD: `/gsd:help`
   - Gas Town: `gt help` or visit [Gas Town GitHub](https://github.com/steveyegge/gastown)

---

## Uninstallation

### Remove GSD

```bash
# Remove hooks
rm -rf ~/.claude/hooks/gsd-*.cjs

# Remove GSD files
rm -rf ~/.claude/get-shit-done

# Uninstall npm package (if installed via npm)
npm uninstall -g get-shit-done-cc
```

### Remove Gas Town

```bash
# Remove binary
rm $HOME/go/bin/gt
rm $HOME/go/bin/bd  # if installed

# Remove workspace (if created)
rm -rf ~/gt

# Remove from PATH (edit ~/.zshrc or ~/.bashrc)
# Remove the line: export PATH="$PATH:$HOME/go/bin"
```

---

## Support

- **GSD Issues:** [GitHub Issues](https://github.com/SolidKitsune916/GetGasDone/issues)
- **Gas Town Issues:** [Gas Town GitHub](https://github.com/steveyegge/gastown/issues)
- **Documentation:** See `get-shit-done/references/gastown-integration.md`

---

## License

MIT License - see LICENSE file for details
