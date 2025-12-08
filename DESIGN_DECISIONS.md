# Threadwork: Design Decisions

> **Status:** Planning Phase  
> **Last Updated:** 2025-12-07  
> **Participants:** Jack, Claude

## Project Goal

Create **Threadwork**, a development workflow plugin for Claude Code inspired by:

- **Superpowers** (obra/superpowers): Structured agentic coding workflow with skills
- **Beads** (steveyegge/beads): Persistent memory and issue tracking for agents

Threadwork is a standalone plugin - not a fork or extension of either project.

## Core Concept

Threadwork provides the **workflow** (brainstorm → plan → execute) with **persistent memory** (task tracking across sessions and compaction events via Beads).

---

## Decisions Made

### 1. Task Granularity

**Decision:** One Beads issue per Threadwork "task"

- Tasks contain multiple steps (write test, run test, implement, etc.)
- Steps live inside the task's `design` field
- Matches subagent dispatch model (one subagent per task)
- Keeps issue count manageable

**Rejected alternatives:**

- One issue per step (too granular, ~5x more issues)
- Hybrid with steps as checklist (less queryable)

---

### 2. Issue Creation Timing

**Decision:** Create Beads issues during planning skill

- The plan IS the Beads structure (epic + tasks)
- No separate markdown plan file as source of truth
- `bd show <epic>` displays the full plan

**Rejected alternatives:**

- Create after plan approval (extra step)
- Create at execution time (loses dependency graph upfront)

---

### 3. Human Review Format

**Decision:** Generate markdown preview from Beads

- Beads is source of truth (persistent, queryable, dependency-aware)
- Markdown artifact generated for human review (familiar format)
- Markdown can be regenerated anytime from Beads state
- Design docs still saved to `docs/plans/` for git history

**Flow:**

```text
beads-backed-planning:
  1. Creates epic + tasks in Beads
  2. Generates docs/plans/YYYY-MM-DD-<feature>-plan.md from Beads
  3. Shows user the markdown for review
  4. If user requests changes → update Beads → regenerate markdown
```

---

### 4. Task Dependencies

**Decision:** Linear chain to start, richer dependencies as future enhancement

**Initial implementation:**

```text
Epic: bd-a3f
├── Task 1 (ready)
├── Task 2 (blocked by Task 1)
├── Task 3 (blocked by Task 2)
└── Task 4 (blocked by Task 3)
```

- `bd ready` always returns exactly one task
- Simple, predictable
- Matches sequential execution behavior

**Future enhancement:** Explicit dependencies based on actual relationships, enabling parallel execution.

---

### 5. Issue Field Mapping

**Decision:** Clear separation of concerns in Beads fields

| Field         | Purpose           | Content                         |
| ------------- | ----------------- | ------------------------------- |
| `title`       | Short identifier  | "Task 1: Set up JWT middleware" |
| `description` | WHY (immutable)   | Problem statement, context      |
| `design`      | WHAT to build     | Files, behavior, test cases     |
| `acceptance`  | Done criteria     | Testable outcomes               |
| `notes`       | Progress tracking | Session handoff, review results |
| `priority`    | Urgency           | 0-3 (0=critical)                |
| `type`        | Classification    | task/bug/feature/epic/chore     |

**Key insight:** TDD steps (RED-GREEN-REFACTOR) are NOT in the design field - they're provided by a separate skill.

---

### 6. TDD Execution

**Decision:** Separate `beads-tdd-execution` skill

- Task describes WHAT to build (files, behavior, test cases)
- Skill describes HOW to execute any task (RED-GREEN-REFACTOR flow)
- Avoids repeating TDD steps in every task's design field
- Single place to update if TDD process changes

**Subagent dispatch:**

```text
"Implement Task N from epic bd-xyz.
 Read the task with bd show.
 Use the beads-tdd-execution skill to implement it."
```

---

### 7. Execution Ownership Model

**Decision:** Orchestrator owns lifecycle, subagent owns work+notes

| Actor            | Responsibilities                                                                                       |
| ---------------- | ------------------------------------------------------------------------------------------------------ |
| **Orchestrator** | Pick task from `bd ready`, set status to `in_progress`, dispatch subagent, run code review, close task |
| **Subagent**     | Read task with `bd show`, implement using TDD skill, update notes with progress, report completion     |

**Key constraint:** Subagent does NOT change status or close tasks.

---

### 8. Session Continuity

**Decision:** Auto-detect and report in-progress work at session start

**Session start behavior:**

```text
1. Check bd for in_progress work
2. Proactively report: "I see you have JWT Auth in progress. Tasks 1-2 done, Task 3 ready. Want to continue?"
3. User can continue or ignore and do something else
```

