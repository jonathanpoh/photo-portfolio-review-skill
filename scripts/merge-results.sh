#!/usr/bin/env bash
set -euo pipefail

# Portfolio Review: Merge Results
# Merges subagent critique output into review manifest

if [ $# -lt 2 ]; then
    echo "Usage: $0 <review-manifest.json> <subagent-output.txt>"
    echo "Example: $0 ./review-output/review-manifest.json ./subagent-critique.txt"
    exit 1
fi

MANIFEST="$1"
SUBAGENT_OUTPUT="$2"

if [ ! -f "$MANIFEST" ]; then
    echo "Error: Manifest file not found: $MANIFEST"
    exit 1
fi

if [ ! -f "$SUBAGENT_OUTPUT" ]; then
    echo "Error: Subagent output file not found: $SUBAGENT_OUTPUT"
    exit 1
fi

echo "Merging results into manifest..."
echo "This script is a placeholder - implement JSON parsing and merge logic"
echo ""
echo "Suggested approach:"
echo "1. Parse subagent output to extract filename, critique, rating"
echo "2. Use jq to update corresponding entries in manifest JSON"
echo "3. Derive portfolio_tier from rating (8-10=keeper, 6-7=supporting, <=5=cut)"
echo ""
echo "Manual merge for now: Review $SUBAGENT_OUTPUT and update $MANIFEST"
