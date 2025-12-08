# Code Review Skill

Dispatch code review subagents at critical points and handle review feedback systematically.

## Core Principle

**REVIEW EARLY, REVIEW OFTEN**

Code review is a quality gate, not a formality. Every task should be reviewed before being marked complete.

## When to Request Code Review

Request a code review:
- After completing each task in a plan
- Before marking a Beads task as complete
- When stuck on implementation approach
- Before significant refactoring
- When security-sensitive code is involved

## Part 1: Requesting Code Review

### Step 1: Prepare for Review

Before requesting review, ensure:

```bash
# All tests pass
npm test

# Code compiles/builds
npm run build

# Linter passes
npm run lint

# Changes are committed
git status  # Should be clean or only have intended changes
```

### Step 2: Identify the Review Scope

Determine what needs review:

```bash
# Get the base commit (before your changes)
git merge-base HEAD origin/main

# Get the current commit
git rev-parse HEAD

# See what changed
git diff <base-commit>..HEAD --stat
```

### Step 3: Dispatch Code Review Subagent

Use the Task tool to dispatch a code-reviewer subagent:

```
Use the Task tool to dispatch a code review subagent with:

Prompt: "Review the code changes between commits {base-commit} and {head-commit}.

Focus on:
1. Correctness - Does the code do what it's supposed to?
2. Security - Any vulnerabilities introduced?
3. Performance - Any obvious performance issues?
4. Maintainability - Is the code clear and well-structured?
5. Test coverage - Are the changes adequately tested?

For each issue found, categorize as:
- CRITICAL: Must fix before merge (security, data loss, crashes)
- IMPORTANT: Should fix before proceeding (bugs, poor patterns)
- MINOR: Consider fixing later (style, minor improvements)

Provide specific file paths and line numbers for each issue."
```

### Step 4: Receive Review Feedback

The review subagent will return findings in this format:

```
CODE REVIEW RESULTS
===================

CRITICAL (must fix immediately):
1. [file:line] SQL injection vulnerability in query builder
   → Use parameterized queries instead of string concatenation

IMPORTANT (fix before proceeding):
2. [file:line] Missing null check could cause crash
   → Add validation before accessing property
3. [file:line] Race condition in async handler
   → Use mutex or queue to serialize access

MINOR (address later):
4. [file:line] Variable name could be clearer
   → Rename 'x' to 'userCount'

OVERALL: 1 critical, 2 important, 1 minor issues found
```

## Part 2: Handling Review Feedback

### Feedback Priority Hierarchy

| Priority | Action Required | Timing |
|----------|----------------|--------|
| CRITICAL | Fix immediately | Before ANY other work |
| IMPORTANT | Fix before proceeding | Before next task |
| MINOR | Track for later | Can defer, but document |

### Step 1: Evaluate the Feedback

Before implementing, verify each issue:

1. **Read the issue** - Understand what's being flagged
2. **Locate the code** - Find the exact lines mentioned
3. **Verify the claim** - Is this actually a problem?
4. **Understand the fix** - Do you know how to address it?

### Step 2: Address CRITICAL Issues

CRITICAL issues block all progress:

```bash
# 1. Fix the issue
# ... make code changes ...

# 2. Run tests to ensure fix doesn't break things
npm test

# 3. Commit the fix
git commit -m "fix: address critical SQL injection vulnerability"

# 4. Request re-review of the fix
# (Dispatch another review subagent focused on the fix)
```

### Step 3: Address IMPORTANT Issues

IMPORTANT issues block the next task:

```bash
# 1. Fix each important issue
# 2. Run tests after each fix
npm test

# 3. Commit fixes
git commit -m "fix: add null check and resolve race condition"
```

### Step 4: Document MINOR Issues

MINOR issues are tracked but not immediately fixed:

```bash
# Add to task notes in Beads
bd --no-daemon edit {task-id} --notes "
CODE REVIEW COMPLETE:
- Fixed 1 critical (SQL injection)
- Fixed 2 important (null check, race condition)
- Deferred 1 minor (variable naming - tracked for refactor)
"
```

## Review Failure Flow

If review finds CRITICAL or IMPORTANT issues:

```
┌─────────────────────────────────────────────────────────────┐
│                    Review Failure Flow                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Review finds issues                                        │
│       ↓                                                     │
│  Fix the issues                                             │
│       ↓                                                     │
│  Run tests (must pass)                                      │
│       ↓                                                     │
│  Commit fixes                                               │
│       ↓                                                     │
│  Request re-review ←───────────────────────┐                │
│       ↓                                    │                │
│  Review passes? ──No──→ Fix issues ────────┘                │
│       ↓                                                     │
│  Yes → Proceed                                              │
│                                                             │
│  ⚠️ After 3 failed reviews: ESCALATE TO HUMAN              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Escalation Protocol

After 3 review cycles with unfixed issues:

```bash
# Update Beads with escalation
bd --no-daemon edit {task-id} --notes "
ESCALATION REQUIRED:
- 3 review cycles completed
- Remaining issues:
  1. [description of issue 1]
  2. [description of issue 2]
- Need human guidance on: [specific question]
"
```

Stop and wait for human input.

## Common Review Feedback Categories

### Security Issues (Usually CRITICAL)
- SQL injection
- XSS vulnerabilities
- Hardcoded secrets
- Missing authentication
- Insecure deserialization

### Correctness Issues (Usually IMPORTANT)
- Missing null checks
- Off-by-one errors
- Race conditions
- Incorrect logic
- Missing error handling

### Performance Issues (Usually IMPORTANT)
- N+1 queries
- Unnecessary loops
- Memory leaks
- Missing indexes
- Blocking operations in async code

### Maintainability Issues (Usually MINOR)
- Poor naming
- Missing comments on complex logic
- Code duplication
- Long functions
- Deep nesting

## Integration with Beads

Record all review activity in Beads notes:

```bash
# Before review
bd --no-daemon edit {task-id} --notes "Requesting code review..."

# After review
bd --no-daemon edit {task-id} --notes "
CODE REVIEW #1:
- 0 critical, 2 important, 1 minor
- Fixing important issues...

CODE REVIEW #2:
- All issues resolved
- REVIEW PASSED
"
```

## Skeptical Review Stance

When receiving feedback, maintain healthy skepticism:

### Verify Suggestions Don't Break Things
```bash
# Before implementing review suggestion:
# 1. Understand what it changes
# 2. Consider side effects
# 3. Make the change
# 4. Run FULL test suite
npm test
```

### Question External Suggestions
If a suggestion seems wrong:
1. Ask for clarification
2. Explain your reasoning
3. Propose alternative if you disagree
4. Get consensus before proceeding

### Avoid Performative Agreement
```
❌ WRONG: "You're absolutely right! I'll fix that immediately."
          (Then implementing without understanding)

✓ RIGHT: "I see the issue. Let me verify: you're saying X because of Y?"
          (Then implementing with understanding)
```

## Error Handling

| Situation | Response |
|-----------|----------|
| Review finds no issues | Proceed, but document "Review passed" in notes |
| Fix introduces new issues | Roll back fix, reconsider approach |
| Disagree with reviewer | Discuss, escalate if needed |
| Reviewer suggestion unclear | Ask for clarification before implementing |
| Review subagent fails | Retry once, then proceed with caution |
