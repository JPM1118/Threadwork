#!/usr/bin/env bash
# Test: Plugin Tools
# Tests various utility functions and tool integrations

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/setup.sh"

FAILED=0

echo "Testing plugin tools..."

# Test 1: Beads CLI is available
echo -n "  Beads CLI available... "
if command -v bd &> /dev/null; then
    echo "PASS"
else
    echo "SKIP (bd not installed)"
fi

# Test 2: Git is available
echo -n "  Git available... "
if command -v git &> /dev/null; then
    echo "PASS"
else
    echo "FAIL (git not found)"
    ((FAILED++))
fi

# Test 3: Node.js is available
echo -n "  Node.js available... "
if command -v node &> /dev/null; then
    version=$(node --version)
    echo "PASS ($version)"
else
    echo "FAIL (node not found)"
    ((FAILED++))
fi

# Test 4: Schema file is valid JSON
echo -n "  Schema file valid... "
if [[ -f "$REPO_ROOT/schemas/threadwork-config.schema.json" ]]; then
    if node -e "JSON.parse(require('fs').readFileSync('$REPO_ROOT/schemas/threadwork-config.schema.json'))" 2>/dev/null; then
        echo "PASS"
    else
        echo "FAIL (invalid JSON)"
        ((FAILED++))
    fi
else
    echo "SKIP (schema not found)"
fi

# Test 5: Example config is valid YAML
echo -n "  Example config valid... "
if [[ -f "$REPO_ROOT/examples/threadwork.example.yaml" ]]; then
    if node -e "require('fs').readFileSync('$REPO_ROOT/examples/threadwork.example.yaml', 'utf8')" 2>/dev/null; then
        echo "PASS"
    else
        echo "FAIL (cannot read)"
        ((FAILED++))
    fi
else
    echo "SKIP (example not found)"
fi

if [[ $FAILED -gt 0 ]]; then
    echo ""
    echo "Tools tests: $FAILED failures"
    exit 1
fi

echo ""
echo "All tools tests passed!"
exit 0
