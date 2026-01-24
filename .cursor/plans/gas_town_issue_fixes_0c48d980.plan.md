---
name: Gas Town Issue Fixes
overview: Clone the Gas Town repository and systematically fix 22+ open issues across critical bugs, state management, agent sessions, infrastructure, and UX improvements, excluding Windows-specific fixes.
todos:
  - id: setup
    content: Fork and clone gastown repo, set up development environment
    status: completed
  - id: fix-875
    content: Fix daemon PATH inheritance - add os.Environ() to exec.Command calls
    status: completed
  - id: fix-870
    content: Fix convoy create validation - ensure correct issue.types config is read
    status: completed
  - id: fix-824
    content: Add safety guards to prevent sync from deleting files outside .beads/
    status: pending
  - id: fix-812
    content: Fix SQLite locking - ensure transaction commits before connection closes
    status: pending
  - id: fix-803
    content: Fix second rig prefix validation - use correct BEADS_DIR context
    status: pending
  - id: fix-817
    content: Fix refinery MR routing - query correct database for HQ-prefixed MRs
    status: pending
  - id: fix-742
    content: Fix polecat settings path - write to worktree directory
    status: completed
  - id: fix-736
    content: Fix orphaned processes - kill process tree before tmux session
    status: pending
  - id: fix-735
    content: Fix gt hooks discovery - add crew-level settings to scan paths
    status: completed
  - id: fix-761
    content: Fix tmux namespacing - add town identifier to session names
    status: pending
  - id: fix-762
    content: Implement gt rig register command
    status: pending
  - id: fix-843
    content: Add mouse and clipboard support to tmux sessions
    status: completed
  - id: fix-849
    content: Replace hardcoded repo names in role templates
    status: completed
  - id: create-prs
    content: Create categorized PRs and submit for review
    status: pending
---

# Gas Town Comprehensive Issue Fixes

## Setup

Gas Town repository is already cloned at `/Users/samueledwards/GSDV2`. Key directories:

- `internal/daemon/lifecycle.go` - daemon subprocess calls
- `internal/beads/` - beads validation and routing
- `internal/polecat/` - polecat session management
- `internal/session/` - tmux session naming
- `internal/templates/roles/` - role templates

---

## Phase 1: Critical Bugs (Highest Priority)

### Issue #875: Daemon PATH Inheritance

**Problem:** Subprocess calls fail to find `gt`/`bd` executables when daemon lacks PATH.

**Files:** `internal/daemon/lifecycle.go`

**Fix:** Add `cmd.Env = os.Environ()` to all `exec.Command` calls (10 locations listed in issue):

- Lines 41, 576, 592, 608, 626, 663, 800, 875, 898, 971
```go
// Before
cmd := exec.Command("gt", "mail", "inbox", "--identity", "deacon/", "--json")
cmd.Dir = d.config.TownRoot

// After
cmd := exec.Command("gt", "mail", "inbox", "--identity", "deacon/", "--json")
cmd.Dir = d.config.TownRoot
cmd.Env = os.Environ()
```


---

### Issue #870: Convoy Create Fails (Invalid Issue Type)

**Problem:** `gt convoy create` fails with "invalid issue type: convoy" even when convoy is in `issue.types` config.

**Files:** `internal/beads/` (validation logic) or `internal/convoy/`

**Fix:** The validation is checking against the wrong database/config. Need to trace the validation path and ensure it reads the correct `issue.types` from HQ config, not rig config.

---

### Issue #824: Beads Deleted All Files (DATA LOSS)

**Problem:** `bd daemon sync` deleted entire codebase except `.beads/issues.jsonl`.

**Files:** `internal/daemon/` (sync logic)

**Fix:** This is critical - the sync operation should NEVER delete files outside `.beads/`. Add safeguards:

1. Validate sync only touches `.beads/` directory
2. Add pre-sync safety check for unexpected deletions
3. Add dry-run mode for sync operations

