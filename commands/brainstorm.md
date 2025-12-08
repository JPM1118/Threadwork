# /brainstorm - Explore a Problem Space

Start a brainstorming session to explore a feature or problem before implementation planning.

## Usage

```
/brainstorm
```

## What This Command Does

This command invokes the **brainstorming** skill to guide you through:

1. Understanding requirements and constraints
2. Exploring the existing codebase
3. Evaluating implementation approaches
4. Making key design decisions
5. Producing a design document

## Prerequisites

- Threadwork should be initialized (`.threadwork.yaml` exists)
- You have a feature idea or problem to explore

## Execution

Invoke the brainstorming skill:

```
skill: brainstorming
```

The skill will interactively guide you through the brainstorming process and produce a design document at `docs/designs/YYYY-MM-DD-{feature-slug}-design.md`.

## Output

- Design document saved to `docs/designs/`
- Clear problem definition and constraints
- Documented design decisions with rationale
- Ready for `beads-backed-planning` skill

## Next Steps

After brainstorming is complete:

1. Use `worktree-setup` to create a feature branch
2. Use `beads-backed-planning` to break the design into tasks
