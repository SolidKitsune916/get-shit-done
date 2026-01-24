# Ralph Prompt Template

Template for `.planning/PROMPT.md` - compact entry point for external Ralph loop.

**Purpose:** This is the prompt that gets piped to each fresh Claude instance in the external bash loop. It should be:
- **Compact** - Fits in small context
- **Self-contained** - References files to read, not inline content
- **Action-oriented** - Tells Claude exactly what to do

---

## File Template

Create `.planning/PROMPT.md` with:

```markdown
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
```

---

## Dynamic Version (Generated)

For projects that want more context in the prompt, generate dynamically:

```bash
#!/bin/bash
# generate-prompt.sh - Generate PROMPT.md with current state inline

cat > .planning/PROMPT.md << EOF
# GSD Autopilot Iteration

You are resuming GSD autopilot for: $(grep "^# " .planning/PROJECT.md | head -1 | sed 's/^# //')

## Current Position
$(grep -A 5 "^Phase:" .planning/STATE.md)

## Key Learnings (Apply These)
$(sed -n '/### Prompt Tuning Signs/,/^##/p' .planning/LEARNINGS.md 2>/dev/null | head -15 || echo "None yet")

## What Works
$(sed -n '/### What Works/,/^###/p' .planning/LEARNINGS.md 2>/dev/null | head -10 || echo "To be discovered...")

## What Doesn't Work
$(sed -n '/### What Doesn/,/^###/p' .planning/LEARNINGS.md 2>/dev/null | head -10 || echo "To be discovered...")

---

## Your Task

1. Read full state: \`cat .planning/STATE.md\`
2. Read roadmap: \`cat .planning/ROADMAP.md\`
3. Determine action (PLAN/EXECUTE/VERIFY/TRANSITION)
4. Execute ONE action
5. Update LEARNINGS.md with discoveries
6. Update STATE.md with new position
7. Exit (bash loop restarts you)

## Stop Conditions

Output \`<promise>COMPLETE</promise>\` when milestone is done.
Output \`<promise>BLOCKED</promise>\` if stuck (add BLOCKED: to STATE.md).
EOF

echo "Generated .planning/PROMPT.md"
```

---

## Minimal Version

For true Ralph simplicity:

```markdown
# GSD Ralph Iteration

Read: .planning/LEARNINGS.md (apply these)
Read: .planning/STATE.md (current position)
Read: .planning/ROADMAP.md (what's left)

Do ONE thing:
- No plans? → /gsd:plan-phase
- Plans exist? → /gsd:execute-phase
- All done? → <promise>COMPLETE</promise>

Update LEARNINGS.md if you learn something.
Update STATE.md with new position.
Exit.
```

---

## Usage with External Loop

```bash
#!/bin/bash
# ralph-gsd.sh

while :; do
  # Feed prompt to fresh Claude
  cat .planning/PROMPT.md | claude --dangerously-skip-permissions

  # Check completion
  if grep -q "<promise>COMPLETE</promise>" .planning/STATE.md; then
    echo "Done!"
    break
  fi

  # Check blocked
  if grep -q "^BLOCKED:" .planning/STATE.md; then
    echo "Blocked - see STATE.md"
    break
  fi

  sleep 5
done
```

---

## Why This Works

**Traditional approach:**
```
Long prompt → Claude accumulates context → Context rot → Degraded performance
```

**Ralph approach:**
```
Compact prompt → Fresh Claude → Work → Exit → Repeat
                    ↓
            LEARNINGS.md compounds knowledge
            STATE.md tracks position
            Context stays fresh
```

The prompt is intentionally minimal. All the intelligence lives in:
- `LEARNINGS.md` - What we've learned (read at start)
- `STATE.md` - Where we are
- `ROADMAP.md` - What's left to do
- Git history - What was actually built

Each iteration reads these files, does ONE thing, updates files, and exits. Fresh context every time.
