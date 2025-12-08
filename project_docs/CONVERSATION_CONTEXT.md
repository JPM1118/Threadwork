# Conversation Context

Summary of the planning discussion flow for future reference.

## Session 1: 2025-12-07

### Discussion Flow

1. **Initial Request**
   - Jack asked for help creating a development workflow app combining Superpowers and Beads
   - Chose to do deeper design first (Option B) rather than jumping into building

2. **Repository Analysis**
   - Cloned both repos to understand their structure
   - Identified key integration points:
     - Superpowers: brainstorming â†’ writing-plans â†’ executing-plans
     - Beads: bd create â†’ bd ready â†’ bd update â†’ bd close

3. **Core Mapping Discussion**
   - Decided on task granularity (1 Beads issue = 1 Superpowers task)
   - Decided timing (create issues during writing-plans)
   - Decided human review format (generate markdown from Beads)

4. **Dependency & Execution Model**
   - Linear chain for dependencies (simple first)
   - Clear ownership: orchestrator owns lifecycle, subagent owns work
   - Subagents NEVER create issues (firm principle)

5. **Session Continuity**
   - Auto-detect and report at session start
   - Non-pushy framing

6. **Code Review Flow**
   - Results in task notes
   - Fix subagent for failures (fresh instance, narrow scope)
   - Escalate after 3 failures

7. **Git Integration Clarification**
   - Jack asked about GitHub/Beads integration
   - Reviewed PROTECTED_BRANCHES.md from Beads docs
   - Clarified: Beads has internal worktree for metadata, Superpowers has developer worktrees
   - Different purposes, different mechanisms

8. **CI/CD Consideration**
   - Jack explained: dev/uat/main all have CI/CD triggers
   - Decision: Always use dedicated `beads-metadata` branch
   - Avoids triggering deployments from Beads commits

9. **Branching Strategy**
   - Configurable base branch via CLAUDE.md
   - Default to `dev` for existing repos
   - Supports both greenfield and existing projects

10. **Session Wrap-Up**
    - Jack requested we create a Claude Project
    - Persist design decisions before context limit
    - Set up for continuation in future sessions

### Key Insights from Session 1

**Why Beads over markdown plans:**

- Plans survive compaction events
- Dependencies are queryable
- Ready queue automates "what's next"
- Progress persists across sessions

**Why separate `beads-metadata` branch:**

- Existing repos have CI/CD on protected branches
- Beads commits must never trigger deployments
- Works for both greenfield and existing projects

**Why subagents don't create issues:**

- Prevents issue sprawl
- Orchestrator is human-reviewable checkpoint
- Clear separation of concerns

**Why TDD as separate skill:**

- DRY - don't repeat in every task
- Single place to update TDD process
- Tasks describe WHAT, skill describes HOW

---

## Session 2: 2025-12-07

### Discussion Flow

1. **Project Naming**
   - Adopted name "Threadwork" for the integrated plugin

2. **Plugin Structure Decision**
   - Confirmed Option A: Standalone plugin
   - Not a fork of Superpowers - inspired by, but independent
   - No dependency management complexity

3. **MVP Skill List Discussion**
   - Initial proposal: 3 skills (planning, execution, session-start)
   - Jack pushed to include worktree management
   - Reasoning: worktree + Beads interaction is the riskiest integration point
   - Should validate early, not discover problems after building everything else

4. **Brainstorming Phase**
   - Jack corrected: brainstorming must happen before planning
   - Referenced Superpowers flow: brainstorm â†’ worktree â†’ plan â†’ execute â†’ finish

5. **Init Approach**
   - Jack suggested: init should be a command, not a skill
   - Reasoning: deterministic execution, ensure correct completion
   - Claude suggested detect-and-confirm over interactive Q&A
   - Jack agreed - faster for common case (similar projects)

6. **Configuration Location**
   - Decision: Separate `.threadwork.yaml` file
   - Keeps CLAUDE.md uncluttered

7. **Skill vs Command Pattern**
   - Discussed when to use skills vs commands
   - Established pattern: **skill-invokes-command**
   - Skills handle judgment (assess readiness, decide approach)
   - Commands handle critical sequences (merge, cleanup, close)
   - Applied to `finishing` skill â†’ `finish-and-close` command

8. **Final Structure**
   - 6 skills + 2 commands for MVP
   - Clear separation of concerns

### Key Decisions from Session 2

**Why standalone plugin:**

- No fork maintenance burden
- No dependency management
- Can evolve independently
- Users install one thing

**Why include worktree in MVP:**

- Worktree + Beads daemon interaction is highest-risk integration point
- Better to validate early than discover problems late
- Full loop testing: branch â†’ plan â†’ execute â†’ finish

**Why skill-invokes-command pattern:**

- Skills: contextual judgment, adapt to situation
- Commands: deterministic execution, no improvisation
- Combined: best of both worlds
- Especially important for irreversible actions (merge, close)

**Why detect-and-confirm for init:**

- Jack has 10-15 similar Express apps
- Most follow same pattern (dev/uat/main)
- Detection correctly guesses in most cases
- One confirmation beats multiple questions
- Graceful fallback for greenfield

---

## Session 3: 2025-12-07

### Discussion Flow

