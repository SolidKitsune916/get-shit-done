# Convoy Learnings Template

Template for `.planning/LEARNINGS-convoy.md` - captures cross-agent discoveries during parallel work.

**Purpose:** When multiple Polecats work in parallel (via Gastown convoy), patterns emerge that affect the whole team. This file aggregates those patterns.

**When to use:** After a convoy completes, the Mayor reviews Polecat contributions and compiles cross-agent learnings here.

---

## File Template

Create `.planning/LEARNINGS-convoy.md` with:

```markdown
# Convoy Learnings: {{convoy_name}}

**Started:** {{timestamp}}
**Completed:** {{timestamp}}
**Polecats:** {{polecat_count}}
**Phase:** {{phase_number}} - {{phase_name}}

---

## Cross-Agent Discoveries

[Patterns that emerged from multiple polecats working in parallel]

### Coordination Patterns
- [How agents coordinated effectively]
- [Communication that worked well]

### Shared Blockers
- [Issues that blocked multiple polecats]
- [Dependencies between work items]

### Integration Lessons
- [How parallel work came together]
- [Merge conflicts or coordination issues]

---

## Per-Polecat Notes

### {{polecat_1_name}} ({{polecat_1_issue}})
- **Outcome:** {{success/partial/blocked}}
- **Key learning:** [What this polecat discovered]
- **Time taken:** {{duration}}

### {{polecat_2_name}} ({{polecat_2_issue}})
- **Outcome:** {{success/partial/blocked}}
- **Key learning:** [What this polecat discovered]
- **Time taken:** {{duration}}

### {{polecat_N_name}} ({{polecat_N_issue}})
- **Outcome:** {{success/partial/blocked}}
- **Key learning:** [What this polecat discovered]
- **Time taken:** {{duration}}

---

## Promoted to LEARNINGS.md

[Patterns that should be added to the main learnings file for future iterations]

### What Works (add to main file)
- [Pattern 1]
- [Pattern 2]

### What Doesn't Work (add to main file)
- [Anti-pattern 1]
- [Anti-pattern 2]

### Prompt Tuning Signs (add to main file)
- "[Quote for future agents]"
- "[Another quote]"

---

*Compiled by Mayor after convoy completion*
*This file is archived with the phase; main patterns promoted to LEARNINGS.md*
```

---

## Usage

### When Mayor compiles convoy learnings:

1. After convoy status shows "complete"
2. Review all changes Polecats made to `.planning/LEARNINGS.md`
3. Check each Polecat's bead comments for additional context
4. Create this file to capture convoy-level patterns
5. Promote key patterns to the main LEARNINGS.md

### Example workflow:

```bash
# After convoy completes
gt convoy show <convoy-id>

# Review polecat contributions
git log --oneline -n 20 .planning/LEARNINGS.md

# Create convoy learnings file
cat > .planning/LEARNINGS-convoy-$(date +%Y%m%d).md << EOF
# Convoy Learnings: Phase 3 Implementation
...
EOF

# Promote patterns to main learnings
echo "- [Pattern from convoy]" >> .planning/LEARNINGS.md
```

---

## Integration with Ralph Loop

In the external Ralph-Gastown loop:

1. Each iteration may complete multiple polecats
2. Mayor checks for convoy completion
3. If convoy complete, Mayor compiles learnings
4. Next iteration's polecats receive updated LEARNINGS.md

This ensures parallel work contributes to shared knowledge.

---

## Archive Strategy

After phase completion:
- Main patterns → `.planning/LEARNINGS.md` (permanent)
- Convoy file → `.planning/phases/XX-name/LEARNINGS-convoy.md` (archived with phase)

This keeps the main learnings file compact while preserving detailed convoy history.