---

### Issue #812: SQLite Database Locking (macOS)

**Problem:** `bd create` reports success but data never persists due to connection race condition.

**Root Cause:** Auto-flush runs after connection is closed; orphan processes hold DB locks.

**Files:** `internal/beads/` (database operations)

**Fix:**

1. Ensure transaction commits before connection closes
2. Implement proper connection pooling
3. Add process cleanup on daemon stop

---

### Issue #803: Second Rig Prefix Validation

**Problem:** Adding second rig validates beads against first rig's prefix instead of its own.

**Files:** `internal/rig/` (add command), `internal/beads/` (routing)

**Fix:** When creating beads for a new rig, ensure the bd commands use the correct BEADS_DIR or prefix context for that specific rig.

---

### Issue #867: npm Install Broken

**Problem:** npm package `@gastown/gt` returns 404.

**Note:** This may be a registry/publishing issue rather than code. Verify package exists on npm registry. If not published, fix the GitHub Actions release workflow.

**Files:** `.github/workflows/release.yml`, `npm-package/`

---

## Phase 2: State and Beads Issues

### Issue #817: Refinery Can't Find MRs (Database Routing)

**Problem:** MRs use `hq-` prefix and route to `~/.beads-planning`, but refinery queries rig's local `.beads/beads.db`.

**Files:** `internal/refinery/`, `internal/beads/`

**Fix:** Refinery should query the same database where MRs are created. Either:

1. Query the planning database for HQ-prefixed MRs, OR
2. Create MRs in the rig's local database

---

### Issue #764: Fragility of Beads

**Problem:** Architectural concern - beads designed as issue tracker but used for operational state.

**Action:** This is primarily documentation/design. Create a stability improvement plan document and add safeguards where feasible:

- Add tombstone protection for critical beads (roles, convoys)
- Improve error messaging when state is lost
- Add `gt doctor` checks for state consistency

---

## Phase 3: Agent and Session Issues

### Issue #814: Claude Confused About Rigs

**Problem:** Claude conflates production deployment with git worktrees.

**Files:** Templates in `templates/` or `internal/templates/`

**Fix:** Add Gas Town architecture context to agent system prompts (CLAUDE.md, AGENTS.md templates) explaining the rig/crew/worktree structure.

---

### Issue #741: Fresh Install Won't Launch Mayor

**Problem:** Mayor won't start on fresh Ubuntu install, "no sessions" error.

**Files:** `internal/mayor/`, `internal/session/`

**Fix:** Debug the session creation flow - likely a dependency or initialization issue. Add better error messages for startup failures.

---

### Issue #742: Polecat Settings.json Wrong Directory

**Problem:** Settings written to `polecats/.claude/settings.json` but Claude runs in `polecats/<name>/<rigname>/`.

**Files:** `internal/polecat/session_manager.go`

**Fix:** Write settings to the worktree directory (clonePath) instead of polecatsDir:

```go
workDir := opts.WorkDir
if workDir == "" {
    workDir = m.clonePath(polecat)
}
runtime.EnsureSettingsForRole(workDir, "polecat", runtimeConfig)
```

---

### Issue #736: Orphaned Claude Processes

**Problem:** `gt polecat nuke` kills tmux session but leaves Claude processes running.

**Files:** `internal/polecat/` (nuke logic)

**Fix:** Kill process tree before destroying session:

```go
// 1. Get pane PIDs
// 2. Send SIGTERM to process trees
// 3. Wait/force kill survivors
// 4. Then kill tmux session
```

---

### Issue #735: gt hooks Missing Crew-Level Settings

**Problem:** `gt hooks` doesn't discover `<rig>/crew/.claude/settings.json`.

**Files:** `internal/cmd/hooks.go`

**Fix:** Add `<rig>/crew/.claude/settings.json` to the scan paths in `discoverHooks()`.

---

