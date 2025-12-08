# /create-beads-backed-plan - Create a Persistent Implementation Plan

Create a structured implementation plan using Beads as the source of truth. The plan becomes an epic with tasks that persist across sessions and conversation compaction.

## Usage

```
/create-beads-backed-plan
```

## What This Command Does

This command invokes the **beads-backed-planning** skill to:

1. Review your design doc or problem statement
2. Create an epic in Beads for the feature
3. Break work into discrete, implementable tasks
4. Link tasks with dependencies (linear chain)
5. Generate a human-readable plan markdown file

## Prerequisites

- Threadwork initialized (`.threadwork.yaml` exists)
- Beads initialized (`bd --no-daemon status` works)
- A design doc or clear understanding of what to build (ideally from `/brainstorm`)

## Execution

Invoke the beads-backed-planning skill:

```
skill: beads-backed-planning
```

The skill will interactively create the epic and tasks, then generate a plan document at `docs/plans/YYYY-MM-DD-{feature-slug}-plan.md`.

## Output

- **Epic** created in Beads with feature description
- **Tasks** created with linear dependencies (`bd ready` returns one at a time)
- **Plan markdown** saved to `docs/plans/` for human review

## Next Steps

After planning is complete:

1. Use `beads-tdd-execution` skill to implement each task
2. Use `verification-before-completion` to verify work
3. Use `code-review` skill between tasks
