# Dispatching Parallel Agents Skill

Resolve multiple independent problems concurrently by deploying separate agents to different failure domains.

## Core Principle

**PARALLELIZE INDEPENDENT WORK**

If problems don't share state or dependencies, solve them simultaneously.

## When to Use This Skill

Use parallel agents when:
- You have 3+ independent failures (tests, bugs, tasks)
- Problems are in different areas of the codebase
- Agents can work without shared state
- You want to accelerate multi-issue resolution

## When NOT to Use This Skill

Don't parallelize when:
- Problems share state or files
- One problem's fix might affect another
- Problems are in the same module
- Sequential execution provides important context

## Prerequisites

1. Clear problem decomposition
2. Verified problem independence
3. Specific scope for each agent
4. Conflict detection plan

## The Parallel Dispatch Process

```
┌─────────────────────────────────────────────────────────────┐
│                Parallel Agent Dispatch Flow                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Step 1: DECOMPOSE                                          │
│     ↓    Identify independent problems                      │
│                                                             │
│  Step 2: VERIFY INDEPENDENCE                                │
│     ↓    Confirm no shared state/files                      │
│                                                             │
│  Step 3: SCOPE EACH AGENT                                   │
│     ↓    Narrow task, specific context, clear objective     │
│                                                             │
│  Step 4: DISPATCH ALL                                       │
│     ↓    Launch simultaneously (not sequentially)           │
│                                                             │
│  Step 5: COLLECT RESULTS                                    │
│     ↓    Gather completion reports                          │
│                                                             │
│  Step 6: INTEGRATE                                          │
│          Verify no conflicts, validate full suite           │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Step 1: Decompose the Problem

Identify distinct, separable issues:

```bash
# Example: 5 failing tests in different modules
npm test 2>&1 | grep "FAIL"

FAIL src/auth/__tests__/login.test.ts
FAIL src/users/__tests__/profile.test.ts
FAIL src/orders/__tests__/checkout.test.ts
FAIL src/payments/__tests__/refund.test.ts
FAIL src/notifications/__tests__/email.test.ts
```

These are likely independent - they're in different modules.

## Step 2: Verify Independence

Before dispatching parallel agents, verify:

### Check for Shared Files

```bash
# Look for overlapping file changes
git diff --name-only HEAD~5 | sort | uniq -d
```

If multiple problems touch the same files, they're NOT independent.

### Check for Shared State

| Independent | NOT Independent |
|-------------|-----------------|
| Different modules | Same module |
| Different database tables | Same table |
| Different API endpoints | Shared middleware |
| Different test files | Shared test fixtures |

### Decision Matrix

| Situation | Can Parallelize? |
|-----------|-----------------|
| Tests fail in different modules | Yes |
| Tests fail in same module | No - sequential |
| Bugs in different services | Yes |
| Bugs sharing a utility | No - fix utility first |
| Features with no overlap | Yes |
| Features with shared API | No - coordinate |

## Step 3: Scope Each Agent

Create a focused prompt for each agent:

### Template for Agent Prompt

```
You are fixing a specific issue in {module_name}.

PROBLEM:
- Test failing: {test_name}
- Error: {error_message}
- File: {file_path}

YOUR SCOPE (do NOT go outside this):
- Files you may modify: {list_of_files}
- Files you may NOT modify: {exclusion_list}

TASK:
1. Use systematic-debugging skill to investigate
2. Use beads-tdd-execution skill to fix
3. Run ONLY your specific test until passing
4. Run full module tests to verify no regressions

REPORT:
- What you found
- What you fixed
- Files modified
- Test results

DO NOT:
- Modify files outside your scope
- Create new issues
- Fix unrelated problems
```

## Step 4: Dispatch All Agents Simultaneously

Use Task tool to dispatch all agents at once:

```
[Dispatch Agent 1 - Auth Module]
Task tool: "Fix login.test.ts failure. Scope: src/auth/**. Error: ..."

[Dispatch Agent 2 - Users Module]
Task tool: "Fix profile.test.ts failure. Scope: src/users/**. Error: ..."

[Dispatch Agent 3 - Orders Module]
Task tool: "Fix checkout.test.ts failure. Scope: src/orders/**. Error: ..."

