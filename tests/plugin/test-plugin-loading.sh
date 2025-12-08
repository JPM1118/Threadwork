#!/usr/bin/env bash
# Test: Plugin Loading and Structure
# Verifies Threadwork plugin files are present and valid

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/setup.sh"

FAILED=0

echo "Testing plugin structure..."

# Test 1: plugin.json exists and is valid JSON
echo -n "  plugin.json exists and valid... "
if [[ -f "$REPO_ROOT/.claude-plugin/plugin.json" ]]; then
    if node -e "JSON.parse(require('fs').readFileSync('$REPO_ROOT/.claude-plugin/plugin.json'))" 2>/dev/null; then
        echo "PASS"
    else
        echo "FAIL (invalid JSON)"
        ((FAILED++))
    fi
else
    echo "FAIL (file not found)"
    ((FAILED++))
fi

# Test 2: Skills directory exists with skills
echo -n "  Skills directory has skills... "
skill_count=$(find "$REPO_ROOT/skills" -name "SKILL.md" 2>/dev/null | wc -l)
if [[ $skill_count -gt 0 ]]; then
    echo "PASS ($skill_count skills found)"
else
    echo "FAIL (no skills found)"
    ((FAILED++))
fi

# Test 3: Required bootstrap skill exists (using-threadwork)
echo -n "  Bootstrap skill exists... "
if [[ -f "$REPO_ROOT/skills/using-threadwork/SKILL.md" ]]; then
    echo "PASS"
else
    echo "FAIL (using-threadwork skill not found)"
    ((FAILED++))
fi

# Test 4: Hooks configuration exists
echo -n "  Hooks configuration exists... "
if [[ -f "$REPO_ROOT/hooks/hooks.json" ]]; then
    if node -e "JSON.parse(require('fs').readFileSync('$REPO_ROOT/hooks/hooks.json'))" 2>/dev/null; then
        echo "PASS"
    else
        echo "FAIL (invalid JSON)"
        ((FAILED++))
    fi
else
    echo "FAIL (file not found)"
    ((FAILED++))
fi

# Test 5: Commands exist
echo -n "  Commands directory has commands... "
cmd_count=$(find "$REPO_ROOT/commands" -name "*.md" 2>/dev/null | wc -l)
if [[ $cmd_count -gt 0 ]]; then
    echo "PASS ($cmd_count commands found)"
else
    echo "FAIL (no commands found)"
    ((FAILED++))
fi

# Test 6: Personal test skill was created by setup
echo -n "  Test fixtures created... "
if [[ -f "$HOME/.claude/skills/personal-test/SKILL.md" ]]; then
    if grep -q "PERSONAL_SKILL_MARKER_12345" "$HOME/.claude/skills/personal-test/SKILL.md"; then
        echo "PASS"
    else
        echo "FAIL (marker not found)"
        ((FAILED++))
    fi
else
    echo "FAIL (test skill not created)"
    ((FAILED++))
fi

if [[ $FAILED -gt 0 ]]; then
    echo ""
    echo "Plugin loading tests: $FAILED failures"
    exit 1
fi

echo ""
echo "All plugin loading tests passed!"
exit 0
