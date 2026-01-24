# Learnings Log Template

Template for `.planning/LEARNINGS.md` - captures compounding knowledge across autopilot iterations.

**Purpose:** Ralph Wiggum-style learnings file that is:
- **Read at START** of each iteration (not just written at end)
- **Compounds knowledge** across iterations
- **Persists patterns** that prevent repeated mistakes
- **Guides subagents** with accumulated wisdom

**Key principle:** This file is the "institutional memory" of the autopilot loop. Each iteration learns from all previous iterations.

---

## File Template

```markdown
# Learnings Log

**Project:** {{PROJECT_NAME}}
**Started:** {{date}}
**Last Updated:** {{timestamp}}
**Total Iterations:** {{N}}

---

## Iteration Patterns

### What Works

[Patterns discovered that led to success. Add new entries, don't remove old ones.]

- [Pattern 1: Discovered in iteration N]
- [Pattern 2: Discovered in iteration M]

### What Doesn't Work

[Anti-patterns that caused failures. These are guardrails.]

- [Anti-pattern 1: Caused failure in iteration N - avoid]
- [Anti-pattern 2: Led to stuck loop - don't repeat]

### Prompt Tuning Signs

[Explicit instructions that emerged from failures. Format: quotes for Claude to follow.]

- "Always search codebase before assuming code doesn't exist"
- "FULL IMPLEMENTATIONS ONLY. NO PLACEHOLDERS."
- "Do ONE task per iteration, not multiple"
- "Run typecheck before committing"

---

## Technical Discoveries

### Codebase Patterns

[Patterns specific to THIS codebase discovered during execution.]

- [Pattern: How auth is handled in this project]
- [Pattern: Naming conventions discovered]
- [Pattern: Where tests live and how to run them]

### Dependencies & Gotchas

[Surprising dependencies or issues discovered.]

- [Gotcha: Module X requires Y to be imported first]
- [Gotcha: Test database needs to be reset before integration tests]

---

## Phase Learnings

[Per-phase learnings captured after each phase completes.]

### Phase 1: {{name}}
- [Learning specific to this phase]
- [Another learning]

### Phase 2: {{name}}
- [Learning specific to this phase]

---

## Iteration Log

[Brief log of each iteration's outcome. Helps track progress and identify stuck patterns.]

| Iter | Phase | Action | Outcome | Learning |
|------|-------|--------|---------|----------|
| 1 | 01 | PLAN | Success | None |
| 2 | 01 | EXECUTE | Success | Found naming convention |
| 3 | 01 | VERIFY | Failure | Tests need DB reset first |
| 4 | 01 | EXECUTE | Success | Added DB reset step |

---

*This file is automatically updated by GSD autopilot. Manual edits are preserved.*
```

---

## Initial File (Created by /gsd:autopilot on first run)

```markdown
# Learnings Log

**Project:** [From PROJECT.md]
**Started:** [ISO timestamp]
**Last Updated:** [ISO timestamp]
**Total Iterations:** 0

---

## Iteration Patterns

### What Works

[To be discovered through execution...]

### What Doesn't Work

[To be discovered through execution...]

### Prompt Tuning Signs

[To be discovered through execution...]

---

## Technical Discoveries

### Codebase Patterns

[To be discovered through execution...]

### Dependencies & Gotchas

[To be discovered through execution...]

---

## Phase Learnings

[Will be populated as phases complete...]

---

## Iteration Log

| Iter | Phase | Action | Outcome | Learning |
|------|-------|--------|---------|----------|
| - | - | - | - | Starting... |

---

*This file is automatically updated by GSD autopilot. Manual edits are preserved.*
```

---

## How Learnings Are Written

**Executor agent** appends learnings after each execution:

```markdown
### After successful execution:
- Check if any new patterns were discovered
- Check if any surprising behaviors occurred
- Check if any codebase conventions were learned
- Append to appropriate section

### After failed execution:
- Document what caused the failure
- Add to "What Doesn't Work" section
- Add prompt tuning sign if applicable
- Append to Iteration Log with "Failure" outcome

### After verification:
- Document any gaps found
- Document any unexpected behaviors
- Add to Phase Learnings section
```

---

## How Learnings Are Read

**Autopilot orchestrator** reads learnings at iteration start:

```bash
# In autopilot workflow
if [ -f .planning/LEARNINGS.md ]; then
  LEARNINGS=$(cat .planning/LEARNINGS.md)
  # Include in subagent context
fi
```

