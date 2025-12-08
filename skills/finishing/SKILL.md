# Finishing Skill

Assess feature completeness and determine the appropriate landing strategy (merge directly or create PR).

## When to Use This Skill

Use this skill when:

- All tasks in an epic are complete
- Code review has passed
- You're ready to land the feature

## Prerequisites

1. All tasks in the epic are closed
2. All tests pass
3. Code review complete (or not required)
4. You're in the feature worktree/branch

## Skill Workflow

### Step 1: Verify Epic Completeness

```bash
# Check epic status
bd --no-daemon show {epic-id} --children
```

Verify:

- [ ] All tasks are closed
- [ ] No tasks are blocked or in-progress
- [ ] Epic description matches what was built

### Step 2: Run Final Verification

```bash
# Run full test suite
npm test

# Run build (if applicable)
npm run build

# Run linter (if applicable)
npm run lint
```

All checks must pass before proceeding.

### Step 3: Check Git Status

```bash
# Ensure all changes are committed
git status

# Check branch is up to date with remote
git fetch origin
git log origin/{base_branch}..HEAD --oneline
```

If there are uncommitted changes:

- Commit them with appropriate message
- Or stash if they shouldn't be included

### Step 4: Assess Landing Strategy

**Decision factors:**

| Factor | Merge Directly | Create PR |
|--------|---------------|-----------|
| Protected branch | No | Yes |
| Team review required | No | Yes |
| CI/CD pipeline | Optional | Required |
| Solo developer | Usually | Sometimes |
| Risky changes | No | Yes |

**Read project configuration:**

```bash
cat .threadwork.yaml
```

Check `base_branch` - if it's a protected branch (main, dev, uat), a PR is likely required.

### Step 5: Execute Landing Strategy

Based on assessment, invoke the appropriate action:

#### Option A: Direct Merge (if allowed)

Use when:

- Base branch is not protected
- No PR required by workflow
- All checks pass locally

**Invoke `/finish-and-close` command:**

```
/finish-and-close --epic {epic-id} --strategy merge
```

#### Option B: Create Pull Request

Use when:

- Base branch is protected
- Team review required
- CI/CD validation needed

**Invoke `/finish-and-close` command:**

```
/finish-and-close --epic {epic-id} --strategy pr
```

### Step 6: Report Outcome

After the command completes, report:

```
Feature Complete: {Feature Name}

Epic: {epic-id}
Tasks completed: {count}
Strategy: {merge|pr}

{If merge}
Merged to: {base_branch}
Commit: {hash}

{If PR}
PR created: #{pr-number}
URL: {pr-url}
Awaiting: {review|CI|approval}

Cleanup:
- Worktree: {removed|kept}
- Branch: {deleted|kept for PR}
```

## Decision Matrix

```
┌─────────────────────────────────────────────────────────────┐
│                    Landing Decision Flow                     │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  All tasks closed?                                          │
│       │                                                     │
│       ├── No → Cannot finish. Check bd show {epic} --children│
│       │                                                     │
│       └── Yes ↓                                             │
│                                                             │
│  All tests pass?                                            │
│       │                                                     │
│       ├── No → Fix failing tests first                      │
│       │                                                     │
│       └── Yes ↓                                             │
│                                                             │
│  Base branch protected?                                     │
│       │                                                     │
│       ├── Yes → Create PR                                   │
│       │                                                     │
│       └── No/Unknown ↓                                      │
│                                                             │
│  Team review required?                                      │
│       │                                                     │
│       ├── Yes → Create PR                                   │
│       │                                                     │
│       └── No → Merge directly                               │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Error Handling

| Error | Response |
|-------|----------|
| Tasks still open | "Cannot finish: {N} tasks still open. Complete them first." |
| Tests failing | "Cannot finish: tests failing. Fix before landing." |
| Merge conflicts | "Merge conflicts detected. Resolve before landing." |
| PR creation fails | Report error, suggest manual PR creation |
| Protected branch push fails | Switch to PR strategy |

## Important Constraints

- **Skills handle judgment** - assess readiness, decide strategy
- **Commands handle execution** - the actual merge/PR/cleanup
- **Don't skip verification** - always run tests before landing
- **Don't force push** - unless explicitly requested
- **Preserve audit trail** - epic notes should capture the outcome

## Example Session

```
User: I think the JWT feature is ready to land

Claude: I'll assess the feature for completion and determine the landing strategy.

[Checking epic status]
bd --no-daemon show bd-a3f --children

Epic: bd-a3f (JWT Authentication)
├── Task 1: bd-b4c (closed) ✓
├── Task 2: bd-d5e (closed) ✓
├── Task 3: bd-f6g (closed) ✓
└── Task 4: bd-h7i (closed) ✓

All 4 tasks closed. ✓

[Running verification]
npm test → 24 tests passing ✓
npm run build → Build successful ✓
npm run lint → No errors ✓

[Assessing landing strategy]
Base branch: dev (from .threadwork.yaml)
Branch protection: Yes (dev triggers CI/CD)
Recommendation: Create PR

[Invoking finish-and-close]
/finish-and-close --epic bd-a3f --strategy pr

PR created: #142
URL: https://github.com/org/repo/pull/142

Feature ready for review. The PR will trigger CI/CD on merge to dev.
```
