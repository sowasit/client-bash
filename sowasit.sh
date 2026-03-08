#!/bin/bash

################################################################################
# SoWasIt Bash Client Library
#
# Source this file in your scripts to get access to all API functions.
#
# Usage:
#   source /path/to/sowasit.sh
#
# Configuration (via environment variables):
#   SOWASIT_BASE_URL  - API base URL (default: https://api.sowasit.io/v1)
#   SOWASIT_API_KEY   - API key for authentication
#
# Dependencies: curl, jq
################################################################################

SOWASIT_BASE_URL="${SOWASIT_BASE_URL:-https://api.sowasit.io/v1}"
SOWASIT_API_KEY="${SOWASIT_API_KEY:-}"
_SOWASIT_TOKEN=""

# ============================================================================
# INTERNAL HELPERS
# ============================================================================

_sowasit_check_deps() {
    local missing=()
    command -v curl &>/dev/null || missing+=("curl")
    command -v jq   &>/dev/null || missing+=("jq")
    if [ ${#missing[@]} -gt 0 ]; then
        echo "sowasit: missing dependencies: ${missing[*]}" >&2
        return 1
    fi
}

_sowasit_request() {
    local method="$1"
    local path="$2"
    local data="${3:-}"
    local prefer_api_key="${4:-false}"

    local headers=(-H "Content-Type: application/json" -H "Accept: application/json")

    if [ "$prefer_api_key" = "true" ] && [ -n "$SOWASIT_API_KEY" ]; then
        headers+=(-H "X-API-Key: $SOWASIT_API_KEY")
    elif [ -n "$_SOWASIT_TOKEN" ]; then
        headers+=(-H "Authorization: Bearer $_SOWASIT_TOKEN")
    elif [ -n "$SOWASIT_API_KEY" ]; then
        headers+=(-H "X-API-Key: $SOWASIT_API_KEY")
    fi

    local args=(-s -X "$method" "${headers[@]}" "${SOWASIT_BASE_URL}${path}")
    [ -n "$data" ] && args+=(-d "$data")

    local response
    response=$(curl "${args[@]}")
    local exit_code=$?

    if [ $exit_code -ne 0 ]; then
        echo "{\"error\": \"curl failed with exit code $exit_code\"}" >&2
        return 1
    fi

    if echo "$response" | jq -e '.error // .message' &>/dev/null; then
        local err
        err=$(echo "$response" | jq -r '.message // .error')
        if [ "$err" != "null" ] && [ -n "$err" ]; then
            echo "sowasit: API error: $err" >&2
        fi
    fi

    echo "$response"
}

# ============================================================================
# AUTH
# ============================================================================

sowasit_login_with_api_key() {
    local api_key="${1:-$SOWASIT_API_KEY}"
    local response
    response=$(_sowasit_request POST "/auth/api/login" "{\"api_key\": \"$api_key\"}" true)
    local token
    token=$(echo "$response" | jq -r '.token // empty')
    if [ -n "$token" ]; then
        _SOWASIT_TOKEN="$token"
    fi
    echo "$response"
}

sowasit_set_token() {
    _SOWASIT_TOKEN="$1"
}

sowasit_clear_token() {
    _SOWASIT_TOKEN=""
}

# ============================================================================
# HEALTH
# ============================================================================

sowasit_health() {
    _sowasit_request GET "/health"
}

# ============================================================================
# CHAINS
# ============================================================================

sowasit_chains_list() {
    local scope="${1:-tenant}"
    local type="${2:-}"
    local page="${3:-1}"
    local limit="${4:-20}"

    local query="scope=${scope}&page=${page}&limit=${limit}"
    [ -n "$type" ] && query="${query}&type=${type}"

    _sowasit_request GET "/chains?${query}"
}

sowasit_chains_create() {
    local id="$1"
    local name="$2"
    local description="${3:-}"
    local visibility="${4:-private}"
    local type="${5:-data}"
    local anchoring_id="${6:-}"

    local payload
    payload=$(jq -n \
        --arg id          "$id" \
        --arg name        "$name" \
        --arg description "$description" \
        --arg visibility  "$visibility" \
        --arg type        "$type" \
        --arg anchoring_id "$anchoring_id" \
        '{id: $id, name: $name, description: $description, visibility: $visibility, type: $type}
         | if $anchoring_id != "" then . + {anchoring_id: $anchoring_id} else . end')

    _sowasit_request POST "/chains" "$payload"
}

sowasit_chains_get() {
    local chain_id="$1"
    _sowasit_request GET "/chains/${chain_id}"
}

sowasit_chains_export() {
    local chain_id="$1"
    _sowasit_request GET "/chains/${chain_id}/export"
}

# ============================================================================
# BLOCKS
# ============================================================================

sowasit_blocks_list() {
    local chain_id="$1"
    local limit="${2:-50}"
    local offset="${3:-0}"

    _sowasit_request GET "/chains/${chain_id}/blocks?limit=${limit}&offset=${offset}"
}

sowasit_blocks_create() {
    local chain_id="$1"
    local content="$2"

    local payload
    payload=$(jq -n --argjson content "$content" '{content: $content}')

    _sowasit_request POST "/chains/${chain_id}/blocks" "$payload"
}

sowasit_blocks_get() {
    local chain_id="$1"
    local block_id="$2"
    _sowasit_request GET "/chains/${chain_id}/blocks/${block_id}"
}

sowasit_blocks_get_latest() {
    local chain_id="$1"
    _sowasit_request GET "/chains/${chain_id}/blocks/latest"
}

# ============================================================================
# API KEYS
# ============================================================================

sowasit_api_keys_list() {
    _sowasit_request GET "/api-keys"
}

sowasit_api_keys_create() {
    local name="$1"
    local permissions="${2:-[\"read\",\"write\"]}"
    local expires_in="${3:-}"

    local payload
    payload=$(jq -n \
        --arg name "$name" \
        --argjson permissions "$permissions" \
        '{name: $name, permissions: $permissions}')

    if [ -n "$expires_in" ]; then
        payload=$(echo "$payload" | jq --argjson ei "$expires_in" '. + {expiresIn: $ei}')
    fi

    _sowasit_request POST "/api-keys" "$payload"
}

sowasit_api_keys_delete() {
    local key_id="$1"
    _sowasit_request DELETE "/api-keys/${key_id}"
}

# ============================================================================
# INIT CHECK
# ============================================================================

_sowasit_check_deps
