#!/bin/bash

source "$(dirname "$0")/../sowasit.sh"

echo "SoWasIt Bash Client — Complete Workflow"
echo "========================================"
echo ""

echo "Step 1: Create a Chain"
CHAIN_ID="events-$(date +%s)"
response=$(sowasit_chains_create "$CHAIN_ID" "User Events Chain" \
    "Recording user activity events" "private" "data")
chain_name=$(echo "$response" | jq -r '.chain.name')
chain_id=$(echo "$response" | jq -r '.chain.id')
echo "Chain created: $chain_name (ID: $chain_id)"
echo ""

echo "Step 2: Create Multiple Blocks"
declare -a events=(
    '{"type":"user_signup","email":"alice@example.com","name":"Alice"}'
    '{"type":"user_login","email":"alice@example.com","ip":"192.168.1.1"}'
    '{"type":"purchase","email":"alice@example.com","amount":99.99,"product":"Premium Plan"}'
    '{"type":"user_logout","email":"alice@example.com","session_duration":3600}'
)

block_count=0
declare -a block_ids=()
for event in "${events[@]}"; do
    content=$(echo "$event" | jq --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '. + {timestamp: $ts}')
    resp=$(sowasit_blocks_create "$chain_id" "$content")
    block_id=$(echo "$resp" | jq -r '.block.id')
    block_ids+=("$block_id")
    block_count=$((block_count + 1))
    event_type=$(echo "$event" | jq -r '.type')
    echo "Block $block_count created: $event_type ($block_id)"
done
echo ""

echo "Step 3: Export Chain Data"
export_data=$(sowasit_chains_export "$chain_id")
total=$(echo "$export_data" | jq -r '.data.stats.total_blocks // 0')
echo "Total blocks: $total"
echo ""

echo "Step 4: Retrieve Specific Block"
first_block_id="${block_ids[0]}"
details=$(sowasit_blocks_get "$chain_id" "$first_block_id")
echo "Block: $first_block_id"
echo "Data:  $(echo "$details" | jq -c '.data.data')"
echo "Hash:  $(echo "$details" | jq -r '.data.hash' | cut -c1-16)..."
echo ""

echo "Step 5: Get Latest Block"
latest=$(sowasit_blocks_get_latest "$chain_id")
latest_id=$(echo "$latest" | jq -r '.data.id')
latest_hash=$(echo "$latest" | jq -r '.data.hash' | cut -c1-16)
echo "Latest block: $latest_id"
echo "Hash:         ${latest_hash}..."
echo ""

echo "All operations completed successfully!"