### Issue #716: Agents Confused by Nested Git Repos

**Problem:** Agents run git commands on wrong repo (HQ vs codebase).

**Files:** `internal/templates/`, agent context files

**Fix:** Add repo structure documentation to agent context. Inject via `gt prime`.

---

## Phase 4: Infrastructure Fixes

### Issue #761: gt down Kills Other Towns

**Problem:** Tmux session names are global (`hq-mayor`) instead of town-namespaced.

**Files:** `internal/session/`, `internal/mayor/`, `internal/deacon/`

**Fix:** Namespace tmux sessions by town:

```
gt-<town_hash>-mayor
gt-<town_hash>-<rig>-refinery
```

---

### Issue #762: Add gt rig register Command

**Problem:** No way to register existing rig directory without manual JSON editing.

**Files:** `internal/cmd/` (new command)

**Fix:** Create new `gt rig register` command that:

1. Verifies directory exists with valid git repo
2. Auto-detects git remote URL
3. Derives beads prefix
4. Updates `mayor/rigs.json`

---

### Issue #849: Hardcoded Repo Names in Templates

**Problem:** Role templates hardcode `steveyegge/beads` and `steveyegge/gastown`.

**Files:**

- `mayor/rig/internal/templates/roles/crew.md.tmpl`
- `mayor/rig/internal/templates/roles/polecat.md.tmpl`
- `refinery/rig/internal/templates/roles/*.tmpl`

**Fix:** Replace hardcoded names with general guidance or template variables.

---

### Issue #868: Unknown Refinery in Dashboard

**Problem:** User sees "roxas" refinery they didn't create.

**Files:** `internal/web/` (dashboard)

**Fix:** Debug the refinery discovery logic. Likely pulling from wrong source or stale state. Add validation that only known rigs appear in dashboard.

---

## Phase 5: UX Improvements

### Issue #843: Tmux Mouse/Clipboard Support

**Problem:** Can't select text or copy in mayor tmux sessions.

**Files:** `internal/tmux/` or session creation files

**Fix:** Add tmux options to session creation:

```
set -g mouse on
set -g set-clipboard on
```

---

### Issue #852: Add --ephemeral Flag to bd update

**Problem:** Can't mark existing issues as wisps.

**Files:** `internal/beads/update.go` (this is beads repo, not gastown)

**Note:** This fix is in the beads repository, not gastown. Will need to create separate PR.

**Fix:** Add `--ephemeral` and `--no-ephemeral` flags to `bd update`.

---

### Issue #712: OpenCode session.compacted Handler

**Problem:** OpenCode loses context after compaction.

**Files:** `internal/opencode/hooks.go`

**Fix:** Add `session.compacted` event handler that runs `gt prime` to re-inject context.

---

## Phase 6: Feature Requests (If Time Permits)

### Issue #766: Maintainer Refinery (Large Feature)

Automated PR triage and merging for incoming contributions. This is a significant feature requiring design discussion.

### Issue #786: War Rig Fleet - Remote Polecats

Horizontal scaling for polecats on remote machines. Complex infrastructure feature.

### Issue #743: Webhook Listener for Forgejo/Gitea

Add HTTP webhook endpoint to daemon for real-time event notifications.

---

## Testing Strategy

1. **Unit Tests:** Run `go test ./...` after each fix
2. **Integration Tests:** Test `gt install`, `gt rig add`, `gt mayor attach`
3. **Manual Testing:** Verify each fixed issue with reproduction steps

---

## PR Strategy

Create separate PRs by category for easier review:

1. PR #1: Critical PATH and daemon fixes (#875, #812)
2. PR #2: Beads/convoy validation fixes (#870, #803, #817)
3. PR #3: Data safety improvements (#824)
4. PR #4: Agent session fixes (#741, #742, #736, #735)
5. PR #5: Infrastructure improvements (#761, #762, #849)
6. PR #6: UX improvements (#843, #712)