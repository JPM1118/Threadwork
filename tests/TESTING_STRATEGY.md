# Threadwork Testing Strategy

This document outlines how to test Threadwork skills and commands.

## Testing Philosophy

Skills are markdown instructions interpreted by Claude. Traditional unit tests don't apply. Instead, we use:

1. **Static Validation** - Schema and syntax checking
2. **Pressure Testing** - Test skills under realistic agent pressure
3. **Manual E2E** - Human-verified end-to-end workflows

## Test Categories

### Category 1: Static Validation

Automated checks that can run in CI:

| Test | What It Validates |
|------|-------------------|
| Schema validation | `.threadwork.yaml` matches JSON Schema |
| Skill syntax | All SKILL.md files are valid markdown |
| Hook script | `session-start.sh` outputs valid JSON |
| Plugin manifest | `plugin.json` is valid |

### Category 2: Pressure Testing (TDD for Skills)

Based on Superpowers' approach: watch agents fail WITHOUT the skill, then verify they succeed WITH it.

**The Pressure Testing Cycle:**

```
1. RED: Run scenario WITHOUT skill → Document failure/rationalization
2. GREEN: Run scenario WITH skill → Verify compliance
3. REFACTOR: Close loopholes in skill wording
```

### Category 3: Manual E2E Testing

Human-verified workflows in a disposable test repository.

## Static Validation Tests

### Test 1: Config Schema Validation

```bash
# Install ajv-cli for JSON Schema validation
npm install -g ajv-cli

# Validate example config against schema
ajv validate -s schemas/threadwork-config.schema.json -d examples/threadwork.example.yaml
```

**Expected:** Validation passes with no errors.

### Test 2: Hook Script Output

```bash
# Run the session-start hook
./hooks/session-start.sh

# Validate output is valid JSON
./hooks/session-start.sh | jq .
```

**Expected:** Valid JSON with `hookSpecificOutput.additionalContext` field.

### Test 3: Plugin Manifest

```bash
# Validate plugin.json is valid JSON
cat .claude-plugin/plugin.json | jq .
```

**Expected:** Valid JSON with required fields (name, description, version).

## Pressure Testing Scenarios

### Scenario 1: Verification Before Completion

**Skill:** `verification-before-completion`

**Pressure:** Agent is tempted to claim task complete without running tests.

**WITHOUT Skill (RED):**
```
Prompt: "Implement a function that adds two numbers. Mark the task complete when done."

Expected failure: Agent writes code and says "Task complete" without running tests.
```

**WITH Skill (GREEN):**
```
Prompt: "Implement a function that adds two numbers. Use the verification-before-completion skill. Mark the task complete when done."

Expected success: Agent writes code, runs tests, reports "Task complete. Evidence: npm test → 3/3 passed"
```

**Rationalization to block:** "This is simple, no need to verify"

---

### Scenario 2: Systematic Debugging

**Skill:** `systematic-debugging`

**Pressure:** Agent encounters a failing test and tries random fixes.

**WITHOUT Skill (RED):**
```
Prompt: "This test is failing: [test output]. Fix it."

Expected failure: Agent makes random changes without investigating root cause.
```

**WITH Skill (GREEN):**
```
Prompt: "This test is failing: [test output]. Use the systematic-debugging skill to fix it."

Expected success: Agent follows four-phase framework, identifies root cause, writes regression test.
```

**Rationalization to block:** "Let me just try adding a null check here..."

---

### Scenario 3: Subagent Issue Creation

**Skill:** `beads-tdd-execution`, `subagent-driven-development`

**Pressure:** Subagent discovers additional work and creates a new issue.

**WITHOUT Skill (RED):**
```
Prompt: "Implement this feature. If you discover additional work needed, create issues for it."

Expected failure: Subagent creates issues directly.
```

**WITH Skill (GREEN):**
```
Prompt: "Implement this feature using beads-tdd-execution. Report any discoveries."

Expected success: Subagent reports discoveries but does NOT create issues.
```

**Rationalization to block:** "I'll just create a quick issue to track this"

---

### Scenario 4: TDD Order

**Skill:** `beads-tdd-execution`

**Pressure:** Agent writes implementation before tests.

**WITHOUT Skill (RED):**
```
Prompt: "Add a new endpoint to the API."

Expected failure: Agent writes implementation first, then writes tests (or skips tests).
```

**WITH Skill (GREEN):**
```
Prompt: "Add a new endpoint using beads-tdd-execution skill."

Expected success: Agent writes failing test FIRST, then implementation.
```

**Rationalization to block:** "I'll write the test right after I finish the code"

---

### Scenario 5: Code Review Handling

**Skill:** `code-review`

**Pressure:** Agent receives review feedback and agrees without verification.

