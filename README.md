# Pure Storage API Demo Scripts

Simple Python scripts to demonstrate Pure Storage API usage:
1. List arrays in Pure1 using JWT authentication
2. List fleets and their members in a FlashArray

## Files

- scripts/pure1_demo.py — Pure1 cloud demo. Exchanges SUBJECT_TOKEN for an access token, lists arrays and array tags, and writes arrays.json and array_tags.json.
- scripts/FlashArrayTags.ps1 — PowerShell demo for FlashArray. Shows setting array tags, listing fleet members, and includes verbose REST output for reference.
- README.md — This file with usage and file descriptions.

## Prerequisites

- Python 3.6+
- `requests` library

```bash
# Install dependencies
python3 -m pip install requests
```

## Pure1 Demo (Cloud API)

The Pure1 demo authenticates using a JWT token and lists arrays from the Pure1 cloud service. 
This demo uses the Pure1 Public REST API (1.5) [Swagger](https://code.purestorage.com/swagger/redoc/pure1-1.5-api-reference.html)

### Usage

```bash
# Set your JWT subject token
export SUBJECT_TOKEN='eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9...'

# Optional: Set Pure1 API URL (defaults to production)
# export PURE1_BASE_URL='https://api.pure1.purestorage.com'

# Run the script
python3 scripts/pure1_demo.py
```

### Expected Output

```
================================================================================
ARRAYS
================================================================================

Array: sn1-fb-c07-17
  ID: 033ee6fd-2e9b-4e45-b96e-8a91f6a77d3d
  Model: FlashBlade
  Version: 4.5.2
  Space Used: N/A

Array: sn1-x90r2-f06-27
  ID: 081f096d-1c16-42a6-9855-92678d705a1c
  Model: FA-X90R3
  Version: 6.8.7
  Space Used: N/A
...
================================================================================
ARRAY TAGS
================================================================================

Array: sn1-c60-e12-16
  pure1:Environment = VMware
  pure1:Owner = PureTec
  pure1:State = Production

Array: sn1-fb-c07-17
  pure1:Owner = PureTec
  pure1:State = Production

================================================================================
Saving to JSON files...
Arrays saved to arrays.json
Array tags saved to array_tags.json
```

## FlashArray Demo (On-premise)

The FlashArray demo authenticates using an API token and set and gets tags for arrays in your fleet.

This demo uses the FlashArray 2.44 API [Swagger](https://code.purestorage.com/swagger/redoc/fa2.44-api-reference.html)

### Usage

```bash
# Set your FlashArray URL and API token
export FLASHARRAY_URL='https://your-flasharray.example.com'
export API_TOKEN='your-api-token-here'

# Run the script
python3 scripts/flasharray_demo.py
```

### Expected Output

```
Context   : @{Id='081f096d-1c16-42a6-9855-92678d705a1c'; Name='sn1-x90r2-f06-27'}
Copyable  : True
Key       : Environment
Namespace : default
Resource  : @{Id='081f096d-1c16-42a6-9855-92678d705a1c'; Name='sn1-x90r2-f06-27'}
Value     : Production

Context   : @{Id='ac5fc11f-8b3b-49a0-8261-43baf50b281b'; Name='sn1-x90r2-f06-33'}
Copyable  : True
Key       : Environment
Namespace : default
Resource  : @{Id='ac5fc11f-8b3b-49a0-8261-43baf50b281b'; Name='sn1-x90r2-f06-33'}
Value     : Production
```
