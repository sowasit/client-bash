#!/bin/bash

source "$(dirname "$0")/../sowasit.sh"

echo "=== Creating a Chain ==="
CHAIN_ID="my-chain-$(date +%s)"
response=$(sowasit_chains_create "$CHAIN_ID" "My First Chain" \
    "A chain for recording user events" "private" "data")
echo "Chain created: $(echo "$response" | jq -r '.chain.name') (ID: $(echo "$response" | jq -r '.chain.id'))"
echo ""

echo "=== Listing Chains ==="
chains=$(sowasit_chains_list "tenant" "data" 1 10)
count=$(echo "$chains" | jq '.data | length')
echo "Found $count chains"
echo "$chains" | jq -r '.data[] | "- \(.name) (ID: \(.id))"'
echo ""

echo "=== Getting Chain Details ==="
details=$(sowasit_chains_get "$CHAIN_ID")
echo "Name:       $(echo "$details" | jq -r '.data.name')"
echo "Type:       $(echo "$details" | jq -r '.data.type')"
echo "Visibility: $(echo "$details" | jq -r '.data.visibility')"
echo ""

echo "=== Exporting Chain ==="
export_data=$(sowasit_chains_export "$CHAIN_ID")
echo "Total blocks: $(echo "$export_data" | jq -r '.data.stats.total_blocks // 0')"
