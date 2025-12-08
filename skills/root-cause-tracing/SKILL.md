# Root Cause Tracing Skill

Fix problems at their source rather than at symptom locations. This skill complements systematic-debugging with deeper investigation techniques.

## Core Principle

**NEVER TREAT THE SYMPTOM—FIX THE SOURCE**

The place where an error manifests is rarely where it originates. Trace backward to find the true cause.

## When to Use This Skill

Use this skill when:
- An error occurs but the fix location isn't obvious
- You've fixed a bug but similar bugs keep appearing
- The error message points to framework/library code
- Multiple symptoms seem related
- The bug is in code you didn't write

## The Backward Tracing Process

```
┌─────────────────────────────────────────────────────────────┐
│                  Root Cause Tracing Flow                     │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  SYMPTOM                                                    │
│     ↓                                                       │
│  "What called this?"                                        │
│     ↓                                                       │
│  "What called that?"                                        │
│     ↓                                                       │
│  "What called that?"                                        │
│     ↓                                                       │
│  ROOT CAUSE                                                 │
│     ↓                                                       │
│  FIX AT SOURCE                                              │
│     ↓                                                       │
│  ADD DEFENSE-IN-DEPTH                                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Step 1: Identify the Symptom

What exactly is happening?

```bash
# Get the full error with stack trace
npm test 2>&1 | tee error.log

# Read the COMPLETE stack trace
cat error.log
```

Document:
- Error type
- Error message
- File and line where error occurs
- Full stack trace

## Step 2: Follow the Execution Chain Upward

Starting from where the error occurs, ask: **"What called this?"**

### Using Stack Traces

```
Error: Cannot read property 'id' of undefined
    at getUserName (src/utils/user.ts:15)      ← Symptom location
    at formatMessage (src/utils/format.ts:42)
    at sendNotification (src/services/notify.ts:78)
    at processOrder (src/services/order.ts:156)
    at handleRequest (src/api/orders.ts:34)    ← Entry point
```

Trace backward:
1. `getUserName` fails because user is undefined
2. `formatMessage` passed undefined user
3. `sendNotification` called formatMessage with bad data
4. `processOrder` called sendNotification with incomplete order
5. `handleRequest` started with incomplete request data ← **ROOT CAUSE**

### Using Strategic Logging

If stack trace isn't enough, add logging at each layer:

```typescript
// Add at each function in the chain
console.log('getUserName called with:', JSON.stringify(user));
console.log('formatMessage called with:', JSON.stringify({user, template}));
console.log('sendNotification called with:', JSON.stringify(notification));
```

Run again and follow the data:
- Where does the bad data first appear?
- Where is the last place the data was good?

## Step 3: Identify the True Root Cause

The root cause is where:
- Bad data is first introduced
- A required step is skipped
- An assumption is violated
- Validation should have occurred

### Common Root Cause Patterns

| Symptom | Often the Root Cause |
|---------|---------------------|
| Null/undefined error | Missing validation at entry point |
| Type mismatch | Incorrect data transformation upstream |
| Race condition | Missing synchronization at initiation |
| State corruption | Missing invariant enforcement at mutation |
| Permission error | Missing authorization at route level |

## Step 4: Fix at the Source

Fix where the problem ORIGINATES, not where it MANIFESTS:

```
❌ WRONG: Add null check at getUserName()
          (Treats symptom, bad data still flows through system)

✓ RIGHT: Validate request data at handleRequest()
          (Prevents bad data from entering the system)
```

### The Fix Should:
- Prevent the bad state from ever occurring
- Be as close to the origin as possible
- Include clear error messages for debugging

## Step 5: Add Defense-in-Depth

After fixing the root cause, add validation at each layer:

```typescript
// Entry point (handleRequest) - PRIMARY defense
if (!request.userId) {
  throw new ValidationError('userId is required');
}

// Middle layer (processOrder) - SECONDARY defense
if (!order.user) {
  throw new Error('Order missing user - this should not happen');
}

