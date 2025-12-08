#!/bin/bash
# Export Beads issues to JSON for the visualizer
# Output: public/data/beads.json

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
OUTPUT_DIR="$PROJECT_DIR/public/data"
OUTPUT_FILE="$OUTPUT_DIR/beads.json"

# Ensure output directory exists
mkdir -p "$OUTPUT_DIR"

# Get all issue IDs (extract first column from bd list output)
ISSUE_IDS=$(bd --no-daemon list 2>/dev/null | awk '{print $1}' | tr '\n' ' ')

if [ -z "$ISSUE_IDS" ]; then
    # No issues - output empty array
    echo "[]" > "$OUTPUT_FILE"
    echo "No issues found. Created empty array."
else
    # Export all issues as JSON
    bd --no-daemon show --json $ISSUE_IDS > "$OUTPUT_FILE"
    echo "Exported issues to $OUTPUT_FILE"
fi
