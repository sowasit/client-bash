#!/bin/bash

source "$(dirname "$0")/../sowasit.sh"

CHAIN_ID="${CHAIN_ID:?Set CHAIN_ID to an existing chain ID}"

echo "=== Creating a Block ==="
content=$(jq -n \
    --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    '{event: "user_signup", email: "john@example.com", firstName: "John", lastName: "Doe", timestamp: $ts}')
response=$(sowasit_blocks_create "$CHAIN_ID" "$content")
BLOCK_ID=$(echo "$response" | jq -r '.block.id')
echo "Block created: $BLOCK_ID"
echo "Hash: $(echo "$response" | jq -r '.block.hash')"
echo ""

echo "=== Listing Blocks ==="
blocks=$(sowasit_blocks_list "$CHAIN_ID" 50 0)
count=$(echo "$blocks" | jq '.data | length')
echo "Found $count blocks"
echo "$blocks" | jq -r '.data[0:5][] | "- \(.id) at \(.created_at)"'
echo ""

echo "=== Getting Block Details ==="
details=$(sowasit_blocks_get "$CHAIN_ID" "$BLOCK_ID")
echo "Block ID: $(echo "$details" | jq -r '.data.id')"
echo "Data:     $(echo "$details" | jq -c '.data.data')"
echo "Hash:     $(echo "$details" | jq -r '.data.hash')"
echo ""

echo "=== Getting Latest Block ==="
latest=$(sowasit_blocks_get_latest "$CHAIN_ID")
echo "Latest Block ID: $(echo "$latest" | jq -r '.data.id')"
echo "Hash:            $(echo "$latest" | jq -r '.data.hash')"