// Inner function (getUserName) - TERTIARY defense
if (!user?.id) {
  throw new Error('getUserName called with invalid user');
}
```

Why defense-in-depth?
- Different code paths may skip validation
- Mocks in tests may bypass checks
- Future changes may introduce new paths
- Each layer catches what previous layers missed

## Techniques for Tracing

### Technique 1: Git Bisect

Find which commit introduced the bug:

```bash
git bisect start
git bisect bad                    # Current state is broken
git bisect good abc123            # Last known good commit
# Git checks out commits for you to test
git bisect good  # or bad         # After testing each
# Eventually finds the first bad commit
git bisect reset                  # When done
```

### Technique 2: Test Isolation

If a test fails in suite but passes alone:

```bash
# Run just the failing test
npm test -- --grep "failing test"  # Usually passes

# Run with another test
npm test -- --grep "suspicious|failing"  # Find the polluter

# Binary search through test file
# Run first half, then second half, etc.
```

State pollution often means the root cause is in test setup/teardown.

### Technique 3: Print Debugging at Boundaries

Add logging at function entry/exit:

```typescript
function processOrder(order: Order) {
  console.log('ENTER processOrder:', JSON.stringify(order));
  try {
    // ... implementation ...
    console.log('EXIT processOrder: success');
  } catch (e) {
    console.log('EXIT processOrder: error', e);
    throw e;
  }
}
```

### Technique 4: State Snapshots

Capture state at key points:

```typescript
function complexOperation(data) {
  const snapshot1 = JSON.stringify(data);

  step1(data);
  const snapshot2 = JSON.stringify(data);

  step2(data);
  const snapshot3 = JSON.stringify(data);

  console.log('State changes:', {
    after_step1: snapshot1 !== snapshot2,
    after_step2: snapshot2 !== snapshot3,
  });
}
```

## Root Cause Categories

### Category 1: Input Validation Failures

**Symptom:** Errors deep in business logic
**Root Cause:** Missing validation at system boundary
**Fix Pattern:** Validate ALL inputs at entry points

### Category 2: State Management Issues

**Symptom:** Inconsistent or corrupted state
**Root Cause:** Missing invariant enforcement during mutations
**Fix Pattern:** Enforce invariants in setters/mutations

### Category 3: Async/Timing Issues

**Symptom:** Intermittent failures, race conditions
**Root Cause:** Missing synchronization at initiation
**Fix Pattern:** Use proper async patterns (mutex, queue, etc.)

### Category 4: Dependency Violations

**Symptom:** Code works alone, fails in context
**Root Cause:** Hidden dependency not properly managed
**Fix Pattern:** Make dependencies explicit

## Integration with Beads

Document root cause analysis in task notes:

```bash
bd --no-daemon edit {task-id} --notes "
ROOT CAUSE ANALYSIS:
- Symptom: getUserName() throwing 'undefined has no property id'
- Stack trace: handleRequest → processOrder → sendNotification → formatMessage → getUserName
- Root cause: handleRequest not validating userId in request body
- Fix: Added validation at handleRequest entry point
- Defense-in-depth: Added guards at processOrder and getUserName
- Regression test: test_missing_userId_returns_400.test.ts
"
```

## Common Mistakes

### Mistake 1: Fixing at Symptom Location

```
❌ Add null check where error occurs
✓ Add validation where bad data enters
```

### Mistake 2: Hiding Errors Instead of Fixing

```
❌ Wrap in try-catch and swallow error
✓ Fix why the error happens
```

### Mistake 3: Stopping at First Cause

```
❌ "Missing null check" - but WHY was it null?
✓ Trace until you find the TRUE origin
```

### Mistake 4: Not Adding Defense-in-Depth

```
❌ Fix one place and call it done
✓ Add validation at multiple layers
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Stack trace points to library | Trace what YOUR code passed to library |
| No stack trace available | Add logging, reproduce, capture trace |
| Root cause is in external system | Document dependency, add defensive code |
| Root cause requires major refactor | Document scope, may need separate task |
| Multiple root causes | Fix each one, they may be related |
