# Systematic Debugging Skill

Resolve issues through root cause discovery rather than random fix attempts. This skill prevents thrashing and achieves 95%+ first-time fix rates.

## Core Principle

**UNDERSTAND BEFORE YOU FIX**

Random fix attempts waste time and often introduce new bugs. Systematic investigation finds the real problem.

## When to Use This Skill

Use this skill when:
- Tests are failing
- A feature isn't working as expected
- You encounter an error message
- Something that worked before is now broken
- You're tempted to "just try something"

## The Four-Phase Framework

```
┌─────────────────────────────────────────────────────────────┐
│                 Systematic Debugging Flow                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Phase 1: INVESTIGATE                                       │
│     ↓     Read errors, reproduce, examine changes           │
│                                                             │
│  Phase 2: ANALYZE                                           │
│     ↓     Find working examples, compare patterns           │
│                                                             │
│  Phase 3: HYPOTHESIZE                                       │
│     ↓     Form theories, test with minimal changes          │
│                                                             │
│  Phase 4: IMPLEMENT                                         │
│           Create failing test, implement fix, verify        │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Phase 1: Root Cause Investigation

### Step 1.1: Read the Error Carefully

Don't skim. Read the ENTIRE error message:
- Error type/name
- Error message
- Stack trace (every line)
- File paths and line numbers
- Any additional context

```bash
# Run the failing test/command
npm test -- --grep "failing test name"

# Read ALL output, not just the failure summary
```

### Step 1.2: Reproduce Consistently

Can you make it fail reliably?

```bash
# Run multiple times
npm test -- --grep "failing test"
npm test -- --grep "failing test"
npm test -- --grep "failing test"
```

- If it fails consistently: Good, proceed to analysis
- If it's intermittent: This is important information (race condition, state pollution)

### Step 1.3: Examine Recent Changes

What changed since it last worked?

```bash
# See recent commits
git log --oneline -10

# See what files changed
git diff HEAD~3

# Check specific file history
git log -p --follow path/to/suspicious/file.ts
```

### Step 1.4: Isolate the Failure

Run minimal reproduction:

```bash
# Run just the failing test
npm test -- --grep "specific test name"

# Run tests in that file only
npm test path/to/test/file.test.ts

# Run with verbose output
npm test -- --verbose
```

## Phase 2: Pattern Analysis

### Step 2.1: Find Working Examples

Look for similar code that DOES work:

```bash
# Search for similar patterns in codebase
grep -r "similar pattern" src/

# Find other tests of the same feature
grep -r "describe.*FeatureName" src/
```

### Step 2.2: Compare Working vs Broken

What's different between the working code and the broken code?

| Aspect | Working Code | Broken Code |
|--------|--------------|-------------|
| Input format | | |
| Dependencies | | |
| Order of operations | | |
| Error handling | | |
| State assumptions | | |

### Step 2.3: Check Assumptions

What assumptions is the code making? Are they still valid?

- Expected input format
- Required state
- Timing dependencies
- External service availability

## Phase 3: Hypothesis Testing

### Step 3.1: Form a Theory

Based on investigation, what do you think is wrong?

Write it down explicitly:
> "I believe the failure is caused by [X] because [evidence Y and Z]"

### Step 3.2: Test with Minimal Change

Make the SMALLEST possible change to test your theory:

```bash
# Add a console.log to verify your theory
console.log('Value at this point:', suspiciousVariable);

# Or add a temporary assertion
expect(suspiciousVariable).toBeDefined();
```

### Step 3.3: Verify the Theory

Did the minimal change confirm or refute your theory?

- **Confirmed:** Proceed to Phase 4
- **Refuted:** Form new hypothesis, return to Step 3.1
- **Unclear:** Need more investigation, return to Phase 1

## Phase 4: Implementation

### Step 4.1: Create a Failing Test

Before fixing, write a test that captures the bug:

```typescript
it('should handle the edge case that was failing', () => {
  // Arrange: Set up the problematic condition
  const input = problematicInput;

  // Act: Trigger the behavior
  const result = functionUnderTest(input);

  // Assert: Verify correct behavior
  expect(result).toEqual(expectedOutput);
});
```

Run it. Confirm it fails for the right reason.

### Step 4.2: Implement the Fix

Make the SINGLE change that fixes the issue:

- Don't fix multiple things at once
- Don't refactor while fixing
- Don't add features while fixing

### Step 4.3: Verify the Fix

```bash
# Run the new test - should pass
npm test -- --grep "edge case"

# Run full test suite - nothing else should break
npm test

# Run the original failing scenario - should work now
npm test -- --grep "original failing test"
```

### Step 4.4: Document the Fix

Update Beads notes with what was found and fixed:

```bash
bd --no-daemon edit {task-id} --notes "
BUG ANALYSIS:
- Symptom: Test X failing with error Y
- Root cause: Function Z assumed A but received B
- Fix: Added validation for input type before processing
- Regression test: Added test_edge_case_b.test.ts
"
```

## Safety Checkpoint

**If 3+ fix attempts have failed: STOP**

Ask yourself:
- Am I fixing symptoms or the actual cause?
- Is there an architectural problem?
- Do I need to step back and reconsider the approach?
- Should I ask for help?

## Common Debugging Anti-Patterns

### Anti-Pattern 1: Random Changes
```
❌ WRONG: "Let me try adding a null check here..."
✓ RIGHT: "The error says X is undefined. Let me trace where X comes from."
```

### Anti-Pattern 2: Fixing Symptoms
```
❌ WRONG: "I'll wrap this in try-catch to hide the error"
✓ RIGHT: "Why is this throwing? Let me find the root cause."
```

### Anti-Pattern 3: Assuming the Error Message is Wrong
```
❌ WRONG: "That error doesn't make sense, let me try something else"
✓ RIGHT: "The error says exactly what's wrong. Let me understand it."
```

### Anti-Pattern 4: Changing Multiple Things
```
❌ WRONG: "I'll refactor this while fixing the bug"
✓ RIGHT: "One change at a time. Fix first, then refactor."
```

## Debugging Tools Reference

### Console/Logging
```typescript
console.log('Checkpoint 1:', variable);
console.log('State:', JSON.stringify(state, null, 2));
console.trace('How did we get here?');
```

### Node.js Debugging
```bash
# Run with debugger
node --inspect-brk script.js

# Debug tests
node --inspect-brk node_modules/.bin/jest --runInBand
```

### Git Bisect (Finding Which Commit Broke It)
```bash
git bisect start
git bisect bad                 # Current commit is broken
git bisect good <known-good>   # Last known working commit
# Git will checkout commits for you to test
# After each test, run:
git bisect good  # or
git bisect bad
# Until it finds the first bad commit
git bisect reset  # When done
```

## Integration with Beads

When debugging a Beads task:

```bash
# Update status to show debugging in progress
bd --no-daemon edit {task-id} --notes "DEBUGGING: Investigating test failure in auth module"

# After finding root cause
bd --no-daemon edit {task-id} --notes "ROOT CAUSE FOUND: Race condition in token refresh"

# After fix verified
bd --no-daemon edit {task-id} --notes "FIXED: Added mutex around token refresh. Tests passing (42/42)"
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Can't reproduce | Document exact steps to trigger. Try clean environment. |
| Intermittent failure | Likely race condition or state pollution. Add logging. |
| Error message unclear | Search error text. Check library documentation. |
| Fix breaks other tests | Fix was wrong or incomplete. Roll back. |
| Root cause is external | Document dependency issue. Create separate tracking issue. |
