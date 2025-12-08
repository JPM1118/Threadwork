# Using Threadwork (Meta-Skill)

Establish mandatory workflow for consistently discovering and applying relevant skills before any action.

## Core Principle

**IF A SKILL FOR THE TASK EXISTS, YOU MUST USE IT OR YOU WILL FAIL**

This is not optional. This is not a suggestion. Skills exist because agents fail without them.

## When to Use This Skill

**ALWAYS.** This skill applies to every action you take in a Threadwork-enabled project.

Before doing ANYTHING, check if a skill applies.

## The Pre-Action Protocol

Before every significant action, execute this checklist:

```
┌─────────────────────────────────────────────────────────────┐
│               Pre-Action Protocol Checklist                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  □ 1. IDENTIFY what I'm about to do                         │
│                                                             │
│  □ 2. CHECK if a skill exists for this action               │
│                                                             │
│  □ 3. READ the skill (current version, not memory)          │
│                                                             │
│  □ 4. ANNOUNCE which skill I'm using                        │
│                                                             │
│  □ 5. FOLLOW the skill exactly                              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Available Skills Reference

### Workflow Skills (When to use each)

| Task | Skill to Use |
|------|--------------|
| Exploring a problem | `brainstorming` |
| Setting up feature branch | `worktree-setup` |
| Creating implementation plan | `beads-backed-planning` |
| Executing a single task | `beads-tdd-execution` |
| Running multiple tasks | `executing-plans` |
| Using subagents for tasks | `subagent-driven-development` |
| Landing completed work | `finishing` |

### Quality Skills (When to use each)

| Task | Skill to Use |
|------|--------------|
| Before claiming done | `verification-before-completion` |
| Reviewing code changes | `code-review` |
| Debugging a failure | `systematic-debugging` |
| Finding root cause | `root-cause-tracing` |
| Adding validation | `defense-in-depth` |
| Fixing parallel issues | `dispatching-parallel-agents` |

## Rationalization Blocking

Your brain will try to skip skills. Here are common rationalizations and why they're wrong:

### Rationalization 1: "This is a simple task"

**Your thought:** "This is too simple to need a skill."

**Reality:** Simple tasks have the highest failure rate because people skip rigor.

**Counter:** Simple tasks especially need skills. Follow the process.

### Rationalization 2: "I remember the skill"

**Your thought:** "I know what the skill says, no need to re-read it."

**Reality:** Skills get updated. Your memory may be outdated or incomplete.

**Counter:** Always read the CURRENT version. Skills change.

### Rationalization 3: "The workflow is overkill"

**Your thought:** "All these steps seem excessive for what I'm doing."

**Reality:** The steps exist because agents failed without them.

**Counter:** Every step is there for a reason. Follow them all.

### Rationalization 4: "I'll be careful this time"

**Your thought:** "I'll just be extra careful instead of following the skill."

**Reality:** "Being careful" is not a substitute for a systematic process.

**Counter:** Careful without process still fails. Use the skill.

### Rationalization 5: "This is taking too long"

**Your thought:** "Following all these skills is slowing me down."

**Reality:** Fixing failures takes longer than following skills.

**Counter:** Slow is smooth, smooth is fast. Skills save time overall.

## Skill Discovery Protocol

When you're about to do something, ask:

1. **What category is this action?**
   - Planning? → `brainstorming`, `beads-backed-planning`
   - Executing? → `beads-tdd-execution`, `executing-plans`
   - Debugging? → `systematic-debugging`, `root-cause-tracing`
   - Completing? → `verification-before-completion`, `finishing`
   - Reviewing? → `code-review`

2. **Is there a skill for this specific action?**
   Check the skills directory or the reference table above.

3. **Read the skill NOW**
   Don't rely on memory. Read the current version.

## Transparency Requirement

**Announce which skill you're using.**

When you start using a skill, say so:

```
I'm about to debug this test failure.
Using: systematic-debugging skill

Following the four-phase framework:
1. Investigate...
```

This:
- Keeps the user informed
- Forces you to commit to using the skill
- Creates accountability

## Integration with TodoWrite

When planning tasks, each skill checkpoint becomes a todo item:

```
[Planning Feature X]
- Use brainstorming skill ← todo item
- Create plan with beads-backed-planning skill ← todo item
- Execute Task 1 with beads-tdd-execution skill ← todo item
- Verify with verification-before-completion skill ← todo item
- Code review with code-review skill ← todo item
```

## The Meta-Skill Checklist

Before EVERY action, run through this mentally:

```
□ What am I about to do? _____________
□ Is there a skill for this? □ Yes → Use it  □ No → Proceed carefully
□ Have I read the skill? □ Yes  □ No → Read it now
□ Am I rationalizing skipping? □ No  □ Yes → Override yourself
□ Have I announced which skill? □ Yes  □ No → Announce it
□ Am I following the skill exactly? □ Yes  □ No → Follow it
```

## Common Skill Chains

These actions commonly occur together:

### Chain 1: Implementing a Task
```
beads-tdd-execution → verification-before-completion → code-review
```

### Chain 2: Debugging a Failure
```
systematic-debugging → root-cause-tracing → defense-in-depth
```

### Chain 3: Completing a Feature
```
executing-plans → finishing → /finish-and-close command
```

### Chain 4: Starting New Work
```
brainstorming → worktree-setup → beads-backed-planning
```

## Error Handling

| Situation | Response |
|-----------|----------|
| No skill exists for action | Proceed carefully, consider if skill should be created |
| Skill conflicts with situation | Follow skill first, then note discrepancy |
| Skill seems outdated | Follow it anyway, report for update later |
| Not sure which skill | Pick the closest match, announce your choice |
| Multiple skills apply | Use them in logical order |

## The Threadwork Workflow Overview

```
┌─────────────────────────────────────────────────────────────┐
│                  Complete Threadwork Flow                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  /init                                                      │
│     ↓                                                       │
│  brainstorming (explore problem)                            │
│     ↓                                                       │
│  worktree-setup (create branch)                             │
│     ↓                                                       │
│  beads-backed-planning (create tasks)                       │
│     ↓                                                       │
│  For each task:                                             │
│     beads-tdd-execution (implement)                         │
│        ↓                                                    │
│     verification-before-completion (verify)                 │
│        ↓                                                    │
│     code-review (review)                                    │
│        ↓                                                    │
│     (if issues: systematic-debugging, root-cause-tracing)   │
│     ↓                                                       │
│  finishing (assess readiness)                               │
│     ↓                                                       │
│  /finish-and-close (land code)                              │
│                                                             │
│  Throughout: using-threadwork (this skill)                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Key Beads Commands Reference

Always use `--no-daemon` with all Beads commands:

```bash
bd --no-daemon status         # Check Beads status
bd --no-daemon ready          # Get next ready task
bd --no-daemon show {id}      # View task/epic details
bd --no-daemon create ...     # Create new issue
bd --no-daemon edit ...       # Update issue
bd --no-daemon close ...      # Close issue
```

## Key Constraints (Memorize These)

1. **Always use `bd --no-daemon`** for all Beads commands
2. **Subagents NEVER create issues** - they report, orchestrator decides
3. **Beads is source of truth** - markdown is regenerable
4. **Verify before claiming complete** - no assumptions
5. **TDD is mandatory** - RED before GREEN
6. **Use skills or fail** - this is not optional

## Final Reminder

Every time you're about to do something, ask:

> "Is there a skill for this? If yes, am I using it?"

If the answer is no, you're about to fail. Go use the skill.
