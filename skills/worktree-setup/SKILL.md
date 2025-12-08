# Worktree Setup Skill

Create a git worktree for isolated feature development with proper branch setup.

## When to Use This Skill

Use this skill when:
- Starting work on a new feature that needs isolation
- You have a design doc or clear understanding of what to build
- The project has been initialized with `/init`

## Prerequisites

Before using this skill:
1. Threadwork must be initialized (`.threadwork.yaml` exists)
2. You should have a feature name/slug ready
3. The base branch should be up to date

## Skill Workflow

### Step 1: Read Configuration

Read `.threadwork.yaml` to get:
- `base_branch` - The branch to create from (default: `dev`)
- `branch_prefix` - Prefix for branch names (default: `feature/`)
- `worktree_base_path` - Where to create worktrees (default: `.claude-worktrees`)

```bash
cat .threadwork.yaml
```

### Step 2: Determine Feature Branch Name

Ask the user for a feature slug if not already provided. The branch name will be:
```
{branch_prefix}{feature-slug}
```

Examples:
- `feature/jwt-auth`
- `feature/user-dashboard`
- `feature/api-rate-limiting`

**Naming conventions:**
- Use lowercase
- Use hyphens for spaces
- Keep it short but descriptive
- Match the epic/feature being implemented

### Step 3: Verify Base Branch is Up to Date

```bash
# Fetch latest from remote
git fetch origin

# Check if base branch exists locally
git rev-parse --verify {base_branch} 2>/dev/null

# If not, create tracking branch
git checkout -b {base_branch} origin/{base_branch}

# Check for uncommitted changes
git status --porcelain
```

If there are uncommitted changes, warn the user and ask how to proceed:
- Stash changes
- Commit changes
- Abort

### Step 4: Create the Feature Branch

```bash
# Create branch from base
git checkout {base_branch}
git pull origin {base_branch}
git checkout -b {branch_prefix}{feature-slug}
```

### Step 5: Create the Worktree

Determine the worktree path:
```
{home}/{worktree_base_path}/{repo-name}/{feature-slug}
```

Example: `~/.claude-worktrees/my-express-app/jwt-auth`

```bash
# Get repo name from git remote or directory name
repo_name=$(basename $(git rev-parse --show-toplevel))

# Create worktree directory path
worktree_path="$HOME/{worktree_base_path}/${repo_name}/{feature-slug}"

# Create the worktree
git worktree add "$worktree_path" {branch_prefix}{feature-slug}
```

### Step 6: Initialize Beads in Worktree (if needed)

Beads should already be initialized in the main repo, but verify it works from the worktree:

```bash
cd "$worktree_path"

# Verify Beads can access metadata
bd --no-daemon status
```

**Important:** Always use `--no-daemon` in worktrees to avoid path confusion issues.

### Step 7: Report Success

Provide the user with:
1. The worktree path
2. The branch name
3. Next steps

```
Worktree created successfully!

Branch: feature/jwt-auth
Location: ~/.claude-worktrees/my-express-app/jwt-auth

To work in this worktree:
  cd ~/.claude-worktrees/my-express-app/jwt-auth

Next steps:
1. Use the beads-backed-planning skill to create your implementation plan
2. Start implementing with beads-tdd-execution skill

The worktree is ready for development.
```

## Error Handling

| Error | Response |
|-------|----------|
| Branch already exists | Ask: use existing, delete and recreate, or choose new name |
| Worktree path exists | Ask: use existing, delete and recreate, or choose new path |
| Base branch doesn't exist | Create it from `main` or `origin/main` |
| Uncommitted changes | Offer to stash, commit, or abort |
| Permission error | Report error, suggest checking permissions |
| Beads not accessible | Warn but continue (Beads may need separate init) |

## Cleanup (When Feature is Complete)

When the feature is done and merged, clean up with:

```bash
# Remove the worktree
git worktree remove {worktree_path}

# Delete the local branch (if merged)
git branch -d {branch_prefix}{feature-slug}
```

This cleanup is handled by the `finishing` skill / `finish-and-close` command.

## Important Constraints

- **Always use `bd --no-daemon`** in worktrees
- **Never force-delete branches** unless explicitly requested
- **Keep worktrees organized** in the configured base path
- **Don't modify the base branch** - only create feature branches from it

## Example Session

```
User: I need to set up a worktree for implementing JWT authentication

Claude: I'll create a worktree for JWT authentication.

[Reads .threadwork.yaml]
Configuration:
  base_branch: dev
  branch_prefix: feature/
  worktree_base_path: .claude-worktrees

[Checks git status - clean]

Creating branch: feature/jwt-auth from dev
Creating worktree at: ~/.claude-worktrees/express-api/jwt-auth

[Runs git commands]

✓ Worktree created successfully!

Branch: feature/jwt-auth
Location: ~/.claude-worktrees/express-api/jwt-auth

You can now:
1. cd to the worktree to work there
2. Use beads-backed-planning to create your implementation plan
```
