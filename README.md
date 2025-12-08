# Threadwork

A Claude Code plugin for structured development workflows with persistent memory.

Combines workflow orchestration patterns from [Superpowers](https://github.com/obra/superpowers) with persistent issue tracking from [Beads](https://github.com/steveyegge/beads).

## What It Does

- **Plans become persistent tasks** - Work survives conversation compaction
- **TDD-driven execution** - RED → GREEN → REFACTOR flow
- **Dependency tracking** - `bd ready` always shows what's next
- **Session continuity** - Pick up exactly where you left off
- **Quality gates** - Code review between tasks, verification before completion

## Installation

```bash
# Add the marketplace (one-time)
/plugin marketplace add JPM1118/Threadwork

# Install the plugin
/plugin install threadwork@Threadwork
```

## Quick Start

```bash
# 1. Initialize in your project
/init

# 2. Brainstorm the feature (optional)
# Use the brainstorming skill to explore the problem

# 3. Set up worktree
# Use worktree-setup skill to create isolated branch

# 4. Create plan
# Use beads-backed-planning skill to create epic + tasks

# 5. Execute tasks
# Use beads-tdd-execution skill for each task
# Or use subagent-driven-development for autonomous execution

# 6. Finish
# Use finishing skill to land the code
```

## Plugin Structure

```
threadwork/
├── .claude-plugin/
│   └── plugin.json                    # Plugin manifest
├── commands/
│   ├── init.md                        # /init - setup command
│   └── finish-and-close.md            # /finish-and-close - completion command
├── skills/
│   ├── brainstorming/                 # Explore problem space
│   ├── worktree-setup/                # Create feature branch + worktree
│   ├── beads-backed-planning/         # Create epic + tasks
│   ├── beads-tdd-execution/           # TDD implementation
│   ├── executing-plans/               # Staged execution with checkpoints
│   ├── subagent-driven-development/   # Autonomous task execution
│   ├── finishing/                     # Assess and land code
│   ├── verification-before-completion/ # Evidence-based completion
│   ├── code-review/                   # Quality gate between tasks
│   ├── systematic-debugging/          # Root cause discovery
│   ├── root-cause-tracing/            # Deep debugging
│   ├── defense-in-depth/              # Multi-layer validation
│   ├── dispatching-parallel-agents/   # Concurrent problem solving
│   ├── using-threadwork/              # Meta-skill for workflow discipline
│   ├── condition-based-waiting/       # Wait for conditions, not time
│   ├── testing-anti-patterns/         # Avoid common testing mistakes
│   ├── requesting-code-review/        # Dispatch code review agent
│   ├── sharing-skills/                # Contribute skills upstream
│   ├── testing-skills-with-subagents/ # Verify skills work under pressure
│   └── writing-skills/                # Create new skills with TDD
├── hooks/
│   ├── hooks.json                     # Hook registration
│   └── session-start.sh               # Session startup script
├── schemas/
│   └── threadwork-config.schema.json  # Config validation
└── examples/
    └── threadwork.example.yaml        # Example configuration
```

## Workflow

```
┌─────────────────────────────────────────────────────────────┐
│                    Threadwork Workflow                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. /init              → .threadwork.yaml + bd init         │
│  2. brainstorming      → design doc (markdown)              │
│  3. worktree-setup     → feature branch + worktree          │
│  4. beads-planning     → epic + tasks in Beads              │
│  5. For each task:                                          │
│     - beads-tdd-execution (implement)                       │
│     - verification-before-completion (verify)               │
│     - code-review (quality gate)                            │
│  6. finishing          → skill decides, command executes    │
│  7. close epic         → Beads                              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Configuration

After running `/init`, your project will have `.threadwork.yaml`:

```yaml
# Branching
base_branch: dev
branch_prefix: feature/

# Beads
beads_metadata_branch: beads-metadata

# Review
max_review_cycles: 3

# Paths
worktree_base_path: .claude-worktrees
plan_docs_path: docs/plans
```

## Skills Reference

### Workflow Skills

| Skill | Purpose |
|-------|---------|
| `brainstorming` | Explore problem space, produce design document |
| `worktree-setup` | Create git worktree for isolated development |
| `beads-backed-planning` | Create epic + tasks in Beads |
| `beads-tdd-execution` | Implement task using TDD (RED-GREEN-REFACTOR) |
| `executing-plans` | Staged execution with checkpoints between batches |
| `subagent-driven-development` | Autonomous execution with code review gates |
| `finishing` | Assess readiness, determine landing strategy |

### Quality Skills

| Skill | Purpose |
|-------|---------|
| `verification-before-completion` | Require concrete evidence before claiming done |
| `code-review` | Dispatch reviewer, handle feedback systematically |
| `systematic-debugging` | Four-phase framework for root cause discovery |
| `root-cause-tracing` | Trace problems to their source, not symptoms |
| `defense-in-depth` | Validate at every layer data traverses |
| `dispatching-parallel-agents` | Solve independent problems concurrently |
| `condition-based-waiting` | Wait for conditions, not arbitrary timeouts |
| `testing-anti-patterns` | Avoid common testing mistakes |

### Meta Skills

| Skill | Purpose |
|-------|---------|
| `using-threadwork` | Ensure skills are discovered and used consistently |
| `requesting-code-review` | Dispatch code reviewer agent |
| `sharing-skills` | Contribute skills to upstream repository |
| `testing-skills-with-subagents` | Verify skills work under pressure |
| `writing-skills` | Create new skills using TDD methodology |

## Commands

### /init
Initialize Threadwork in a project. Detects existing configuration and proposes sensible defaults.

### /finish-and-close
Complete a feature and close the epic. Handles merge or PR creation based on the finishing skill's assessment.

## Key Principles

1. **Beads is source of truth** - Markdown is regenerable
2. **Subagents never create issues** - They report, orchestrator decides
3. **Always use `bd --no-daemon`** - Avoids worktree path confusion
4. **TDD is mandatory** - RED before GREEN, always
5. **Verify before claiming complete** - No assumptions, only evidence
6. **Use skills or fail** - Skills exist because agents fail without them
7. **Orchestrator owns lifecycle** - Status changes, closing tasks

## Prerequisites

- [Beads CLI](https://github.com/steveyegge/beads) installed: `npm install -g @anthropic/beads`
- Git repository initialized
- GitHub CLI (`gh`) for PR creation (optional)

## Documentation

- [Design Decisions](project_docs/DESIGN_DECISIONS.md) - All architectural decisions
- [Project Brief](project_docs/PROJECT_BRIEF.md) - High-level overview

## Credits

Inspired by:
- [Superpowers](https://github.com/obra/superpowers) - Workflow orchestration patterns
- [Beads](https://github.com/steveyegge/beads) - Persistent memory and issue tracking

## License

MIT
