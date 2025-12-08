#!/usr/bin/env bash
# Test: Skills Core Library
# Tests the lib/skills-core.js utilities

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/setup.sh"

FAILED=0

echo "Testing skills-core library..."

# Test 1: Library file exists
echo -n "  skills-core.js exists... "
if [[ -f "$REPO_ROOT/lib/skills-core.js" ]]; then
    echo "PASS"
else
    echo "FAIL (file not found)"
    ((FAILED++))
fi

# Test 2: Library has valid syntax
echo -n "  skills-core.js valid syntax... "
if node -c "$REPO_ROOT/lib/skills-core.js" 2>/dev/null; then
    echo "PASS"
else
    echo "FAIL (syntax error)"
    ((FAILED++))
fi

# Test 3: Library exports expected functions
echo -n "  Library exports functions... "
exports=$(node -e "console.log(Object.keys(require('$REPO_ROOT/lib/skills-core.js')).join(','))" 2>/dev/null || echo "")
expected="extractFrontmatter,findSkillsInDir,resolveSkillPath,checkForUpdates,stripFrontmatter"
if [[ "$exports" == "$expected" ]]; then
    echo "PASS"
else
    echo "FAIL (expected: $expected, got: $exports)"
    ((FAILED++))
fi

# Test 4: extractFrontmatter works
echo -n "  extractFrontmatter works... "
result=$(node -e "
const { extractFrontmatter } = require('$REPO_ROOT/lib/skills-core.js');
const content = '---\nname: test\ndescription: A test\n---\n# Content';
const fm = extractFrontmatter(content);
console.log(fm.name + '|' + fm.description);
" 2>/dev/null || echo "")
if [[ "$result" == "test|A test" ]]; then
    echo "PASS"
else
    echo "FAIL (got: $result)"
    ((FAILED++))
fi

# Test 5: stripFrontmatter works
echo -n "  stripFrontmatter works... "
result=$(node -e "
const { stripFrontmatter } = require('$REPO_ROOT/lib/skills-core.js');
const content = '---\nname: test\n---\n# Content';
console.log(stripFrontmatter(content));
" 2>/dev/null || echo "")
if [[ "$result" == "# Content" ]]; then
    echo "PASS"
else
    echo "FAIL (got: $result)"
    ((FAILED++))
fi

# Test 6: findSkillsInDir finds skills
echo -n "  findSkillsInDir finds skills... "
result=$(node -e "
const { findSkillsInDir } = require('$REPO_ROOT/lib/skills-core.js');
const skills = findSkillsInDir('$REPO_ROOT/skills', 'threadwork');
console.log(skills.length);
" 2>/dev/null || echo "0")
if [[ $result -gt 0 ]]; then
    echo "PASS ($result skills found)"
else
    echo "FAIL (no skills found)"
    ((FAILED++))
fi

if [[ $FAILED -gt 0 ]]; then
    echo ""
    echo "Skills-core tests: $FAILED failures"
    exit 1
fi

echo ""
echo "All skills-core tests passed!"
exit 0
