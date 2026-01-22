---
name: gsd:setup
description: Scaffold project directory structure with guides folder for research files
allowed-tools:
  - Read
  - Bash
  - Write
---

<objective>

Scaffold a new project directory before planning begins. Creates `docs/guides/` folder where you can add markdown research files, PRDs, and context documents that will inform the planning phase.

**Creates:**
- `docs/guides/` — folder for user research/context files
- `docs/guides/README.md` — usage instructions
- `.gitignore` — sensible defaults (if missing)
- Initializes git repo (if not present)

**After this command:** Add your research files to `docs/guides/`, then run `/gsd:new-project`.

</objective>

<process>

## Phase 1: Check Prerequisites

**MANDATORY FIRST STEP — Execute these checks before ANY user interaction:**

1. **Abort if project already initialized:**
   ```bash
   [ -f .planning/PROJECT.md ] && echo "ERROR: Project already initialized. Use /gsd:progress" && exit 1
   ```

2. **Check if guides folder already exists:**
   ```bash
   [ -d docs/guides ] && echo "exists" || echo "missing"
   ```

   **You MUST run all bash commands above using the Bash tool before proceeding.**

## Phase 2: Create Directory Structure

**Create docs/guides directory:**
```bash
mkdir -p docs/guides
```

**Create guides README:**
Read template from `~/.claude/get-shit-done/templates/guides-readme.md` and write to `docs/guides/README.md`.

## Phase 3: Initialize Git (if needed)

**Check if git repo exists:**
```bash
if [ -d .git ] || [ -f .git ]; then
    echo "Git repo exists"
else
    git init
    echo "Initialized new git repo"
fi
```

## Phase 4: Create .gitignore (if missing)

**Check if .gitignore exists:**
```bash
[ -f .gitignore ] && echo "exists" || echo "missing"
```

**If missing, create .gitignore with sensible defaults:**
```bash
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
vendor/
__pycache__/
*.pyc

# Build outputs
dist/
build/
*.o
*.so

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Logs
*.log
npm-debug.log*

# Environment
.env
.env.local
EOF
```

## Phase 5: Present Completion

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
 GSD ► PROJECT SETUP COMPLETE ✓
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Directory structure created:**

✓ docs/guides/ — Add your research files here
✓ docs/guides/README.md — Usage instructions
✓ .gitignore — Created (if missing)
✓ Git repo — Initialized (if needed)

───────────────────────────────────────────────────────────────

## ▶ Next Steps

1. **Add research files to `docs/guides/`:**
   - Product requirements documents (PRDs)
   - Technical research and specifications
   - API documentation or integration guides
   - User research and personas
   - Competitor analysis
   - Architecture notes or constraints

2. **Start project planning:**
   `/gsd:new-project`

   GSD will read all files in `docs/guides/` as context during the planning phase.

───────────────────────────────────────────────────────────────
```

</process>

<success_criteria>

Setup is successful when:

- [ ] Checked for existing project (aborted if .planning/PROJECT.md exists)
- [ ] Created `docs/guides/` directory
- [ ] Created `docs/guides/README.md` from template
- [ ] Initialized git repo (if needed)
- [ ] Created `.gitignore` (if missing)
- [ ] User knows next steps (add files, then `/gsd:new-project`)

</success_criteria>
