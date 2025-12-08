# Open Questions

Questions that need resolution before or during implementation.

## Priority 1: Blocking MVP

### Q1: Worktree + Beads Daemon Interaction

**Question:** How exactly do we handle Beads in worktrees?

**Known:**

- Beads daemon doesn't work well with git worktrees
- Must use `--no-daemon` flag in worktrees
- Or set `BEADS_NO_DAEMON=1` environment variable

**Unclear:**

- Should the skill automatically detect worktree and add flag?
- Should we wrap `bd` commands in the skill?
- How to handle sync in worktree context?

**Status:** Needs research/design

---

### Q2: Session Start Hook Implementation

**Question:** How do we hook into Claude Code session start?

**Options:**

- Superpowers has `hooks/session-start.sh` pattern
- Could use Claude Code's native hook system
- Or manual invocation

**Need to verify:**

- How session-start hooks work in Claude Code
- What output format is appropriate
- How to make it non-intrusive

**Status:** Needs research

---

### Q3: Markdown Generation Details

**Question:** What exactly should the generated plan markdown contain?

**Decided:** Generate markdown from Beads for human review

**Undecided:**

- Exact template/format
- Should it include issue IDs?
- Should it include dependency visualization?
- Filename pattern for `docs/plans/`

**Status:** Needs detailed design

---

## Priority 2: Implementation Details

### Q4: Error Handling

**Question:** What happens when things fail?

Scenarios to consider:

- `bd` command not found
- Beads not initialized in project
- Network issues during git sync
- Task creation fails mid-epic
- Worktree creation fails

**Status:** Not discussed

---

### Q5: Testing Strategy

**Question:** How do we test the skills and commands?

**Options:**

- Unit tests for any scripts
- Integration tests with mock Beads
- End-to-end tests with real repos

**Superpowers has:** `skills/testing-skills-with-subagents/`

**Status:** Not discussed

---

### Q6: Migration Path

**Question:** How do users adopt Threadwork for existing projects?

Scenarios:

- New project (greenfield)
- Existing project without Beads
- Existing project with Beads but not Threadwork
- Existing project with some Superpowers skills

**Status:** Not discussed

---

## Resolved Questions

### ~~Q: Configuration Schema~~

**Resolved:** Use separate `.threadwork.yaml` file

```yaml
# Branching
base_branch: dev
branch_prefix: feature/

# Beads
beads_metadata_branch: beads-metadata

# Review
max_review_cycles: 3
```

See Decision #16 in DESIGN_DECISIONS.md

---

### ~~Q: Plugin Structure~~

**Resolved:** Option A - Standalone plugin with skills and commands

```text
threadwork/
├── .claude/
│   └── commands/
│       ├── init.md
│       └── finish-and-close.md
├── skills/
│   ├── brainstorming/SKILL.md
│   ├── worktree-setup/SKILL.md
│   ├── beads-backed-planning/SKILL.md
│   ├── beads-tdd-execution/SKILL.md
│   ├── beads-session-start/SKILL.md
│   └── finishing/SKILL.md
└── .threadwork.yaml
```

See Decision #15 in DESIGN_DECISIONS.md

---

### ~~Q: MVP Scope Definition~~

**Resolved:** Full workflow including worktree management

**MVP Skills:**

- `brainstorming`
- `worktree-setup`
- `beads-backed-planning`
- `beads-tdd-execution`
- `beads-session-start`
- `finishing`

**MVP Commands:**

- `init`
- `finish-and-close`

See MVP Scope section in DESIGN_DECISIONS.md

---

### ~~Q: Init Approach~~

**Resolved:** Custom command with detect-and-confirm

- Scans project for existing branches/config
- Proposes sensible defaults
- User confirms or edits
- Command ensures deterministic execution

See Decision #17 in DESIGN_DECISIONS.md

---

### ~~Q: Worktree + Beads Daemon Interaction~~

**Resolved:** Always use `--no-daemon` mode for all `bd` commands.

The daemon's benefits (debounce, RPC, auto-sync) aren't needed for agent workflows. Using `--no-daemon` everywhere eliminates worktree path confusion and provides consistent behavior.

See Decision #19 in DESIGN_DECISIONS.md

---

### ~~Q: Session Start Hook Implementation~~

**Resolved:** Custom SessionStart hook with workflow injection.

Uses Claude Code's native hook system. Injects workflow guidance (phases, skills, principles) but NOT state - Beads' `bd prime` handles state awareness.

See Decision #20 in DESIGN_DECISIONS.md

---

### ~~Q: Markdown Generation Details~~

**Resolved:** Standardized template with Beads IDs, ASCII tree overview, and validation commands.

See Decision #21 in DESIGN_DECISIONS.md

---

### ~~Q: Error Handling~~

**Resolved:** Fail fast, fail loud, leave recoverable state.

Per-skill error handling with consistent conventions:

- `bd` not found → stop, show install command
- Not initialized → stop, tell user to run `/init`
- Network/sync fails → context-dependent (warn during work, fail hard during finish)
- Task creation fails mid-epic → leave partial state, report what succeeded/failed
- Worktree creation fails → report git error, suggest remediation

---

### ~~Q: Testing Strategy~~

**Resolved:** Layered approach - static validation and script tests for MVP, pressure testing post-MVP.

**MVP:** Schema validation for config, unit tests for `session-start.sh`, manual E2E with documented procedure.

**Post-MVP:** Integration tests for `init`, Superpowers-style pressure testing for skills.

See Decision #22 in DESIGN_DECISIONS.md
