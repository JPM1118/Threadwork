# /finish-and-close - Complete Feature and Close Epic

Execute the landing strategy determined by the finishing skill. This command handles the actual merge/PR creation and cleanup.

## Usage

```
/finish-and-close --epic {epic-id} --strategy {merge|pr}
```

## Parameters

| Parameter | Required | Description |
|-----------|----------|-------------|
| `--epic` | Yes | The Beads epic ID (e.g., `bd-a3f`) |
| `--strategy` | Yes | Landing strategy: `merge` or `pr` |

## Prerequisites

This command should only be invoked by the `finishing` skill after verification:

- All tasks closed
- Tests passing
- Landing strategy determined

## Execution Steps

### Strategy: Merge

When `--strategy merge`:

#### Step 1: Ensure Clean State

```bash
# Check for uncommitted changes
git status --porcelain

# If changes exist, abort
# User should commit or stash first
```

#### Step 2: Update Base Branch

```bash
# Read config for base branch
base_branch=$(grep base_branch .threadwork.yaml | cut -d: -f2 | tr -d ' ')

# Fetch and update
git fetch origin
git checkout $base_branch
git pull origin $base_branch
```

#### Step 3: Merge Feature Branch

```bash
# Get current feature branch name
feature_branch=$(git rev-parse --abbrev-ref HEAD)

# Checkout base and merge
git checkout $base_branch
git merge --no-ff $feature_branch -m "Merge {feature_branch}: {epic title}

Closes epic {epic-id}

Tasks completed:
- {task-1-id}: {task-1-title}
- {task-2-id}: {task-2-title}
...
"
```

#### Step 4: Push to Remote

```bash
git push origin $base_branch
```

#### Step 5: Close Epic in Beads

```bash
bd --no-daemon close {epic-id} --reason "Merged to {base_branch}. {N} tasks completed."
```

#### Step 6: Cleanup

```bash
# Get worktree path
worktree_path=$(git worktree list | grep {feature_branch} | awk '{print $1}')

# Remove worktree (if exists and not current directory)
if [ -n "$worktree_path" ] && [ "$worktree_path" != "$(pwd)" ]; then
    git worktree remove "$worktree_path"
fi

# Delete feature branch
git branch -d {feature_branch}
```

#### Step 7: Report Success

```
Feature merged successfully!

Epic: {epic-id} (closed)
Merged: {feature_branch} → {base_branch}
Commit: {merge-commit-hash}

Cleanup:
- Worktree removed: {path}
- Branch deleted: {feature_branch}
```

---

### Strategy: PR (Pull Request)

When `--strategy pr`:

#### Step 1: Ensure Clean State

```bash
# Check for uncommitted changes
git status --porcelain

# If changes exist, commit them
```

#### Step 2: Push Feature Branch

```bash
# Get current branch
feature_branch=$(git rev-parse --abbrev-ref HEAD)

# Push to remote
git push -u origin $feature_branch
```

#### Step 3: Create Pull Request

```bash
# Read base branch from config
base_branch=$(grep base_branch .threadwork.yaml | cut -d: -f2 | tr -d ' ')

# Get epic info for PR description
epic_title=$(bd --no-daemon show {epic-id} --format json | jq -r '.title')

# Create PR using gh CLI
gh pr create \
  --base $base_branch \
  --head $feature_branch \
  --title "{epic_title}" \
  --body "## Summary

{Epic description}

## Tasks Completed

- [ ] {task-1-id}: {task-1-title}
- [ ] {task-2-id}: {task-2-title}
...

## Testing

All tests passing locally. CI will verify on this PR.

## Epic

Beads epic: {epic-id}

---
*Created by Threadwork*"
```

#### Step 4: Update Epic Notes (Don't Close Yet)

The epic stays open until the PR is merged:

```bash
bd --no-daemon edit {epic-id} --notes "PR created: #{pr-number}. Awaiting review and merge."
```

#### Step 5: Report Success

```
Pull Request created!

PR: #{pr-number}
URL: {pr-url}
Base: {base_branch}
Head: {feature_branch}

Epic: {epic-id} (open - will close when PR merges)

Next steps:
1. Review and approve the PR
2. Merge when CI passes
3. Run `/finish-and-close --epic {epic-id} --strategy cleanup` after merge
```

---

### Strategy: Cleanup (Post-PR Merge)

When `--strategy cleanup` (called after PR is merged):

#### Step 1: Verify PR is Merged

```bash
# Check PR status
gh pr view $feature_branch --json state | jq -r '.state'
```

If not merged, abort with message.

#### Step 2: Close Epic

```bash
bd --no-daemon close {epic-id} --reason "PR #{pr-number} merged. Feature complete."
```

#### Step 3: Cleanup Local

```bash
# Fetch to get merge commit
git fetch origin

# Remove worktree
worktree_path=$(git worktree list | grep {feature_branch} | awk '{print $1}')
if [ -n "$worktree_path" ]; then
    git worktree remove "$worktree_path"
fi

# Delete local branch
git branch -d {feature_branch}
```

#### Step 4: Report Success

```
Cleanup complete!

Epic: {epic-id} (closed)
PR: #{pr-number} (merged)
Branch: {feature_branch} (deleted)
Worktree: {path} (removed)
```

## Error Handling

| Error | Response |
|-------|----------|
| Uncommitted changes | "Uncommitted changes detected. Commit or stash before finishing." |
| Merge conflicts | "Merge conflicts detected. Resolve manually, then retry." |
| Push rejected | "Push rejected. Pull latest changes and resolve conflicts." |
| PR creation fails | "PR creation failed: {error}. Try creating manually." |
| gh CLI not found | "GitHub CLI (gh) not found. Install with: brew install gh" |
| Epic not found | "Epic {id} not found. Check the ID and try again." |
| Branch not found | "Branch {name} not found. Are you in the right worktree?" |

## Important Constraints

- **This command does NOT make judgment calls** - the finishing skill does that
- **Always use `bd --no-daemon`**
- **Don't force-delete branches** - use -d not -D
- **Preserve the audit trail** - epic notes capture what happened
- **PR strategy keeps epic open** - close only after PR merges

## Rollback (If Something Goes Wrong)

If the merge needs to be reverted:

```bash
# Revert the merge commit
git revert -m 1 {merge-commit-hash}
git push origin {base_branch}

# Reopen epic
bd --no-daemon reopen {epic-id} --reason "Merge reverted due to: {reason}"
```

If the PR needs to be closed without merging:

```bash
# Close PR
gh pr close {pr-number}

# Update epic
bd --no-daemon edit {epic-id} --notes "PR #{pr-number} closed without merge. Reason: {reason}"
```