[Dispatch Agent 4 - Payments Module]
Task tool: "Fix refund.test.ts failure. Scope: src/payments/**. Error: ..."

[Dispatch Agent 5 - Notifications Module]
Task tool: "Fix email.test.ts failure. Scope: src/notifications/**. Error: ..."
```

**Critical:** Dispatch in a single message with multiple Task tool calls for true parallelism.

## Step 5: Collect Results

Each agent returns a report:

```
Agent 1 (Auth) Complete:
- Fixed: Missing await in async handler
- Files: src/auth/handlers/login.ts
- Tests: login.test.ts passing (5/5)

Agent 2 (Users) Complete:
- Fixed: Incorrect date format parsing
- Files: src/users/utils/date.ts
- Tests: profile.test.ts passing (8/8)

... etc ...
```

## Step 6: Integrate and Validate

### Check for Conflicts

```bash
# See all changes
git diff

# Check for overlapping modifications
git diff --name-only | sort | uniq -d
```

If files appear multiple times, there's a conflict. Resolve manually.

### Validate Full Suite

```bash
# Run ALL tests, not just the fixed ones
npm test

# Verify everything passes
echo "Expected: All tests passing"
```

### If Integration Fails

1. Identify which agent's changes conflict
2. Revert one set of changes
3. Apply them sequentially with testing between
4. Or dispatch a new agent to resolve the conflict

## Integration with Beads

When parallelizing work on Beads tasks:

```bash
# Mark tasks as in_progress
bd --no-daemon edit {task-1} --status in_progress --notes "Parallel agent dispatched"
bd --no-daemon edit {task-2} --status in_progress --notes "Parallel agent dispatched"
bd --no-daemon edit {task-3} --status in_progress --notes "Parallel agent dispatched"

# After agents complete
bd --no-daemon close {task-1} --reason "Fixed: {summary}"
bd --no-daemon close {task-2} --reason "Fixed: {summary}"
bd --no-daemon close {task-3} --reason "Fixed: {summary}"
```

## Example: Parallel Bug Fixing

```
Orchestrator: I have 4 independent test failures to fix.

[Verifying independence]
- auth/login.test.ts - src/auth module
- users/profile.test.ts - src/users module
- orders/checkout.test.ts - src/orders module
- payments/refund.test.ts - src/payments module

No overlapping files. Proceeding with parallel dispatch.

[Dispatching 4 agents simultaneously]
... (Task tool calls) ...

[Collecting results]
Agent 1: Fixed login.test.ts (async/await issue)
Agent 2: Fixed profile.test.ts (date parsing)
Agent 3: Fixed checkout.test.ts (null check)
Agent 4: Fixed refund.test.ts (amount calculation)

[Integrating]
No file conflicts detected.

[Validating]
npm test → 156/156 passing

All failures resolved in parallel.
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Agents modify same file | Stop, resolve conflict, re-run sequentially |
| One agent fails | Other agents continue; handle failed one separately |
| Integration tests fail | Identify interaction, may need sequential approach |
| Agent scope too narrow | Expand scope, re-dispatch |
| Agent scope too broad | Restrict scope to prevent conflicts |

## Scaling Considerations

| Number of Agents | Recommendation |
|------------------|----------------|
| 2-3 | Dispatch freely |
| 4-6 | Verify independence carefully |
| 7+ | Consider batching into 2-3 groups |

Too many parallel agents can:
- Increase conflict likelihood
- Make integration harder
- Overwhelm review capacity

## Common Anti-Patterns

### Anti-Pattern 1: Parallelizing Dependent Work

```
❌ WRONG: Dispatch agents for tasks A and B when B depends on A's output
✓ RIGHT: Complete A first, then dispatch B
```

### Anti-Pattern 2: Overlapping Scopes

```
❌ WRONG: Both agents can modify src/utils/helpers.ts
✓ RIGHT: Only one agent owns each file
```

### Anti-Pattern 3: Skipping Integration Validation

```
❌ WRONG: All agents reported success, we're done!
✓ RIGHT: Run full test suite to verify integration
```

### Anti-Pattern 4: Too Many Parallel Agents

```
❌ WRONG: Dispatch 10 agents for 10 small fixes
✓ RIGHT: Batch into 3 groups, validate between groups
```
