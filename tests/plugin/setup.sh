#!/usr/bin/env bash
# Threadwork Plugin Test Setup
# Creates isolated test environment for plugin tests

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Create isolated test environment
export TEST_HOME=$(mktemp -d)
export HOME="$TEST_HOME"

cleanup_test_env() {
    if [[ -d "$TEST_HOME" ]]; then
        rm -rf "$TEST_HOME"
    fi
}

# Register cleanup on exit
trap cleanup_test_env EXIT

# Create Claude Code config directories
mkdir -p "$HOME/.claude/skills"
mkdir -p "$HOME/.claude-plugin"

# Copy plugin files to test location
cp -r "$REPO_ROOT/skills" "$HOME/.claude/" 2>/dev/null || true
cp -r "$REPO_ROOT/lib" "$HOME/.claude/" 2>/dev/null || true

# Create test skill for verification
mkdir -p "$HOME/.claude/skills/personal-test"
cat > "$HOME/.claude/skills/personal-test/SKILL.md" << 'EOF'
---
name: personal-test
description: Test skill for plugin verification
---

# Personal Test Skill

PERSONAL_SKILL_MARKER_12345

This skill exists only for testing purposes.
EOF

# Create project-level test skill
mkdir -p "$TEST_HOME/test-project/.claude/skills/project-test"
cat > "$TEST_HOME/test-project/.claude/skills/project-test/SKILL.md" << 'EOF'
---
name: project-test
description: Project-level test skill
---

# Project Test Skill

PROJECT_SKILL_MARKER_67890

This skill exists only for testing purposes.
EOF

echo "Test environment created at: $TEST_HOME"

# Export for use by tests
export cleanup_test_env
