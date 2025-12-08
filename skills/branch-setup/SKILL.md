# Branch Setup Skill

Create a feature branch for isolated development with proper configuration.

## When to Use This Skill

Use this skill when:
- Starting work on a new feature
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

### Step 5: Verify Beads Accessible

Verify Beads can access metadata from the feature branch:

```bash
bd status
```

### Step 6: Report Success

Provide the user with:
1. The branch name
2. Next steps

```
Feature branch created successfully!

Branch: feature/jwt-auth

Next steps:
1. Use the beads-backed-planning skill to create your implementation plan
2. Start implementing with beads-tdd-execution skill

The branch is ready for development.
```

## Error Handling

| Error | Response |
|-------|----------|
| Branch already exists | Ask: use existing, delete and recreate, or choose new name |
| Base branch doesn't exist | Create it from `main` or `origin/main` |
| Uncommitted changes | Offer to stash, commit, or abort |
| Permission error | Report error, suggest checking permissions |
| Beads not accessible | Warn but continue (Beads may need separate init) |

## Cleanup (When Feature is Complete)

When the feature is done and merged, clean up with:

```bash
# Delete the local branch (if merged)
git branch -d {branch_prefix}{feature-slug}
```

This cleanup is handled by the `finishing` skill / `finish-and-close` command.

## Important Constraints

- **Never force-delete branches** unless explicitly requested
- **Don't modify the base branch** - only create feature branches from it

## Example Session

```
User: I need to set up a branch for implementing JWT authentication

Claude: I'll create a feature branch for JWT authentication.

[Reads .threadwork.yaml]
Configuration:
  base_branch: dev
  branch_prefix: feature/

[Checks git status - clean]

Creating branch: feature/jwt-auth from dev

[Runs git commands]

Feature branch created successfully!

Branch: feature/jwt-auth

You can now:
1. Use beads-backed-planning to create your implementation plan
2. Start implementing with beads-tdd-execution
```