- Framed as information, not pressure
- Works across compaction events (Beads persists, conversation doesn't)

---

### 9. Discovered Work Handling

**Decision:** Subagent reports, orchestrator decides

**Firm principle:** Subagents NEVER create issues.

**Flow:**

```text
Subagent completion report:
  Task 3 Complete:
  - Implemented login endpoint
  - Tests passing (5/5)
  
  Discoveries:
  - Auth module has inconsistent error handling (suggest: refactor)
  - Rate limiting not implemented (suggest: new task)

Orchestrator:
  - Reviews discoveries
  - Decides which become issues
  - Creates issues with discovered-from dependency
```

---

### 10. Code Review Integration

**Decision:** Review results captured in task notes

**Format:**

```text
COMPLETED: Login endpoint with tests (5/5 passing)
REVIEW 1: Failed - timing-safe compare (Critical)
FIX: Applied timing-safe compare, added regression test  
REVIEW 2: Passed
Minor deferred: extract validation helper
```

- Preserves review history
- Keeps issue count manageable
- Notes field tells full story of task

---

### 11. Code Review Failure Flow

**Decision:** Fix subagent dispatched; escalate to human after 3 failures

**Flow:**

1. Code review fails with Critical issue
2. Task stays open, notes updated with failure
3. Orchestrator dispatches fix subagent with specific instructions
4. Fix subagent is fresh instance (same type as original, different prompt)
5. Code review runs again
6. If fails 3 times → hard stop, escalate to human

**Fix subagent prompt:** Narrow scope, only the specific issues, file locations included.

---

### 12. Epic Closure Timing

**Decision:** After branch decision executed

- Epic represents full lifecycle including landing the code
- Closes when code is actually merged/PR'd/discarded

**Final notes capture outcome:**

```text
bd close <epic> --reason "Merged to main via PR #142. 5 tasks, 2 fix cycles."
```

or

```text
bd close <epic> --reason "Discarded - approach superseded by architectural change."
```

---

### 13. Beads Metadata Branch

**Decision:** Always use dedicated `beads-metadata` branch

**Rationale:** Existing repos have CI/CD triggers on dev/uat/main. Beads commits must never trigger deployments.

**Branch structure:**

```text
├── main          ← Protected, triggers prod deploy
├── uat           ← Protected, triggers UAT deploy  
├── dev           ← Protected, triggers dev deploy
├── feature/*     ← Developer feature branches
└── beads-metadata ← Beads-only, NO CI/CD triggers
```

**Configuration:**

```bash
bd init --branch beads-metadata
```

---

### 14. Feature Branch Base

**Decision:** Configurable via `.threadwork.yaml`, default to `dev`

**Configuration:**

```yaml
base_branch: dev
```

- Skill reads config and adapts
- Supports different branching strategies per project
- Default to `dev` if not specified (matches existing repos)

---

### 15. Plugin Structure

**Decision:** Standalone plugin with skills and commands

Threadwork is independent - inspired by Superpowers but not a fork or extension.

**Structure:**

```text
threadwork/
├── hooks/
│   ├── hooks.json
│   └── session-start.sh
├── .claude/
│   └── commands/
│       ├── init.md              ← Setup command
│       └── finish-and-close.md  ← Called by finishing skill
├── skills/
│   ├── brainstorming/SKILL.md
│   ├── worktree-setup/SKILL.md
│   ├── beads-backed-planning/SKILL.md
│   ├── beads-tdd-execution/SKILL.md
│   ├── beads-session-start/SKILL.md
│   └── finishing/SKILL.md
└── .threadwork.yaml             ← Generated by init
```

**Rejected alternatives:**

- Fork Superpowers (maintenance burden)
- Standalone with dependencies (complexity)

---

### 16. Configuration File

**Decision:** Separate `.threadwork.yaml` file

**Rationale:** Keep CLAUDE.md uncluttered; dedicated config is cleaner.

**Schema:**

```yaml
# Branching
base_branch: dev
branch_prefix: feature/

# Beads
beads_metadata_branch: beads-metadata

# Review
max_review_cycles: 3
```

**Rejected alternative:** Embed in CLAUDE.md

---

### 17. Init Implementation

**Decision:** Custom command with detect-and-confirm approach

**Rationale:** Init requires deterministic execution - skills can improvise, commands ensure completion.

**Flow:**

```text
$ claude /init

Detected:
  Base branch: dev (found dev/uat/main branches)
  Branch prefix: feature/ (matches existing feature/* branches)
  Beads: not initialized
  
Proposed config:
  base_branch: dev
  branch_prefix: feature/
  beads_metadata_branch: beads-metadata
  max_review_cycles: 3

Proceed with these settings? (Y/n/edit)
```

If `edit` → walk through each setting. Otherwise:

1. Write `.threadwork.yaml`
2. Run `bd init --branch beads-metadata`
3. Confirm success

**Rejected alternative:** Interactive question-by-question (slower for common case)

---

### 18. Skill-Invokes-Command Pattern

**Decision:** Skills can invoke commands for critical sequences

**Principle:**

- **Skills** handle judgment and context (what to do, when)
- **Commands** handle deterministic execution (exact steps, no improvisation)

**Application:**

- `finishing` skill assesses readiness, decides merge vs PR
- `finishing` skill invokes `finish-and-close` command for actual merge/cleanup/close

**Benefits:**

- Best of both worlds: contextual judgment + reliable execution
- Clear separation of concerns
- Reusable commands

---

### 19. Beads Daemon Mode

**Decision:** Always use `--no-daemon` mode for all `bd` commands

**Rationale:** The daemon provides convenience features (5-second debounce, socket RPC, auto-sync) that Threadwork doesn't need. Avoiding the daemon eliminates worktree path confusion issues entirely.

**Implementation:**

- All skills use `bd --no-daemon <command>`
- No conditional logic based on worktree detection
- Explicit `bd sync` when git integration needed

**What we give up:**

- 5-second write debounce (irrelevant - agents don't spam commands)
- Socket RPC performance (marginal - not latency sensitive)
- Auto-sync convenience (manual `bd sync` is fine)

**What we gain:**

- No worktree path confusion
- No stale daemon cache issues
- Simpler mental model
- Works identically in main checkout and worktrees

**Rejected alternatives:**

- Environment variable in worktrees (requires direnv, brittle)
- Detect-and-adapt per skill (complex, error-prone)
- Daemon in main checkout only (inconsistent behavior)

---

### 20. Session Start Hook

**Decision:** Custom SessionStart hook that injects Threadwork workflow guidance

**Purpose:** Bootstrap Claude with Threadwork's workflow, complementary to Beads' state injection via `bd prime`.

**What it does:**

1. Injects core workflow overview (brainstorm → worktree → plan → execute → finish)
2. Points Claude to skills for each phase
3. Reminds about key principles (TDD, subagents don't create issues, `--no-daemon`, etc.)

**What it doesn't do:**

- No state detection (Beads handles that via `bd prime`)
- No issue queries

**Implementation:**

```text
threadwork/
├── hooks/
│   ├── hooks.json           ← Hook registration
│   └── session-start.sh     ← Script that outputs context
```

**hooks.json:**

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|resume|clear|compact",
        "hooks": [
          {
            "type": "command",
            "command": "\"${CLAUDE_PLUGIN_ROOT}/hooks/session-start.sh\""
          }
        ]
      }
    ]
  }
}
```

**Output format:** JSON with `hookSpecificOutput.additionalContext` containing the workflow guide.

**Content to inject:**

- Threadwork workflow phases
- Which skill handles which phase  
- Key constraints (--no-daemon, subagents don't create issues, TDD)
- Pointer to read full skill when entering each phase

**Relationship to Beads:**

- Beads' `bd prime` handles state ("here's what's in progress")
- Threadwork's hook handles workflow ("here's how we work")
- Both run at session start, complementary purposes

---

### 21. Plan Markdown Template

**Decision:** Standardized template for generated plan documents

**Filename pattern:** `docs/plans/YYYY-MM-DD-<feature-slug>-plan.md`

**Include Beads IDs:** Yes - enables easy cross-reference with `bd show`

**Dependency visualization:** ASCII tree at top + detailed sections below

**Template:**

```markdown
#  - Implementation Plan

