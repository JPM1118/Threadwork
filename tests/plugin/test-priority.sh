#!/usr/bin/env bash
# Test: Skill Priority Resolution
# Tests that personal skills shadow plugin skills correctly

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/setup.sh"

FAILED=0

echo "Testing skill priority resolution..."

# Create a personal skill that shadows a threadwork skill
mkdir -p "$HOME/.claude/skills/brainstorming"
cat > "$HOME/.claude/skills/brainstorming/SKILL.md" << 'EOF'
---
name: brainstorming
description: Personal brainstorming override
---

# Personal Brainstorming

PERSONAL_OVERRIDE_MARKER
EOF

# Test 1: Personal skill takes precedence
echo -n "  Personal skills shadow plugin skills... "
result=$(node -e "
const { resolveSkillPath } = require('$REPO_ROOT/lib/skills-core.js');
const path = resolveSkillPath('brainstorming', '$HOME/.claude/skills', '$REPO_ROOT/skills');
const fs = require('fs');
const content = fs.readFileSync(path, 'utf8');
console.log(content.includes('PERSONAL_OVERRIDE_MARKER') ? 'personal' : 'plugin');
" 2>/dev/null || echo "error")
if [[ "$result" == "personal" ]]; then
    echo "PASS"
else
    echo "FAIL (expected personal, got: $result)"
    ((FAILED++))
fi

# Test 2: Explicit threadwork: prefix bypasses shadowing
echo -n "  threadwork: prefix bypasses shadow... "
result=$(node -e "
const { resolveSkillPath } = require('$REPO_ROOT/lib/skills-core.js');
const path = resolveSkillPath('threadwork:brainstorming', '$HOME/.claude/skills', '$REPO_ROOT/skills');
if (path) {
    const fs = require('fs');
    const content = fs.readFileSync(path, 'utf8');
    console.log(content.includes('PERSONAL_OVERRIDE_MARKER') ? 'personal' : 'plugin');
} else {
    console.log('null');
}
" 2>/dev/null || echo "error")
if [[ "$result" == "plugin" ]]; then
    echo "PASS"
else
    echo "FAIL (expected plugin, got: $result)"
    ((FAILED++))
fi

# Test 3: Non-existent skill returns null
echo -n "  Non-existent skill returns null... "
result=$(node -e "
const { resolveSkillPath } = require('$REPO_ROOT/lib/skills-core.js');
const path = resolveSkillPath('nonexistent-skill-xyz', '$HOME/.claude/skills', '$REPO_ROOT/skills');
console.log(path === null ? 'null' : 'found');
" 2>/dev/null || echo "error")
if [[ "$result" == "null" ]]; then
    echo "PASS"
else
    echo "FAIL (expected null, got: $result)"
    ((FAILED++))
fi

if [[ $FAILED -gt 0 ]]; then
    echo ""
    echo "Priority tests: $FAILED failures"
    exit 1
fi

echo ""
echo "All priority tests passed!"
exit 0
