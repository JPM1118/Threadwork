# Beads-Backed Planning Skill

Create a structured implementation plan using Beads as the source of truth. The plan becomes an epic with tasks that persist across sessions and conversation compaction.

## When to Use This Skill

Use this skill when:

- You have a clear understanding of what to build (from brainstorming or a design doc)
- A feature branch/worktree is set up
- You're ready to break work into implementable tasks

## Prerequisites

1. Threadwork initialized (`.threadwork.yaml` exists)
2. Beads initialized (`bd --no-daemon status` works)
3. A design doc or clear problem statement

## Core Principle: Beads is Source of Truth

**The plan IS the Beads structure.** Markdown is generated for human review but can always be regenerated from Beads. This ensures:

- Plans survive conversation compaction
- Dependencies are queryable with `bd ready`
- Progress persists across sessions

## Skill Workflow

### Step 1: Understand the Feature

Review the design doc or problem statement. Identify:

- The main goal (this becomes the epic)
- Discrete, implementable pieces (these become tasks)
- Dependencies between pieces

### Step 2: Create the Epic

```bash
bd --no-daemon create \
  --type epic \
  --title "Feature: {Feature Name}" \
  --description "{Why this feature exists, the problem it solves}" \
  --design "{High-level approach, key decisions}" \
  --acceptance "{What 'done' looks like for the whole feature}"
```

Capture the epic ID (e.g., `bd-a3f`) for linking tasks.

### Step 3: Break Down Into Tasks

For each discrete piece of work, create a task. Tasks should be:

- **Implementable in one session** (roughly 1-4 hours of work)
- **Independently testable** (has clear acceptance criteria)
- **Ordered by dependency** (can't do task 3 without task 2)

**Task fields:**

| Field | Purpose | Content |
|-------|---------|---------|
| `title` | Short identifier | "Task 1: Set up JWT middleware" |
| `description` | WHY (context) | Problem this task addresses |
| `design` | WHAT to build | Files to create/modify, behavior, test cases |
| `acceptance` | Done criteria | Specific, testable outcomes |
| `parent` | Links to epic | The epic ID |
| `blocked-by` | Dependencies | Previous task ID (linear chain initially) |

### Step 4: Create Tasks in Beads

Create tasks in order, linking each to the previous:

```bash
# Task 1 (no blocker - ready immediately)
bd --no-daemon create \
  --type task \
  --title "Task 1: {Task Name}" \
  --description "{Why this task}" \
  --design "{What to build - files, behavior, tests}" \
  --acceptance "{Done criteria}" \
  --parent {epic-id}

# Task 2 (blocked by Task 1)
bd --no-daemon create \
  --type task \
  --title "Task 2: {Task Name}" \
  --description "{Why}" \
  --design "{What}" \
  --acceptance "{Criteria}" \
  --parent {epic-id} \
  --blocked-by {task-1-id}

# Continue for remaining tasks...
```

**Important:** Use linear dependencies initially. `bd ready` should return exactly one task at a time.

### Step 5: Generate Plan Markdown

Create a human-readable plan document from the Beads structure.

**Filename:** `docs/plans/YYYY-MM-DD-{feature-slug}-plan.md`

**Template:**

```markdown
# {Feature Name} - Implementation Plan

**Epic:** {epic-id}
**Created:** {YYYY-MM-DD}
**Status:** Planning

## Overview

{Description from epic}

## Task Overview

```

Epic: {epic-id} ({Feature Name})
├── Task 1: {name} ({task-1-id}) - ready
├── Task 2: {name} ({task-2-id}) - blocked by {task-1-id}
├── Task 3: {name} ({task-3-id}) - blocked by {task-2-id}
└── Task 4: {name} ({task-4-id}) - blocked by {task-3-id}

```

## Tasks

### Task 1: {Task Name} ({task-1-id})
**Status:** ready
**Blocked by:** none

**Description:**
{From description field}

**What to Build:**
{From design field}

**Acceptance Criteria:**
{From acceptance field}

---

### Task 2: {Task Name} ({task-2-id})
**Status:** blocked
**Blocked by:** {task-1-id}

{... same structure ...}

---

{Continue for all tasks}

## Validation Commands

After all tasks complete, verify with:
- `{test command}`
- `{build command}`
- `{manual verification steps}`

---
*Generated from Beads. Regenerate with: `bd --no-daemon show {epic-id} --full`*
```

### Step 6: Present for Review

Show the user:

1. The ASCII task tree
2. Key details of each task
3. The generated markdown file location

Ask for approval before proceeding to execution.

### Step 7: Handle Feedback

If the user wants changes:

1. Update the relevant Beads issues
2. Regenerate the markdown
3. Present again for approval

```bash
# Update a task
bd --no-daemon edit {task-id} --design "{updated design}"

# Regenerate markdown by reading from Beads
bd --no-daemon show {epic-id} --children
```

## Task Design Guidelines

### Good Task Breakdown

Each task should specify in the `design` field:

- **Files to create/modify** (be specific)
- **Expected behavior** (what it should do)
- **Test cases** (what tests to write)

**DO NOT** include TDD steps (RED-GREEN-REFACTOR) in the design field. The `beads-tdd-execution` skill provides those instructions.

### Example Task Design

```
Files:
- Create src/middleware/jwt.ts
- Update src/routes/index.ts to use middleware

Behavior:
- Validate JWT tokens from Authorization header
- Reject requests without valid tokens (401)
- Pass decoded user to request context

Test Cases:
- Valid token passes through
- Missing token returns 401
- Expired token returns 401
- Invalid signature returns 401
```

### Task Size

- **Too small:** "Add import statement" - combine with related work
- **Too large:** "Implement entire auth system" - break into pieces
- **Just right:** "Create JWT validation middleware with tests"

## Error Handling

| Error | Response |
|-------|----------|
| Beads not initialized | "Run `/init` first to set up Threadwork" |
| Epic creation fails | Report error, suggest checking `bd` output |
| Task creation fails mid-way | Leave partial state, report what succeeded |
| Plan file already exists | Ask: overwrite, use different name, or abort |

## Important Constraints

- **Beads is source of truth** - markdown is regenerable
- **One issue per task** - not per step
- **Linear dependencies initially** - `bd ready` returns one task
- **Always use `bd --no-daemon`**
- **Don't include TDD steps in tasks** - that's a separate skill

## Example Session

```
User: Create a plan for implementing JWT authentication based on our design doc

Claude: I'll create a Beads-backed plan for JWT authentication.

[Creates epic]
Epic created: bd-a3f "Feature: JWT Authentication"

[Creates tasks]
Task 1: bd-b4c "Set up JWT middleware" (ready)
Task 2: bd-d5e "Create login endpoint" (blocked by bd-b4c)
Task 3: bd-f6g "Create logout endpoint" (blocked by bd-d5e)
Task 4: bd-h7i "Add token refresh" (blocked by bd-f6g)

[Generates markdown]
Plan saved to: docs/plans/2025-01-15-jwt-auth-plan.md

Task Overview:
Epic: bd-a3f (JWT Authentication)
├── Task 1: Set up JWT middleware (bd-b4c) - ready
├── Task 2: Create login endpoint (bd-d5e) - blocked
├── Task 3: Create logout endpoint (bd-f6g) - blocked
└── Task 4: Add token refresh (bd-h7i) - blocked

Would you like to review the full plan or proceed to implementation?
```
