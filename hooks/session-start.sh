#!/bin/bash
# Threadwork Session Start Hook
# Injects workflow guidance at the start of each Claude Code session

# Output JSON with workflow context for Claude
cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": "## Threadwork Workflow Guide\n\nYou have the Threadwork plugin installed for structured development workflows.\n\n### Workflow Phases\n\n1. **Brainstorming** → Use 'brainstorming' skill to explore problem space\n2. **Worktree Setup** → Use 'worktree-setup' skill to create isolated branch\n3. **Planning** → Use 'beads-backed-planning' skill to create epic + tasks\n4. **Execution** → Use 'beads-tdd-execution' skill (RED-GREEN-REFACTOR)\n5. **Finishing** → Use 'finishing' skill to assess and land code\n\n### Key Commands\n\n- '/init' - Initialize Threadwork in a project\n- '/finish-and-close' - Complete feature and close epic\n\n### Critical Constraints\n\n- **Always use 'bd --no-daemon'** for all Beads commands\n- **Subagents NEVER create issues** - report discoveries instead\n- **Beads is source of truth** - markdown is regenerable\n- **TDD flow: RED → GREEN → REFACTOR** - tests fail first\n\n### Check for In-Progress Work\n\nRun 'bd --no-daemon status' to see if there's work in progress from a previous session.\n\n---\n*Threadwork: Structured workflows with persistent memory*"
  }
}
EOF

exit 0