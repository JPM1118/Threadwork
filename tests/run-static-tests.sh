#!/bin/bash
# Threadwork Static Validation Tests
# Run from repository root: ./tests/run-static-tests.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Convert MSYS/Cygwin path (/c/Users/...) to Windows-style (C:/Users/...) for Python
# This handles both Unix systems (no change) and Windows Git Bash
ROOT_DIR_PY=$(echo "$ROOT_DIR" | sed 's|^/\([a-zA-Z]\)/|\1:/|')

echo "========================================"
echo "Threadwork Static Validation Tests"
echo "========================================"
echo ""

PASS=0
FAIL=0

# Helper function to validate JSON using uv + python
validate_json() {
    local filepath="$1"
    uv run python -c "import json; json.load(open('$filepath'))" 2>/dev/null
    return $?
}

# Test 1: Plugin manifest is valid JSON
echo "Test 1: Plugin manifest validation"
if validate_json "$ROOT_DIR_PY/.claude-plugin/plugin.json"; then
    echo "  ✓ plugin.json is valid JSON"
    ((PASS++))
else
    echo "  ✗ plugin.json is NOT valid JSON"
    ((FAIL++))
fi

# Check required fields
if uv run python -c "import json; d=json.load(open('$ROOT_DIR_PY/.claude-plugin/plugin.json')); assert 'name' in d and 'version' in d and 'description' in d" 2>/dev/null; then
    echo "  ✓ plugin.json has required fields (name, version, description)"
    ((PASS++))
else
    echo "  ✗ plugin.json missing required fields"
    ((FAIL++))
fi
echo ""

# Test 2: Session-start hook outputs valid JSON
echo "Test 2: Session-start hook validation"
if [ -f "$ROOT_DIR/hooks/session-start.sh" ]; then
    echo "  ✓ session-start.sh exists"
    ((PASS++))
else
    echo "  ✗ session-start.sh does NOT exist"
    ((FAIL++))
fi

if bash "$ROOT_DIR/hooks/session-start.sh" | uv run python -c "import json,sys; json.load(sys.stdin)" 2>/dev/null; then
    echo "  ✓ session-start.sh outputs valid JSON"
    ((PASS++))
else
    echo "  ✗ session-start.sh does NOT output valid JSON"
    ((FAIL++))
fi

# Check for required field
if bash "$ROOT_DIR/hooks/session-start.sh" | uv run python -c "import json,sys; d=json.load(sys.stdin); assert 'hookSpecificOutput' in d" 2>/dev/null; then
    echo "  ✓ session-start.sh has hookSpecificOutput field"
    ((PASS++))
else
    echo "  ✗ session-start.sh missing hookSpecificOutput field"
    ((FAIL++))
fi
echo ""

# Test 3: All SKILL.md files exist and are non-empty
echo "Test 3: Skill files validation"
EXPECTED_SKILLS=(
    "brainstorming"
    "worktree-setup"
    "beads-backed-planning"
    "beads-tdd-execution"
    "executing-plans"
    "subagent-driven-development"
    "finishing"
    "verification-before-completion"
    "code-review"
    "systematic-debugging"
    "root-cause-tracing"
    "defense-in-depth"
    "dispatching-parallel-agents"
    "using-threadwork"
    "condition-based-waiting"
    "requesting-code-review"
    "sharing-skills"
    "testing-anti-patterns"
    "testing-skills-with-subagents"
    "writing-skills"
)

for skill in "${EXPECTED_SKILLS[@]}"; do
    skill_file="$ROOT_DIR/skills/$skill/SKILL.md"
    if [ -f "$skill_file" ] && [ -s "$skill_file" ]; then
        echo "  ✓ $skill/SKILL.md exists and is non-empty"
        ((PASS++))
    else
        echo "  ✗ $skill/SKILL.md missing or empty"
        ((FAIL++))
    fi
done
echo ""

# Test 4: Command files exist
echo "Test 4: Command files validation"
EXPECTED_COMMANDS=("init" "finish-and-close")

for cmd in "${EXPECTED_COMMANDS[@]}"; do
    cmd_file="$ROOT_DIR/commands/$cmd.md"
    if [ -f "$cmd_file" ] && [ -s "$cmd_file" ]; then
        echo "  ✓ commands/$cmd.md exists and is non-empty"
        ((PASS++))
    else
        echo "  ✗ commands/$cmd.md missing or empty"
        ((FAIL++))
    fi
done
echo ""

# Test 5: Schema file is valid JSON
echo "Test 5: Schema validation"
if validate_json "$ROOT_DIR_PY/schemas/threadwork-config.schema.json"; then
    echo "  ✓ threadwork-config.schema.json is valid JSON"
    ((PASS++))
else
    echo "  ✗ threadwork-config.schema.json is NOT valid JSON"
    ((FAIL++))
fi
echo ""

# Test 6: hooks.json is valid JSON
echo "Test 6: Hooks configuration validation"
if validate_json "$ROOT_DIR_PY/hooks/hooks.json"; then
    echo "  ✓ hooks.json is valid JSON"
    ((PASS++))
else
    echo "  ✗ hooks.json is NOT valid JSON"
    ((FAIL++))
fi
echo ""

# Test 7: Example config is valid YAML (basic check - file exists and is non-empty)
echo "Test 7: Example configuration validation"
if [ -f "$ROOT_DIR/examples/threadwork.example.yaml" ] && [ -s "$ROOT_DIR/examples/threadwork.example.yaml" ]; then
    echo "  ✓ threadwork.example.yaml exists and is non-empty"
    ((PASS++))
else
    echo "  ✗ threadwork.example.yaml missing or empty"
    ((FAIL++))
fi
echo ""

# Test 8: Marketplace manifest is valid JSON (for local development testing)
echo "Test 8: Marketplace manifest validation"
if validate_json "$ROOT_DIR_PY/.claude-plugin/marketplace.json"; then
    echo "  ✓ marketplace.json is valid JSON"
    ((PASS++))
else
    echo "  ✗ marketplace.json is NOT valid JSON"
    ((FAIL++))
fi

# Check required fields
if uv run python -c "import json; d=json.load(open('$ROOT_DIR_PY/.claude-plugin/marketplace.json')); assert 'name' in d and 'owner' in d and 'plugins' in d" 2>/dev/null; then
    echo "  ✓ marketplace.json has required fields (name, owner, plugins)"
    ((PASS++))
else
    echo "  ✗ marketplace.json missing required fields"
    ((FAIL++))
fi
echo ""

# Summary
echo "========================================"
echo "Test Summary"
echo "========================================"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo ""

if [ $FAIL -eq 0 ]; then
    echo "All tests passed! ✓"
    exit 0
else
    echo "Some tests failed! ✗"
    exit 1
fi
