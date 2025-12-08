# Verification Before Completion Skill

Enforce honest work practices by requiring concrete evidence before claiming any task is complete.

## Core Principle

**NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE**

This is not a suggestion. This is an absolute rule. Violating it undermines the entire workflow.

## When to Use This Skill

Use this skill:
- Before marking ANY Beads task as complete
- Before reporting task completion to an orchestrator
- Before claiming a fix works
- Before saying tests pass

## The Gate Function

Before claiming completion, execute this five-step gate:

### Step 1: Identify the Verification Command

What command proves the claim? Examples:
- "Tests pass" → `npm test`
- "Build succeeds" → `npm run build`
- "Linter clean" → `npm run lint`
- "Feature works" → specific manual verification steps

### Step 2: Execute the Command Fully

Run the command. Do not skip this step. Do not assume.

```bash
npm test
```

Wait for complete output. Do not interrupt.

### Step 3: Read the Complete Output

Read ALL of it. Not just the summary. Look for:
- Actual pass/fail counts
- Any warnings
- Any skipped tests
- Error messages

### Step 4: Verify Output Supports the Claim

Does the output actually prove what you're claiming?

| Claim | Valid Evidence | Invalid Evidence |
|-------|---------------|------------------|
| "Tests pass" | "42/42 tests passed" | "Tests should pass" |
| "Build succeeds" | "Build completed in 3.2s" | "Build usually works" |
| "No lint errors" | "0 errors, 0 warnings" | "I ran the linter" |
| "Feature works" | Specific output showing behavior | "It seems to work" |

### Step 5: State the Claim with Evidence

Only now can you claim completion. Include the evidence:

```
Task complete.
Evidence: npm test → 42/42 tests passed (0 failures, 0 skipped)
```

## Red Flags - STOP IMMEDIATELY

If you catch yourself using these words, STOP:
- "should"
- "probably"
- "seems"
- "I think"
- "usually"
- "assuming"

These indicate you're about to claim without evidence. Go back to Step 1.

## Forbidden Patterns

### Pattern 1: Assumption-Based Completion
```
❌ WRONG: "I added the test, so the tests should pass now."
✓ RIGHT: Run `npm test`, read output, report: "47/47 tests passed"
```

### Pattern 2: Memory-Based Claims
```
❌ WRONG: "Tests were passing earlier, so they still pass."
✓ RIGHT: Run tests NOW. Report FRESH results.
```

### Pattern 3: Partial Verification
```
❌ WRONG: "The new test passes" (didn't run full suite)
✓ RIGHT: Run FULL test suite. Report all results.
```

### Pattern 4: Optimistic Interpretation
```
❌ WRONG: "Build completed" (but there were warnings)
✓ RIGHT: "Build completed with 3 warnings: [list them]"
```

## Integration with Beads

When updating a Beads task as complete:

```bash
# 1. Run verification
npm test

# 2. Only if verification passes, update Beads
bd --no-daemon edit {task-id} --notes "VERIFIED COMPLETE: npm test → 42/42 passed"

# 3. Close with evidence
bd --no-daemon close {task-id} --reason "All tests passing (42/42). Build clean."
```

**Never close a task without fresh verification evidence in the reason.**

## Common Rationalizations (And Why They're Wrong)

### "I just ran the tests a minute ago"
**Wrong.** You may have made changes since. Run them again.

### "It's a trivial change, no need to verify"
**Wrong.** Trivial changes cause bugs too. Verify everything.

### "The CI will catch it"
**Wrong.** Your job is to verify before claiming complete. CI is backup, not primary.

### "I'm confident it works"
**Wrong.** Confidence is not evidence. Run the verification.

### "It would take too long to run the full suite"
**Wrong.** Then run it anyway. False completion claims waste more time.

## Verification Checklist by Task Type

### Code Implementation Task
- [ ] All new tests pass
- [ ] Full test suite passes
- [ ] Build succeeds
- [ ] Linter passes (if applicable)
- [ ] Manual verification of behavior (if applicable)

### Bug Fix Task
- [ ] Regression test added and passes
- [ ] Original bug no longer reproducible
- [ ] Full test suite passes
- [ ] No new warnings introduced

### Refactoring Task
- [ ] All existing tests still pass
- [ ] No behavior changes (unless intended)
- [ ] Build succeeds
- [ ] Performance not degraded (if applicable)

## Evidence Format for Beads Notes

When completing a task, use this format in notes:

```
VERIFIED COMPLETE: [timestamp]
- npm test: 42/42 passed (0 failures, 0 skipped)
- npm run build: completed in 3.2s, 0 errors
- npm run lint: 0 errors, 0 warnings
- Manual: Verified login flow works with test credentials
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Tests fail | Do NOT claim complete. Fix failures first. |
| Some tests skip | Investigate why. Skipped tests are suspicious. |
| Warnings present | Report them. Decide if they're acceptable. |
| Verification command fails | Report the failure. Do not claim complete. |
| Can't determine verification | Ask for clarification before claiming. |

## The Ultimate Test

Before claiming any task complete, ask yourself:

> "If someone audited this claim, would there be concrete evidence supporting it?"

If the answer is no, you haven't verified. Go back to Step 1.