**Subagents** receive learnings section in their prompt:

```markdown
## Learnings from Previous Iterations

[Inserted from LEARNINGS.md - "Iteration Patterns" and "Technical Discoveries" sections]

IMPORTANT: Apply these learnings to avoid repeating mistakes.
```

---

## Integration with External Ralph Loop

When using `ralph-gsd.sh` (external bash loop):

1. Each fresh Claude instance reads LEARNINGS.md via PROMPT.md
2. Claude executes ONE task
3. Claude updates LEARNINGS.md with any discoveries
4. Claude exits
5. Bash loop restarts with fresh Claude
6. New Claude reads updated LEARNINGS.md
7. Repeat until complete

**Key:** Learnings compound in the file while context resets completely.

---

## Example: Learnings After 10 Iterations

```markdown
# Learnings Log

**Project:** MyApp Authentication Overhaul
**Started:** 2025-01-20T10:00:00Z
**Last Updated:** 2025-01-20T14:30:00Z
**Total Iterations:** 10

---

## Iteration Patterns

### What Works

- Running `npm run typecheck` before committing catches most issues
- Searching for existing implementations before creating new ones saves time
- Small, focused changes are easier to verify than large refactors
- Using existing utility functions maintains consistency

### What Doesn't Work

- Changing multiple files in one commit makes debugging harder
- Assuming a function doesn't exist without searching
- Skipping tests "because it's a small change"
- Using different naming conventions than the rest of the codebase

### Prompt Tuning Signs

- "Always run `grep -r 'functionName' src/` before implementing new functions"
- "FULL IMPLEMENTATIONS ONLY. NO PLACEHOLDERS OR TODOs."
- "Run `npm run typecheck && npm test` before every commit"
- "Follow existing naming pattern: camelCase for functions, PascalCase for types"
- "Check `src/utils/` for existing helper functions before creating new ones"

---

## Technical Discoveries

### Codebase Patterns

- Auth tokens are stored in `src/lib/auth/tokens.ts`
- All API routes follow pattern: `src/app/api/{resource}/route.ts`
- Database queries use Drizzle ORM, not raw SQL
- Tests use `vitest` not `jest`, run with `npm test`

### Dependencies & Gotchas

- `@auth/core` requires session to be initialized before token refresh
- Database migrations must be run with `npm run db:migrate` not `db:push`
- Test database URL is in `.env.test`, not `.env.local`
- React Server Components can't use `useState` - must add "use client"

---

## Phase Learnings

### Phase 1: Token Refresh System
- Refresh logic needs to handle network failures gracefully
- Token expiry check should happen 5 minutes before actual expiry
- Discovered existing `isTokenExpired()` helper in utils

### Phase 2: Session Management
- Sessions are stored in Redis, not cookies
- Found existing `SessionManager` class to extend
- Integration tests require Redis to be running locally

---

## Iteration Log

| Iter | Phase | Action | Outcome | Learning |
|------|-------|--------|---------|----------|
| 1 | 01 | PLAN | Success | None |
| 2 | 01 | EXECUTE | Success | Found tokens.ts location |
| 3 | 01 | EXECUTE | Failure | Didn't run typecheck |
| 4 | 01 | EXECUTE | Success | Added typecheck step |
| 5 | 01 | VERIFY | Success | None |
| 6 | 02 | PLAN | Success | None |
| 7 | 02 | EXECUTE | Failure | Wrong DB migration command |
| 8 | 02 | EXECUTE | Success | Found correct command |
| 9 | 02 | EXECUTE | Success | None |
| 10 | 02 | VERIFY | Success | None |

---

*This file is automatically updated by GSD autopilot. Manual edits are preserved.*
```

---

## Guidelines

**Writing learnings:**
- Be specific, not generic ("Run typecheck" not "Test your code")
- Include the context ("Iteration 3 failed because...")
- Quote exact commands and paths
- Focus on THIS project's specifics

**Reading learnings:**
- Subagents should apply patterns before starting work
- Check "What Doesn't Work" to avoid known pitfalls
- Follow "Prompt Tuning Signs" as explicit instructions
- Reference "Technical Discoveries" for codebase knowledge

**Compounding:**
- Each iteration adds to the file, never removes
- Manual edits are preserved (human can add permanent patterns)
- File grows over time but stays useful through structure
