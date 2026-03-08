#!/bin/bash

source "$(dirname "$0")/../sowasit.sh"

echo "=== Health Check ==="
health=$(sowasit_health)
echo "Status:  $(echo "$health" | jq -r '.status // "unknown"')"
echo "Version: $(echo "$health" | jq -r '.version // "unknown"')"
echo ""
echo "The API key is automatically used in all requests."
echo "No explicit login step required."
