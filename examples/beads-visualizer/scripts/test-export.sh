#!/bin/bash
# Test script for export-beads.sh
# Tests:
# 1. Script creates public/data/beads.json
# 2. Output is valid JSON

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "Testing export-beads.sh..."

# Test 1: Script exists and is executable
if [ ! -x "$SCRIPT_DIR/export-beads.sh" ]; then
    echo "FAIL: export-beads.sh does not exist or is not executable"
    exit 1
fi
echo "✓ Script exists and is executable"

# Run the export script
"$SCRIPT_DIR/export-beads.sh"

# Test 2: Output file exists
OUTPUT_FILE="$PROJECT_DIR/public/data/beads.json"
if [ ! -f "$OUTPUT_FILE" ]; then
    echo "FAIL: $OUTPUT_FILE was not created"
    exit 1
fi
echo "✓ Output file created"

# Change to project directory for relative path access
cd "$PROJECT_DIR"

# Test 3: Output is valid JSON (use node to parse with relative path)
if ! node -e "JSON.parse(require('fs').readFileSync('./public/data/beads.json', 'utf8'))" 2>/dev/null; then
    echo "FAIL: Output is not valid JSON"
    exit 1
fi
echo "✓ Output is valid JSON"

# Test 4: Output is an array
if ! node -e "const d=JSON.parse(require('fs').readFileSync('./public/data/beads.json', 'utf8')); if(!Array.isArray(d)) process.exit(1)" 2>/dev/null; then
    echo "FAIL: Output is not an array"
    exit 1
fi
echo "✓ Output is an array"

echo ""
echo "All tests passed! ✓"
