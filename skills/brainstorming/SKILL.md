# Brainstorming Skill

Explore a problem space and produce a design document that can inform implementation planning.

## When to Use This Skill

Use this skill when:

- Starting work on a new feature with unclear requirements
- Exploring different implementation approaches
- Need to understand existing code before planning changes
- Want to document design decisions before coding

## Purpose

Brainstorming is the **discovery phase** before planning. The output is a design document that:

- Captures the problem being solved
- Documents constraints and requirements
- Explores implementation approaches
- Makes key design decisions
- Prepares for the planning phase

## Skill Workflow

### Step 1: Understand the Request

Clarify with the user:

- **What problem are we solving?** (the "why")
- **What are the constraints?** (time, compatibility, dependencies)
- **What does success look like?** (acceptance criteria)
- **Are there existing patterns to follow?** (codebase conventions)

### Step 2: Explore the Codebase

Investigate relevant areas:

```bash
# Find related files
find . -name "*.ts" | xargs grep -l "{relevant_term}"

# Understand existing patterns
cat src/{relevant_directory}/

# Check for existing tests
ls -la src/**/__tests__/
```

Document what you find:

- Existing implementations to follow
- Patterns used in the codebase
- Potential conflicts or integration points
- Technical constraints

### Step 3: Consider Approaches

For each viable approach, evaluate:

| Criteria          | Approach A | Approach B | Approach C |
| ----------------- | ---------- | ---------- | ---------- |
| Complexity        |            |            |            |
| Risk              |            |            |            |
| Maintainability   |            |            |            |
| Performance       |            |            |            |
| Time to implement |            |            |            |

### Step 4: Make Decisions

For each key decision point:

1. State the question
2. List the options
3. Explain the trade-offs
4. Make a recommendation (or ask for user input)

### Step 5: Produce Design Document

Create a design document at: `docs/designs/YYYY-MM-DD-{feature-slug}-design.md`

**Template:**

```markdown
# {Feature Name} - Design Document

**Author:** {name}
**Date:** {YYYY-MM-DD}
**Status:** Draft | Review | Approved

## Problem Statement

{What problem are we solving? Why does it matter?}

## Goals

- {Goal 1}
- {Goal 2}
- {Goal 3}

## Non-Goals

- {What we're explicitly NOT doing}

## Background

{Context needed to understand the problem}

### Existing Implementation

{What exists today? How does it work?}

### Constraints

- {Constraint 1}
- {Constraint 2}

## Proposed Solution

### Overview

{High-level description of the approach}

### Architecture

{How it fits into the existing system}

```

{ASCII diagram if helpful}

```

### Key Components

#### Component 1: {Name}

**Purpose:** {What it does}
**Location:** {Where it lives}
**Interfaces:** {How it connects}

#### Component 2: {Name}

{...}

## Design Decisions

### Decision 1: {Question}

**Options:**
1. {Option A} - {brief description}
2. {Option B} - {brief description}

**Decision:** {Which option and why}

**Trade-offs:** {What we're giving up}

### Decision 2: {Question}

{...}

## Implementation Plan

{High-level phases - details will be in the Beads-backed plan}

1. {Phase 1}
2. {Phase 2}
3. {Phase 3}

## Testing Strategy

- Unit tests: {approach}
- Integration tests: {approach}
- Manual testing: {scenarios}

## Security Considerations

{Any security implications}

## Open Questions

- [ ] {Question that needs resolution}
- [ ] {Another question}

## References

- {Link to related docs}
- {Link to relevant code}
```

### Step 6: Review with User

Present the design document and ask:

- Does this capture the problem correctly?
- Are there missing constraints?
- Do you agree with the design decisions?
- Ready to proceed to planning?

## Output

The brainstorming skill produces:

1. **Design document** saved to `docs/designs/`
2. **Clear understanding** of what to build
3. **Documented decisions** with rationale
4. **Input for planning** - the next skill can reference this doc

## When to Stop Brainstorming

Move to planning when:

- [ ] Problem is clearly defined
- [ ] Constraints are documented
- [ ] Key decisions are made (or flagged as open)
- [ ] User approves the approach
- [ ] Implementation path is clear enough to break into tasks

## Error Handling

| Situation                 | Response                                   |
| ------------------------- | ------------------------------------------ |
| Requirements too vague    | Ask clarifying questions before proceeding |
| Multiple valid approaches | Present trade-offs, let user decide        |
| Blocked by missing info   | Document the blocker, ask user for input   |
| Scope too large           | Suggest breaking into multiple features    |

## Important Constraints

- **This skill does NOT create Beads issues** - that's the planning skill
- **Focus on the "why" and "what"** - implementation details come later
- **Document decisions and rationale** - future you will thank present you
- **Don't gold-plate** - capture enough to plan, not a PhD thesis

## Example Session

```
User: I need to add JWT authentication to our Express API

Claude: I'll help you design JWT authentication for your API. Let me explore the problem space.

[Asks clarifying questions]
- What endpoints need protection?
- Do you need refresh tokens?
- What's the token lifetime?
- Any existing auth to integrate with?

[Explores codebase]
Found: src/middleware/ (existing middleware pattern)
Found: src/routes/auth.ts (placeholder auth routes)
Found: No existing JWT implementation

[Creates design document]
Saving to: docs/designs/2025-01-15-jwt-auth-design.md

Key decisions documented:
1. Token storage: httpOnly cookies (more secure than localStorage)
2. Token lifetime: 15 minutes access, 7 days refresh
3. Middleware location: src/middleware/auth.ts

Design document ready for review. Shall I walk through the key decisions?

[After approval]
Design approved. Ready to proceed to planning with beads-backed-planning skill.
```
