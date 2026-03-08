# SoWasIt Bash Client

Bash client library for the SoWasIt API.

## Prerequisites

- **bash** 4.0+
- **curl**
- **jq**

```bash
sudo apt-get install curl jq
```

## Setup

```bash
cp .env.example .env
# Edit .env and set your API key
```

## Usage

Source the library in your script:

```bash
source /path/to/sowasit.sh

# Configuration via environment variables
export SOWASIT_BASE_URL="https://api.sowasit.io/v1"
export SOWASIT_API_KEY="live_xxxxx"
```

## API Reference

### Auth

```bash
sowasit_login_with_api_key [api_key]   # stores token for subsequent requests
sowasit_set_token <token>
sowasit_clear_token
```

### Health

```bash
sowasit_health
```

### Chains

```bash
sowasit_chains_list [scope] [type] [page] [limit]
# scope: tenant | public | all  (default: tenant)
# type:  data | anchoring        (default: all)

sowasit_chains_create <id> <name> [description] [visibility] [type] [anchoring_id]
sowasit_chains_get    <chain_id>
sowasit_chains_export <chain_id>
```

### Blocks

```bash
sowasit_blocks_list       <chain_id> [limit] [offset]
sowasit_blocks_create     <chain_id> <content_json>
sowasit_blocks_get        <chain_id> <block_id>
sowasit_blocks_get_latest <chain_id>
```

### API Keys

```bash
sowasit_api_keys_list
sowasit_api_keys_create <name> [permissions_json] [expires_in]
sowasit_api_keys_delete <key_id>
```

## Examples

```bash
cd examples

# Health check and auth
SOWASIT_API_KEY=live_xxx ./01-basic-auth.sh

# Chain operations (create, list, get, export)
SOWASIT_API_KEY=live_xxx ./02-chains-operations.sh

# Block operations (create, list, get, latest)
SOWASIT_API_KEY=live_xxx CHAIN_ID=my-chain ./03-blocks-operations.sh

# Complete end-to-end workflow
SOWASIT_API_KEY=live_xxx ./04-complete-workflow.sh
```

All functions return raw JSON. Use `jq` to extract fields:

```bash
source sowasit.sh

chains=$(sowasit_chains_list "tenant" "data")
echo "$chains" | jq -r '.data[] | .id'
```