**Epic:** bd-xyz
**Created:** YYYY-MM-DD
**Status:** Planning | In Progress | Complete

## Overview


## Task Overview
Epic: bd-xyz (Feature Name)
├── Task 1: Set up JWT middleware (bd-a1b) - ready
├── Task 2: Create login endpoint (bd-c3d) - blocked
├── Task 3: Create logout endpoint (bd-e5f) - blocked
└── Task 4: Add token refresh (bd-g7h) - blocked

## Tasks

### Task 1:  (bd-xxx)
**Status:** ready | blocked | in_progress | closed
**Blocked by:** bd-yyy (if any)

**Description:**


**Acceptance Criteria:**
- [ ] Criterion 1
- [ ] Criterion 2

**Validation:**
Run `` - expect 

---
```

**Key elements:**

- Beads IDs throughout for traceability
- ASCII tree gives quick visual of structure
- Validation field: concrete command + expected outcome
- Checkboxes in acceptance criteria for human tracking

---

### 22. Error Handling

**Decision:** Fail fast, fail loud, leave recoverable state

Per-skill error handling with consistent conventions across all skills. Beads persistence means partial progress isn't lost to conversation compaction.

## Scenario 1: `bd` command not found

| Aspect         | Detail                                                                 |
| -------------- | ---------------------------------------------------------------------- |
| When           | Any skill tries to run `bd`                                            |
| Detection      | Command not found / non-zero exit                                      |
| Response       | Stop immediately                                                       |
| Message        | "Beads CLI (`bd`) not found. Install with: `npm install -g @beads/bd`" |
| Check location | `init` command (fail early at setup)                                   |

## Scenario 2: Beads not initialized

| Aspect    | Detail                                                           |
| --------- | ---------------------------------------------------------------- |
| When      | Skills run `bd show`, `bd ready`, etc. before `bd init`          |
| Detection | `bd` errors with "not a beads repository"                        |
| Response  | Stop with guidance                                               |
| Message   | "Beads not initialized. Run `/init` first to set up Threadwork." |

## Scenario 3: Network/sync failure

| Aspect                    | Detail                                              |
| ------------------------- | --------------------------------------------------- |
| When                      | `bd sync` fails due to network/remote issues        |
| Detection                 | Non-zero exit from `bd sync`                        |
| Response                  | **Context-dependent**                               |
| During task execution     | Warn and continue (local state is fine, sync later) |
| During `finish-and-close` | Fail hard (sync is critical before merge)           |

## Scenario 4: Task creation fails mid-epic

| Aspect        | Detail                                                                                                  |
| ------------- | ------------------------------------------------------------------------------------------------------- |
| When          | Creating tasks 1-4, task 3 fails                                                                        |
| Partial state | Epic exists, tasks 1-2 exist, tasks 3-4 don't                                                           |
| Response      | Leave partial state, report what succeeded/failed                                                       |
| Rationale     | Beads is persistent and queryable; user can fix and continue, delete and retry, or proceed with partial |

**Rejected alternative:** Rollback (wasteful, hides real problem)

## Scenario 5: Worktree creation fails

| Aspect   | Detail                                                           |
| -------- | ---------------------------------------------------------------- |
| When     | `git worktree add` fails                                         |
| Causes   | Branch exists, path exists, dirty working directory, permissions |
| Response | Report specific git error, suggest remediation                   |
| State    | Clean (worktree creation is atomic - no partial state)           |

**Implementation pattern:** Each skill handles its own errors with these conventions. No shared error handling utility, but consistent behavior across skills.

---
## MVP Scope

### Commands

- [x] `init` - Setup config, initialize Beads

### Skills

- [ ] `brainstorming` - Explore problem space, produce design doc
- [ ] `worktree-setup` - Create feature branch + worktree from configured base
- [ ] `beads-backed-planning` - Create epic + tasks from design doc, generate plan markdown
- [ ] `beads-tdd-execution` - Execute a single task using TDD flow
- [ ] `finishing` - Assess readiness, invoke finish-and-close command

### Commands (invoked by skills)

- [ ] `finish-and-close` - Merge/cleanup, close epic in Beads

---

## Architecture Diagram

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                         Threadwork Workflow                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│        Threadwork handles:               Beads handles:                 │
│       ┌──────────────────┐              ┌──────────────────┐            │
│       │ • Brainstorming  │              │ • Epic/task list │            │
│       │ • Worktree setup │              │ • Dependencies   │            │
│       │ • Branch create  │              │ • Progress notes │            │
│       │ • TDD execution  │              │ • Ready queue    │            │
│       │ • Code review    │              │ • Git sync       │            │
│       │ • Merge/PR       │              │ • Session memory │            │
│       │ • Cleanup        │              │                  │            │
│       └──────────────────┘              └──────────────────┘            │
│                 │                                 │                     │
│                 └───────────────┬─────────────────┘                     │
│                                 │                                       │
│                                 ▼                                       │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                    Execution Flow                                │   │
│  │                                                                  │   │
│  │  0. /init              → .threadwork.yaml + bd init              │   │
│  │  1. brainstorming      → design doc (markdown)                   │   │
│  │  2. worktree-setup     → feature branch + worktree               │   │
│  │  3. beads-planning     → epic + tasks in Beads                   │   │
│  │  4. generate plan      → markdown from Beads for review          │   │
│  │  5. bd ready → work    → beads-tdd-execution skill               │   │
│  │  6. code review        → results in task notes                   │   │
│  │  7. finishing          → skill decides, command executes         │   │
│  │  8. close epic         → Beads                                   │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Reference Repositories

- **Superpowers:** <https://github.com/obra/superpowers> (inspiration)
- **Beads:** <https://github.com/steveyegge/beads> (dependency)

Both repos analyzed during planning sessions.
