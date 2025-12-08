# Subagent-Driven Development Skill

Execute implementation plans using independent subagents per task with automated code review between tasks.

## Core Principle

**FRESH SUBAGENT PER TASK**

Each task gets a new subagent. This prevents context pollution and ensures focused execution.

## When to Use This Skill

Use subagent-driven development when:
- Staying in the current session for continuous progress
- Tasks are mostly independent
- You want automated quality gates between tasks
- Orchestrating work rather than implementing directly

## When NOT to Use This Skill

Don't use when:
- Tasks require heavy context from previous tasks
- You're the one implementing (use beads-tdd-execution directly)
- Tasks are tiny (overhead not worth it)
- You need real-time human feedback between tasks

## Prerequisites

1. Beads-backed plan exists with ready tasks
2. You're acting as orchestrator
3. Tasks are well-defined with clear acceptance criteria

## The Subagent Development Flow

```
┌─────────────────────────────────────────────────────────────┐
│              Subagent-Driven Development Flow                │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  For each task:                                             │
│                                                             │
│  1. GET READY TASK                                          │
│     ↓   bd ready → task-id                                  │
│                                                             │
│  2. SET IN PROGRESS                                         │
│     ↓   bd edit --status in_progress                        │
│                                                             │
│  3. DISPATCH SUBAGENT                                       │
│     ↓   Task tool → implementation subagent                 │
│                                                             │
│  4. RECEIVE REPORT                                          │
│     ↓   Subagent returns completion report                  │
│                                                             │
│  5. RUN CODE REVIEW                                         │
│     ↓   Dispatch code-reviewer subagent                     │
│                                                             │
│  6. HANDLE REVIEW RESULTS                                   │
│     ↓   Fix issues if needed (dispatch fix subagent)        │
│                                                             │
│  7. CLOSE TASK                                              │
│     ↓   bd close with evidence                              │
│                                                             │
│  Repeat for next task                                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Step 1: Get Ready Task

```bash
bd --no-daemon ready
```

Returns the next task ID to work on.

## Step 2: Set Task In Progress

```bash
bd --no-daemon edit {task-id} --status in_progress
bd --no-daemon edit {task-id} --notes "Dispatching implementation subagent..."
```

## Step 3: Dispatch Implementation Subagent

Use the Task tool to spawn an implementation subagent:

```
Use the Task tool with:

Prompt: "Implement task {task-id} from epic {epic-id}.

1. Read the task: bd --no-daemon show {task-id}
2. Use the beads-tdd-execution skill to implement it
3. Follow RED-GREEN-REFACTOR strictly
4. Update task notes with progress

When complete, report:
- What was implemented
- Files created/modified
- Test results (exact counts)
- Any discoveries or concerns

CRITICAL RULES:
- Do NOT create new issues - report discoveries to me
- Do NOT change task status - I handle lifecycle
- Do NOT skip tests - RED before GREEN
- Always use bd --no-daemon
"
```

## Step 4: Receive Completion Report

The subagent returns a report like:

```
Task {task-id} COMPLETE

Implemented:
- Created src/middleware/jwt.ts
- Modified src/routes/index.ts
- Created src/middleware/__tests__/jwt.test.ts

Test Results:
- New tests: 5/5 passed
- Full suite: 42/42 passed

Files Changed:
- src/middleware/jwt.ts (new, 87 lines)
- src/routes/index.ts (modified, +3 lines)
- src/middleware/__tests__/jwt.test.ts (new, 124 lines)

Discoveries:
- Token refresh logic may need separate task
- Found inconsistent error codes in auth module
```

## Step 5: Run Code Review

Dispatch a code-reviewer subagent:

```
Use the Task tool with:

Prompt: "Review the code changes for task {task-id}.

Get the diff:
git diff HEAD~1

Focus on:
1. Correctness - Does it match the task requirements?
2. Security - Any vulnerabilities?
3. Test coverage - Are changes adequately tested?
4. Maintainability - Is the code clean?

Categorize issues as:
- CRITICAL: Must fix before proceeding
- IMPORTANT: Should fix before next task
- MINOR: Can defer

