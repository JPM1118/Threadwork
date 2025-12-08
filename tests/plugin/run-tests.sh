#!/usr/bin/env bash
# Threadwork Plugin Test Suite Runner
# Run plugin tests with optional integration tests

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Test configuration
VERBOSE=false
RUN_INTEGRATION=false
SINGLE_TEST=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  -i, --integration  Include integration tests (requires Claude Code)"
    echo "  -v, --verbose      Show full test output"
    echo "  -t, --test NAME    Run only the specified test"
    echo "  -h, --help         Show this help message"
    exit 0
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -i|--integration) RUN_INTEGRATION=true; shift ;;
        -v|--verbose) VERBOSE=true; shift ;;
        -t|--test) SINGLE_TEST="$2"; shift 2 ;;
        -h|--help) usage ;;
        *) echo "Unknown option: $1"; usage ;;
    esac
done

# Build test list
TESTS=()
if [[ -n "$SINGLE_TEST" ]]; then
    TESTS+=("$SINGLE_TEST")
else
    # Basic tests (always run)
    TESTS+=("test-plugin-loading.sh")
    TESTS+=("test-skills-core.sh")

    # Integration tests (optional)
    if [[ "$RUN_INTEGRATION" == "true" ]]; then
        TESTS+=("test-tools.sh")
        TESTS+=("test-priority.sh")
    fi
fi

# Run tests
PASSED=0
FAILED=0
SKIPPED=0

echo "Running Threadwork Plugin Tests"
echo "================================"
echo ""

for test in "${TESTS[@]}"; do
    test_file="$SCRIPT_DIR/$test"

    if [[ ! -f "$test_file" ]]; then
        echo -e "${YELLOW}SKIP${NC} $test (file not found)"
        ((SKIPPED++))
        continue
    fi

    # Ensure executable
    chmod +x "$test_file"

    echo -n "Running $test... "
    start_time=$(date +%s)

    if [[ "$VERBOSE" == "true" ]]; then
        echo ""
        if bash "$test_file"; then
            end_time=$(date +%s)
            echo -e "${GREEN}PASS${NC} ($((end_time - start_time))s)"
            ((PASSED++))
        else
            end_time=$(date +%s)
            echo -e "${RED}FAIL${NC} ($((end_time - start_time))s)"
            ((FAILED++))
        fi
    else
        if output=$(bash "$test_file" 2>&1); then
            end_time=$(date +%s)
            echo -e "${GREEN}PASS${NC} ($((end_time - start_time))s)"
            ((PASSED++))
        else
            end_time=$(date +%s)
            echo -e "${RED}FAIL${NC} ($((end_time - start_time))s)"
            echo "$output"
            ((FAILED++))
        fi
    fi
done

# Summary
echo ""
echo "================================"
echo "Results: $PASSED passed, $FAILED failed, $SKIPPED skipped"

if [[ $FAILED -gt 0 ]]; then
    exit 1
fi
exit 0