1. **Q1: Worktree + Beads Daemon**
   - Researched Beads daemon functionality (5-sec debounce, socket RPC, auto-sync)
   - Confirmed daemon doesn't work well with git worktrees
   - Decision: Always use `--no-daemon` for simplicity and consistency

2. **Q2: Session Start Hook**
   - Discovered Beads already has `bd prime` for state injection
   - Reviewed Superpowers' session-start.sh (workflow bootstrap, not state)
   - Decision: Custom hook for Threadwork workflow, complementary to Beads

3. **Q3: Markdown Generation**
   - Confirmed Beads IDs should be included
   - Chose ASCII tree + detailed sections (Option C)
   - Added validation field with command + expected outcome

4. **MVP Scope Update**
   - Removed `beads-session-start` skill (replaced by hook)
   - Final MVP: 5 skills + 2 commands + 1 hook

### Key Decisions from Session 3

~~**Why always --no-daemon:**~~

- Daemon benefits (debounce, RPC, auto-sync) irrelevant for agent workflows
- Eliminates worktree path confusion entirely
- Simpler mental model, consistent behavior everywhere

**Why separate hook from Beads:**

- Beads' `bd prime` handles state ("what's in progress")
- Threadwork's hook handles workflow ("how we work")
- Complementary purposes, both run at session start

**Why validation commands in plan template:**

- Concrete verification for each task
- Command + expected outcome format
- Enables automated or manual checking

---

## Session 4: 2025-12-07

### Discussion Flow

1. **Q4: Error Handling**
   - Proposed framework: fail fast, fail loud, leave recoverable state
   - Analyzed 5 scenarios with detection/response strategies
   - Corrected Beads install command (npm, not brew)
   - Decision: Per-skill handling with consistent conventions

2. **Q5: Testing Strategy**
   - Reviewed Superpowers approach (no automated tests, pressure testing only)
   - Decided: Layered approach for Threadwork
   - MVP: Schema validation, script unit tests, manual E2E
   - Post-MVP: Integration tests, Superpowers-style pressure testing

### Key Decisions from Session 4

**Why per-skill error handling:**

- Each skill has its own context
- No shared utility needed
- Consistent conventions documented in Decision #22

**Why context-dependent sync failure handling:**

- During work: warn and continue (local state fine)
- During finish: fail hard (sync critical before merge)

**Why leave partial state on mid-epic failure:**

- Beads is persistent and queryable
- User can fix/continue, delete/retry, or proceed with partial
- Rollback would be wasteful and hide real problem

**Why layered testing:**

- Superpowers has no automated tests (pure markdown skills)
- Threadwork has real code (hooks, init command) and external tools (Beads)
- Need actual tests for deterministic parts
- Pressure testing for skill behavior (post-MVP)

---

## Session 5: 2025-12-08

### Discussion Flow

1. **Distribution Strategy Question**
   - Jack asked how Threadwork gets into projects
   - Identified gap: we hadn't decided distribution method
   - Researched Claude Code plugin system (public beta Nov 2025)

2. **Claude Code Plugin Discovery**
   - Found native plugin system supports exactly what we need
   - Skills, commands, hooks, MCP servers in single installable package
   - Marketplace-based distribution via GitHub repos

3. **Decision #24: Distribution Strategy**
   - Distribute as Claude Code plugin
   - Users install via `/plugin marketplace add` + `/plugin install`
   - Plugin contains workflow tools (skills, commands, hooks)
   - `/init` only handles per-project config

4. **Decision #25: Migration Strategy**
   - Detect-and-adapt based on project state
   - Four scenarios: greenfield, existing without Beads, existing with Beads, already configured
   - Warn (don't auto-fix) on Beads branch mismatch
   - Coexist with existing Beads issues

5. **Updated Plugin Structure**
   - Aligned with Claude Code plugin conventions
   - `.claude-plugin/plugin.json` manifest
   - `commands/` directory (not `.claude/commands/`)
   - Team auto-install via `.claude/settings.json`

### Key Decisions from Session 5

**Why Claude Code plugin distribution:**

- Native support for skills, commands, hooks
- Single install command for users
- Centralized updates (no copying files to each project)
- Team auto-install capability

**Why detect-and-adapt for migration:**

- Jack has 10-15 existing Express apps
- Each may be in different state
- One `/init` command handles all scenarios
- Warns but doesn't auto-fix risky situations

**Why warn (not fix) on Beads branch mismatch:**

- Migrating Beads branches is risky
- User knows their CI/CD setup best
- Explicit choice avoids accidental deployment triggers

---

## Overall Project Status

### Planning Phase: Complete

25 design decisions documented. All questions resolved.

### Next Steps

1. Start implementation
2. Begin with `init` command (foundation)
3. Then build in workflow order

**Key Files:**

- `DESIGN_DECISIONS.md` - All architectural decisions
- `OPEN_QUESTIONS.md` - All resolved (historical reference)
- `PROJECT_BRIEF.md` - Quick reference
- `CONVERSATION_CONTEXT.md` - This file

### Jack's Preferences Reinforced

- Values safety (include worktree for validation)
- Wants deterministic execution for critical paths
- Prefers efficiency (detect-and-confirm over Q&A)
- Clean separation (separate config file)
- Flexible patterns (skill-invokes-command)

---