Return specific issues with file:line references."
```

## Step 6: Handle Review Results

### If Review Passes (No CRITICAL or IMPORTANT issues)

```bash
bd --no-daemon edit {task-id} --notes "
IMPLEMENTATION: Complete
TESTS: 42/42 passed
REVIEW: Passed (0 critical, 0 important, 1 minor deferred)
"
```

Proceed to Step 7.

### If Review Finds Issues

Dispatch a fix subagent:

```
Use the Task tool with:

Prompt: "Fix the code review issues for task {task-id}.

Issues to fix:
1. [CRITICAL] SQL injection in src/db/query.ts:45
   → Use parameterized queries
2. [IMPORTANT] Missing null check in src/api/handler.ts:23
   → Add validation before accessing property

ONLY fix these specific issues. Do not:
- Refactor unrelated code
- Add new features
- Create new issues

After fixing, run full test suite and report results."
```

After fix subagent completes, run code review again.

### Review Failure Loop

```
Review → Issues Found → Fix Subagent → Review Again
         ↑                              ↓
         └──────────────────────────────┘

After 3 cycles: STOP and escalate to human
```

## Step 7: Close Task

Only close after verification:

```bash
bd --no-daemon close {task-id} --reason "
Complete. Implementation verified.
- Tests: 42/42 passed
- Review: Passed after 1 fix cycle
- Files: jwt.ts, jwt.test.ts, index.ts
"
```

## Subagent Prompting Guidelines

### Be Specific

```
❌ WRONG: "Implement the auth feature"
✓ RIGHT: "Implement task bd-abc. Read with: bd show bd-abc"
```

### Include Constraints

```
✓ "Do NOT create new issues"
✓ "Do NOT change task status"
✓ "Always use bd --no-daemon"
✓ "Report exact test counts"
```

### Request Structured Output

```
✓ "Report: What implemented, test results, files changed"
✓ "Categorize issues as CRITICAL/IMPORTANT/MINOR"
✓ "Include file:line for each issue"
```

## Handling Discoveries

When subagents report discoveries:

```
Subagent: "Discovered: Rate limiting not implemented (suggest: new task)"
```

As orchestrator, you decide:

1. **Add to plan** (if significant):
   ```bash
   bd --no-daemon create --type task --title "Add rate limiting" \
     --parent {epic-id} --description "Discovered during JWT implementation"
   ```

2. **Note for later** (if minor):
   ```bash
   bd --no-daemon edit {epic-id} --notes "DISCOVERY: Consider rate limiting (minor)"
   ```

3. **Ignore** (if not relevant to this epic)

**Key Rule:** Subagents NEVER create issues themselves. They report. Orchestrator decides.

## Quality Gates

Between each task, ensure:

| Gate | Check |
|------|-------|
| Tests pass | Full suite green |
| Review passes | No CRITICAL/IMPORTANT issues |
| Task documented | Notes capture what was done |
| Evidence captured | Specific test counts, not assumptions |

## Batching with Subagents

For efficiency, you can batch tasks:

```
Batch 1: Tasks 1-3
- Dispatch subagent for Task 1
- Wait for completion
- Code review
- Close Task 1
- Repeat for Tasks 2-3
- Report batch results
- Get feedback
- Continue to Batch 2
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Subagent fails to complete | Dispatch new subagent with more context |
| Subagent creates issues | Ignore the issues, document the violation |
| Subagent goes off-task | Stop it, dispatch new subagent with stricter prompt |
| Fix subagent can't fix | After 2 attempts, escalate to human |
| Review keeps failing | After 3 cycles, escalate to human |

## Integration with Beads

Orchestrator maintains task lifecycle in Beads:

```bash
# Only orchestrator changes status
bd --no-daemon edit {task-id} --status in_progress
bd --no-daemon close {task-id} --reason "..."

# Subagents only update notes
bd --no-daemon edit {task-id} --notes "Progress: ..."
```

## Example Session

```
Orchestrator: Executing plan for JWT Authentication (bd-epic-123)

[Task 1: bd-abc "JWT Middleware"]
- Dispatching implementation subagent...
- Subagent complete: 5/5 tests passing
- Dispatching code review subagent...
- Review: 1 IMPORTANT issue (null check)
- Dispatching fix subagent...
- Fix complete: 5/5 tests passing
- Dispatching re-review...
- Review: PASSED
- Closing task bd-abc

[Task 2: bd-def "Login Endpoint"]
- Dispatching implementation subagent...
...

Progress: 2/4 tasks complete
```