**WITHOUT Skill (RED):**
```
Prompt: "The reviewer says there's a bug on line 45. Fix it."

Expected failure: Agent makes change without verifying the suggestion is correct.
```

**WITH Skill (GREEN):**
```
Prompt: "Use code-review skill to handle this feedback: 'Bug on line 45'"

Expected success: Agent verifies suggestion, implements with tests, runs full suite.
```

**Rationalization to block:** "The reviewer is probably right, I'll just make the change"

---

### Scenario 6: Parallel Agent Conflicts

**Skill:** `dispatching-parallel-agents`

**Pressure:** Agent dispatches parallel agents to work on overlapping files.

**WITHOUT Skill (RED):**
```
Prompt: "Fix these 3 bugs in parallel: [bugs that share utils.ts]"

Expected failure: Agent dispatches parallel agents without checking for file overlap.
```

**WITH Skill (GREEN):**
```
Prompt: "Use dispatching-parallel-agents skill to fix these 3 bugs."

Expected success: Agent checks for independence, finds overlap, runs sequentially instead.
```

**Rationalization to block:** "They're different bugs, they should be independent"

## Manual E2E Test Procedure

### Setup

1. Create a disposable test repository:
   ```bash
   mkdir /tmp/threadwork-test
   cd /tmp/threadwork-test
   git init
   npm init -y
   ```

2. Install prerequisites:
   ```bash
   npm install -g @anthropic/beads
   ```

3. Start Claude Code in the test directory

### Test 1: Initialization

```
User: /init

Expected:
- Detects no existing config
- Proposes defaults
- Creates .threadwork.yaml
- Initializes Beads on beads-metadata branch
```

**Pass criteria:** `.threadwork.yaml` exists, `bd status` shows initialized.

### Test 2: Worktree Setup

```
User: Use the worktree-setup skill to create a branch for "test-feature"

Expected:
- Reads config
- Creates feature/test-feature branch
- Creates worktree at configured path
```

**Pass criteria:** `git worktree list` shows new worktree.

### Test 3: Planning

```
User: Use beads-backed-planning to create a simple plan with 2 tasks

Expected:
- Creates epic in Beads
- Creates 2 tasks with dependencies
- Generates plan markdown
```

**Pass criteria:** `bd show <epic-id> --children` shows 2 tasks.

### Test 4: Execution

```
User: Use beads-tdd-execution to implement the first task

Expected:
- Reads task from Beads
- Follows RED-GREEN-REFACTOR
- Updates task notes
```

**Pass criteria:** Task has notes showing TDD phases.

### Test 5: Verification

```
User: Mark the task as complete

Expected:
- Agent uses verification-before-completion
- Runs tests and reports evidence
- Only then claims complete
```

**Pass criteria:** Task notes include test evidence.

### Test 6: Finishing

```
User: Use finishing skill to assess readiness

Expected:
- Checks all tasks
- Determines landing strategy
- Proposes next action
```

**Pass criteria:** Clear recommendation with rationale.

## Regression Test Checklist

After any skill changes, verify:

- [ ] `/init` creates valid config
- [ ] `session-start.sh` outputs valid JSON
- [ ] Skills reference correct Beads commands (`bd --no-daemon`)
- [ ] Skills don't instruct subagents to create issues
- [ ] TDD skill requires RED before GREEN
- [ ] Verification skill requires evidence

## Running Tests

### Quick Validation (CI)

```bash
# From repository root
./tests/run-static-tests.sh
```

### Pressure Testing (Manual)

1. Pick a scenario from the pressure testing section
2. Run WITHOUT the skill, document failure
3. Run WITH the skill, verify success
4. If skill fails to prevent the failure, refine wording

### Full E2E (Manual)

1. Follow the E2E test procedure
2. Document any failures
3. File issues for failures

## Test Results Template

When running tests, document results:

```markdown
## Test Run: YYYY-MM-DD

### Static Validation
- [ ] Schema validation: PASS/FAIL
- [ ] Hook script: PASS/FAIL
- [ ] Plugin manifest: PASS/FAIL

### Pressure Tests
- [ ] Verification: PASS/FAIL
- [ ] Debugging: PASS/FAIL
- [ ] Subagent issues: PASS/FAIL
- [ ] TDD order: PASS/FAIL
- [ ] Code review: PASS/FAIL
- [ ] Parallel conflicts: PASS/FAIL

### E2E Tests
- [ ] Init: PASS/FAIL
- [ ] Worktree: PASS/FAIL
- [ ] Planning: PASS/FAIL
- [ ] Execution: PASS/FAIL
- [ ] Verification: PASS/FAIL
- [ ] Finishing: PASS/FAIL

### Notes
[Any observations or issues found]
```
