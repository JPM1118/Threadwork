# Beads TDD Execution Skill

Execute a single task from a Beads-backed plan using Test-Driven Development (RED-GREEN-REFACTOR flow).

## When to Use This Skill

Use this skill when:
- There's a task ready for implementation (`bd ready` returns a task)
- You're implementing work from a Beads-backed plan
- The task has clear acceptance criteria and design

## Who Uses This Skill

This skill is used by:
- **Subagents** dispatched by the orchestrator to implement tasks
- **The main agent** when working directly on a task

**Key constraint:** If you're a subagent, you NEVER create new issues. Report discoveries back to the orchestrator.

## Prerequisites

1. Threadwork initialized
2. A Beads-backed plan exists with tasks
3. At least one task is ready (`bd ready` returns a task ID)

## The TDD Flow: RED → GREEN → REFACTOR

### Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    TDD Execution Flow                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. READ TASK         bd --no-daemon show {task-id}         │
│         ↓                                                   │
│  2. RED              Write failing test                     │
│         ↓             Run test → confirm it fails           │
│  3. GREEN            Write minimal implementation           │
│         ↓             Run test → confirm it passes          │
│  4. REFACTOR         Clean up code                          │
│         ↓             Run test → confirm still passes       │
│  5. NOTES            Update progress in Beads               │
│         ↓                                                   │
│  6. REPORT           Report completion to orchestrator      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Skill Workflow

### Step 1: Get the Ready Task

```bash
# Find what's ready to work on
bd --no-daemon ready
```

This returns the task ID of the next task to implement.

### Step 2: Read the Task Details

```bash
bd --no-daemon show {task-id}
```

Understand:
- **Description** - Why this task exists
- **Design** - What to build (files, behavior, test cases)
- **Acceptance** - How to know it's done

### Step 3: RED - Write Failing Tests

Based on the test cases in the design field:

1. **Create test file(s)** for the functionality
2. **Write test cases** that capture the expected behavior
3. **Run the tests** - they MUST fail

```bash
# Run tests (adjust command for your project)
npm test
# or
pytest
# or
go test ./...
```

**The tests must fail.** If they pass, either:
- The functionality already exists (update your understanding)
- The tests aren't testing the right thing (fix them)

**Update notes with RED status:**
```bash
bd --no-daemon edit {task-id} --notes "RED: Tests written and failing as expected. Tests: {list of test names}"
```

### Step 4: GREEN - Write Minimal Implementation

Write the **minimum code** to make the tests pass:

1. **Create/modify files** as specified in the design
2. **Implement the functionality** - just enough to pass tests
3. **Run the tests** - they MUST pass

```bash
npm test
```

**The tests must pass.** If they fail:
- Debug the implementation
- Don't add more tests (that's a different RED phase)

**Update notes with GREEN status:**
```bash
bd --no-daemon edit {task-id} --notes "GREEN: All tests passing (X/X). Implementation complete."
```

### Step 5: REFACTOR - Clean Up

Now that tests pass, improve the code quality:

1. **Remove duplication**
2. **Improve naming**
3. **Simplify logic**
4. **Run tests after each change** - they must keep passing

```bash
npm test
```

**Important:** Don't add new functionality during refactor. If you discover needed changes, note them for the orchestrator.

**Update notes with REFACTOR status:**
```bash
bd --no-daemon edit {task-id} --notes "REFACTOR: Code cleaned up. All tests still passing."
```

### Step 6: Verify Acceptance Criteria

Check each acceptance criterion from the task:

```bash
bd --no-daemon show {task-id}
```

For each criterion:
- [ ] Criterion met? Run the relevant test/command
- [ ] Edge cases handled?
- [ ] Error cases handled?

### Step 7: Report Completion

**If you're a subagent**, report back to the orchestrator:

```
Task {task-id} Complete:
- Implemented: {what was built}
- Tests: {X/X passing}
- Files modified: {list}

Discoveries (if any):
- {discovery 1}: {suggested action}
- {discovery 2}: {suggested action}
```

**If you're the main agent**, proceed to code review or next task.

## What to Do When Things Go Wrong

### Tests Won't Pass

1. Check the test is correct (testing the right behavior)
2. Check the implementation matches the design
3. Debug systematically
4. If stuck after reasonable effort, note the blocker:

```bash
bd --no-daemon edit {task-id} --notes "BLOCKED: Cannot get test X to pass. Issue: {description}. Need help with: {specific question}"
```

### Discovered Additional Work

**Never create issues yourself.** Instead, note discoveries:

```bash
bd --no-daemon edit {task-id} --notes "DISCOVERY: Found that {X} also needs {Y}. Recommend: {action}"
```

Report to orchestrator who will decide whether to create new issues.

### Design Unclear

If the design field doesn't give enough information:

1. Check related tasks for context
2. Check the epic description
3. Make a reasonable assumption and document it:

```bash
bd --no-daemon edit {task-id} --notes "ASSUMPTION: Design unclear on X, assuming Y because Z"
```

### Out of Scope Work Needed

If you discover the task requires changes outside its scope:

1. Complete what's in scope
2. Document the dependency
3. Report to orchestrator

**Don't** expand the task scope yourself.

## Notes Format Convention

Use structured notes to make handoff clear:

```
RED: Tests written - test_login_success, test_login_invalid_password, test_login_missing_user
GREEN: All 3 tests passing. Created src/auth/login.ts, modified src/routes/auth.ts
REFACTOR: Extracted password validation to helper function
COMPLETE: All acceptance criteria met

DISCOVERIES:
- Auth module uses inconsistent error codes (suggest: standardization task)
- No rate limiting on login endpoint (suggest: security task)
```

## Error Handling

| Situation | Response |
|-----------|----------|
| No ready tasks | "No tasks ready. Check `bd --no-daemon show {epic-id} --children` for blockers" |
| Task already in progress | Check notes, continue from where left off |
| Tests framework not set up | Note as blocker, suggest setup task |
| Beads command fails | Report specific error, check `bd --no-daemon status` |

## Important Constraints

- **Always use `bd --no-daemon`**
- **Subagents NEVER create issues** - report discoveries instead
- **One task at a time** - don't jump ahead
- **Tests must fail before implementation** - that's the RED in TDD
- **Don't add functionality during refactor** - only clean up
- **Document assumptions** - future sessions need context

## Example Session

```
Orchestrator: Implement Task 1 (bd-b4c) from epic bd-a3f.
              Use the beads-tdd-execution skill.

Subagent: [Reads task]
bd --no-daemon show bd-b4c

Task: Set up JWT middleware
Design: Create src/middleware/jwt.ts, validate tokens, return 401 for invalid
Acceptance: Valid tokens pass, invalid/missing tokens get 401

[RED phase]
Creating test file: src/middleware/__tests__/jwt.test.ts
- test: valid token passes
- test: missing token returns 401
- test: expired token returns 401

Running tests... 3 failing (as expected)

[GREEN phase]
Creating: src/middleware/jwt.ts
Implementing JWT validation...

Running tests... 3 passing ✓

[REFACTOR phase]
Extracting token parsing to helper function
Running tests... 3 passing ✓

[Complete]
Task bd-b4c Complete:
- Implemented: JWT validation middleware
- Tests: 3/3 passing
- Files: src/middleware/jwt.ts (new), src/middleware/__tests__/jwt.test.ts (new)

Discoveries:
- No token refresh logic exists (suggest: may need task for this)
```
