# Executing Plans Skill

Execute Beads-backed implementation plans with controlled, staged implementation and review checkpoints between batches.

## Core Principle

**STAGED EXECUTION WITH CHECKPOINTS**

Don't execute an entire plan at once. Work in batches with review between each batch.

## When to Use This Skill

Use this skill when:

- You have a Beads-backed plan ready for implementation
- Multiple tasks need to be executed in sequence
- You want structured progress with quality gates

## Prerequisites

1. A Beads epic with tasks exists
2. At least one task is ready (`bd ready` returns a task)
3. Plan has been reviewed and approved

## The Five-Step Execution Process

```
┌─────────────────────────────────────────────────────────────┐
│                  Plan Execution Flow                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Step 1: LOAD PLAN                                          │
│     ↓    Read epic and all tasks from Beads                 │
│                                                             │
│  Step 2: REVIEW CRITICALLY                                  │
│     ↓    Verify plan still makes sense before starting      │
│                                                             │
│  Step 3: EXECUTE BATCH                                      │
│     ↓    Work on 3 tasks (typical batch size)               │
│                                                             │
│  Step 4: REPORT RESULTS                                     │
│     ↓    Summarize what was done, any issues                │
│                                                             │
│  Step 5: INCORPORATE FEEDBACK                               │
│     ↓    Adjust approach based on review                    │
│                                                             │
│  Repeat Steps 3-5 until plan complete                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Step 1: Load the Plan

Read the full plan from Beads:

```bash
# Get epic overview
bd --no-daemon show {epic-id}

# Get all tasks
bd --no-daemon show {epic-id} --children

# See what's ready
bd --no-daemon ready
```

Create a mental map:

- Total number of tasks
- Dependencies between tasks
- Current progress (any tasks already done?)
- What's blocked and why

## Step 2: Review Critically

Before executing, verify the plan still makes sense:

### Critical Review Checklist

- [ ] **Is the goal still valid?** (requirements may have changed)
- [ ] **Are the tasks in the right order?** (dependencies correct)
- [ ] **Is each task clearly defined?** (know what "done" means)
- [ ] **Are there obvious gaps?** (missing steps)
- [ ] **Are there unnecessary tasks?** (can skip anything)

### If Issues Found

```bash
# Update the plan in Beads
bd --no-daemon edit {task-id} --design "Updated: {new design}"

# Or add a new task if something's missing
# (Only orchestrator creates tasks - report to human if you're a subagent)
```

### Document Your Review

```bash
bd --no-daemon edit {epic-id} --notes "
CRITICAL REVIEW COMPLETE:
- Plan validated
- No changes needed (or: Updated task 3 to include X)
- Ready to execute
"
```

## Step 3: Execute Batch

### Batch Size

**Standard batch: 3 tasks**

Why 3?

- Large enough to make progress
- Small enough to catch issues early
- Allows course correction between batches

Adjust batch size if:

- Tasks are very small → increase to 4-5
- Tasks are complex → decrease to 1-2
- High risk changes → decrease to 1

### For Each Task in Batch

1. **Get the ready task:**

   ```bash
   bd --no-daemon ready
   ```

2. **Use beads-tdd-execution skill:**
   - Read task details
   - RED: Write failing test
   - GREEN: Implement
   - REFACTOR: Clean up

3. **Use verification-before-completion skill:**
   - Run all tests
   - Verify with evidence
   - Document in notes

4. **Use code-review skill:**
   - Dispatch review subagent
   - Address feedback
   - Document in notes

5. **Close the task (if orchestrator):**

   ```bash
   bd --no-daemon close {task-id} --reason "Complete. Tests: 42/42 passed. Review: passed."
   ```

### Stopping Points

STOP the batch if you encounter:

| Situation | Action |
|-----------|--------|
| Missing dependency | Report blocker, stop batch |
| Test failures you can't fix | Use systematic-debugging skill, may need to stop |
| Unclear requirements | Ask for clarification, stop batch |
| Design flaw discovered | Report to orchestrator, stop batch |
| Security concern | Flag immediately, stop batch |

## Step 4: Report Results

After each batch, report:

```
BATCH COMPLETE: Tasks 1-3 of 8
==================

Completed:
- Task 1 (bd-abc): JWT middleware ✓
  - Tests: 12/12 passed
  - Review: Passed

- Task 2 (bd-def): Login endpoint ✓
  - Tests: 8/8 passed
  - Review: Passed (1 minor deferred)

- Task 3 (bd-ghi): Logout endpoint ✓
  - Tests: 6/6 passed
  - Review: Passed

Issues Encountered:
- None / or list any issues

Discoveries:
- Token refresh logic more complex than expected
- Suggest adding task for rate limiting

Next Batch:
- Tasks 4-6 ready to execute

Awaiting feedback before continuing.
```

## Step 5: Incorporate Feedback

Wait for feedback before starting next batch.

### Feedback Types

| Feedback | Action |
|----------|--------|
| "Continue" | Proceed with next batch |
| "Adjust task X" | Update task in Beads, then continue |
| "Add new task" | Orchestrator adds task, update plan |
| "Stop and review" | Pause, discuss approach |
| "Change approach" | Significant replanning needed |

### Updating Based on Feedback

```bash
# If task needs adjustment
bd --no-daemon edit {task-id} --design "Updated: {changes from feedback}"

# If new discovery needs tracking
bd --no-daemon edit {epic-id} --notes "FEEDBACK: Adding task for rate limiting"
```

## Intelligent Stopping

### When to Stop Mid-Batch

1. **Blocking Dependency**

   ```
   Task 3 requires config changes that affect other services.
   Stopping to discuss scope before proceeding.
   ```

2. **Test Failures**

   ```
   Test suite has 5 failures after Task 2.
   Need debugging before continuing.
   ```

3. **Design Flaw**

   ```
   Discovered that current approach won't scale.
   Need to revisit architecture before more tasks.
   ```

4. **Scope Creep**

   ```
   Task 4 is much larger than estimated.
   Should break into subtasks before continuing.
   ```

### What NOT to Do When Stopping

❌ Don't abandon work in broken state
❌ Don't leave uncommitted changes
❌ Don't skip updating Beads notes
❌ Don't continue hoping issues resolve themselves

✓ Commit what works
✓ Update Beads with current state
✓ Document the blocker clearly
✓ Request specific help needed

## Execution Modes

### Mode A: Direct Execution (You Do the Work)

When you're the one implementing:

- Execute tasks directly using TDD skill
- Request code review via code-review skill
- Move to next task after review passes

### Mode B: Subagent Dispatch (Delegated Execution)

When delegating to subagents:

- Use subagent-driven-development skill
- Dispatch one subagent per task
- Receive completion reports
- Run code review between tasks

## Integration with Beads

Keep Beads updated throughout execution:

```bash
# At batch start
bd --no-daemon edit {epic-id} --notes "Starting batch 2: tasks 4-6"

# During execution
bd --no-daemon edit {task-id} --notes "IN PROGRESS: Implementing..."

# At task completion
bd --no-daemon close {task-id} --reason "Complete. Evidence: ..."

# At batch end
bd --no-daemon edit {epic-id} --notes "Batch 2 complete. 6/8 tasks done."
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Task has no ready tasks | Check dependencies, may need to resolve blockers |
| Task design is unclear | Ask for clarification before attempting |
| Tests fail repeatedly | Use systematic-debugging, may need to stop batch |
| Review keeps failing | After 3 cycles, escalate to human |
| Plan becomes obsolete | Stop, request re-planning |
