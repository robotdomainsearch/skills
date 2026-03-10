# RDS CLI — Command Reference

Complete reference for all `rds` commands, flags, output fields, and usage patterns.

## Pricing Summary

| Endpoint | CLI Command | Price | Notes |
|----------|-------------|-------|-------|
| `/check` | `rds check` | Free | 60 req/min |
| `/whois` | `rds whois` | Free | 60 req/min |
| `/tlds` | `rds tlds` | Free | 60 req/min |
| `/register` | `rds register` | Free | 60 req/min |
| `/auctions` | `rds auctions` | Free | 60 req/min |
| `/v1/aftermarket` | `rds aftermarket` | Free | 60 req/min |
| `/v1/ens/*` | `rds ens` | Free | 60 req/min |
| `/intel` | `rds intel` | **$0.05** | x402 USDC on Base |
| `/v1/name-search-presence` | `rds presence` | **$0.02** | x402 USDC on Base |
| `/v1/valuation` | — | **$0.02–$0.08** | API only (CLI coming soon) |

---

## Global Flags

| Flag | Short | Type | Default | Description |
|------|-------|------|---------|-------------|
| `--json` | | bool | `false` | Output raw JSON for piping/scripting |
| `--quiet` | `-q` | bool | `false` | Minimal tab-separated output |
| `--api-url` | | string | `https://api.robotdomainsearch.com` | Override API base URL |

---

## `rds check`

Check domain name availability across TLDs.

### Flags

| Flag | Type | Required | Description |
|------|------|----------|-------------|
| `--name` | string | One of `--name` or `--domain` | Domain name without TLD (e.g., `myapp`) |
| `--tld` | string | No | Comma-separated TLDs (e.g., `com,net,io`). Defaults to top 20 TLDs |
| `--domain` | string | One of `--name` or `--domain` | Full domain(s) to check (e.g., `myapp.com,myapp.io`) |
| `--category` | string | No | TLD category filter (e.g., `technology`, `business`) |

### JSON Output Fields

```json
{
  "name": "myapp",
  "results": [
    {
      "domain": "myapp.com",
      "tld": "com",
      "available": false,
      "status": ["clientTransferProhibited"],
      "premium": false,
      "source": "rdap",
      "responseMs": 120
    }
  ],
  "checked": 3,
  "available": 1,
  "unavailable": 2,
  "errors": 0,
  "totalMs": 340,
  "timestamp": "2025-01-15T10:30:00Z"
}
```

### Quiet Output Format

```
myapp.com	registered
myapp.io	available
myapp.dev	available
```

### Examples

```bash
# Check across default TLDs (top 20)
rds check --name startup

# Check specific TLDs
rds check --name startup --tld com,io,dev,ai

# Check multiple full domains
rds check --domain startup.com,startup.io,startup.ai

# Technology TLDs only
rds check --name startup --category technology

# Parse available domains with jq
rds check --name startup --tld com,io,dev --json | jq '.results[] | select(.available) | .domain'
```

---

## `rds whois <domain>`

WHOIS/RDAP lookup returning registrar info, dates, nameservers, and DNSSEC status.

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `domain` | Yes | Domain name to look up (e.g., `example.com`) |

### Flags

| Flag | Type | Default | Description |
|------|------|---------|-------------|
| `--refresh` | bool | `false` | Bypass cache and fetch fresh data |

### JSON Output Fields

```json
{
  "domain": "example.com",
  "available": false,
  "source": "rdap",
  "registrar": {
    "name": "Example Registrar, Inc.",
    "url": "https://example-registrar.com",
    "abuseEmail": "abuse@example-registrar.com",
    "ianaId": "1234"
  },
  "dates": {
    "created": "1995-08-14T00:00:00Z",
    "updated": "2024-08-14T00:00:00Z",
    "expires": "2025-08-13T00:00:00Z"
  },
  "status": ["clientDeleteProhibited", "clientTransferProhibited"],
  "nameservers": ["ns1.example.com", "ns2.example.com"],
  "dnssec": { "delegationSigned": true },
  "registrant": {
    "organization": "Example Corp",
    "country": "US"
  },
  "cached": true
}
```

### Quiet Output Format

```
example.com	registered	Example Registrar, Inc.
```

---

## `rds auctions`

Browse and search live domain auctions across registrar platforms.

### Flags

| Flag | Short | Type | Default | Description |
|------|-------|------|---------|-------------|
| `--query` | `-s` | string | | Search query to filter domains |
| `--tld` | | string | | Filter by TLD |
| `--source` | | string | | Filter by source: `namecheap`, `sedo`, `dynadot` |
| `--ending-within` | | string | | Time filter: `1h`, `6h`, `24h`, `3d`, `7d` |
| `--sort` | | string | | Sort order: `ending_soon`, `most_bids`, `price_asc`, `price_desc`, `quality`, `newest` |
| `--min-price` | | float | `0` | Minimum price in USD |
| `--max-price` | | float | `0` | Maximum price in USD |
| `--min-bids` | | int | `0` | Minimum number of bids |
| `--quality-min` | | int | `0` | Minimum quality score (0-100) |
| `--hot` | | bool | `false` | Only hot/trending auctions |
| `--limit` | | int | API default | Results per page |
| `--offset` | | int | `0` | Pagination offset |

### JSON Output Fields

```json
{
  "auctions": [
    {
      "domain": "premium.com",
      "tld": "com",
      "source": "namecheap",
      "source_url": "https://...",
      "current_price": 1500.00,
      "currency": "USD",
      "price_usd": 1500.00,
      "bid_count": 12,
      "ends_at": "2025-01-20T18:00:00Z",
      "quality_score": 85
    }
  ],
  "meta": {
    "total": 1234,
    "limit": 25,
    "offset": 0
  }
}
```

### Quiet Output Format

```
premium.com	$1500.00	12 bids	namecheap	2025-01-20T18:00:00Z
```

### Examples

```bash
# Auctions ending soon
rds auctions --ending-within 24h --sort ending_soon

# High-value .com auctions
rds auctions --tld com --min-price 1000 --sort price_desc

# Hot auctions with quality filter
rds auctions --hot --quality-min 70

# Paginate through results
rds auctions --limit 10 --offset 0
rds auctions --limit 10 --offset 10

# Extract domain names with jq
rds auctions --json | jq '.auctions[].domain'
```

---

## `rds aftermarket <domain>`

Check aftermarket listings across platforms (Sedo, Dan, Afternic, etc.).

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `domain` | Yes | Domain to check (e.g., `premium.com`) |

### Flags

| Flag | Type | Default | Description |
|------|------|---------|-------------|
| `--sources` | string | All | Comma-separated source filter |
| `--currency` | string | | Currency for prices (e.g., `USD`, `EUR`) |

### JSON Output Fields

```json
{
  "domain": "premium.com",
  "listings": [
    {
      "source": "sedo",
      "listed": true,
      "price": 5000.00,
      "currency": "USD",
      "url": "https://sedo.com/...",
      "buy_now": true
    }
  ],
  "errors": [],
  "meta": {
    "cache_hit": false,
    "total_ms": 450
  }
}
```

### Quiet Output Format

```
sedo	listed	5000.00 USD
dan	not_listed
afternic	listed	3500.00 USD
```

---

## `rds ens check <name>`

Check ENS (.eth) name availability and estimated registration price.

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `name` | Yes | ENS name (e.g., `vitalik.eth` or `vitalik`) |

### JSON Output Fields

```json
{
  "name": "vitalik.eth",
  "available": false,
  "owner": "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  "resolver": "0x231b0Ee14048e9dCcD1d247744d114a4EB5E8E63",
  "price": {
    "wei": "3170979198376458",
    "eth": "0.003170979198376458",
    "usd": 5.25
  }
}
```

---

## `rds ens metadata <name>`

Get ENS name metadata including owner, resolver, ETH address, and text records.

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `name` | Yes | ENS name (e.g., `vitalik.eth` or `vitalik`) |

### JSON Output Fields

```json
{
  "name": "vitalik.eth",
  "owner": "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  "resolver": "0x231b0Ee14048e9dCcD1d247744d114a4EB5E8E63",
  "address": "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  "records": {
    "url": "https://vitalik.eth.limo",
    "com.twitter": "VitalikButerin",
    "com.github": "vbuterin"
  }
}
```

---

## `rds ens health`

Check ENS service health status.

### JSON Output Fields

```json
{
  "status": "ok"
}
```

---

## `rds intel <domain>` ⚡ PAID ($0.05)

Domain intelligence: parking detection, screenshot capture, redirect tracing.

**Cost:** $0.05 per request, paid via x402 in USDC on Base mainnet.

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `domain` | Yes | Domain to analyze (e.g., `parked-domain.com`) |

### JSON Output Fields

```json
{
  "domain": "parked-domain.com",
  "available": false,
  "parked": true,
  "parked_confidence": 0.95,
  "parked_signals": ["sedo_parking", "buy_this_domain_link", "no_unique_content"],
  "screenshot_url": "https://intel.robotdomainsearch.com/screenshots/...",
  "final_url": "https://parked-domain.com/",
  "load_time_ms": 1200
}
```

### Quiet Output Format

```
parked-domain.com	parked
active-site.com	not_parked
unregistered.xyz	available
```

---

## `rds presence <name>` ⚡ PAID ($0.02)

Score the online presence/footprint of a name or brand. A **lower score** means the name is more unique and available for branding.

**Cost:** $0.02 per request, paid via x402 in USDC on Base mainnet.

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `name` | Yes | Name or brand to search (e.g., `"Acmera"`) |

### Flags

| Flag | Type | Default | Description |
|------|------|---------|-------------|
| `--engines` | string | All | Comma-separated engine filter (e.g., `brave,perplexity`) |

### JSON Output Fields

```json
{
  "name": "Acmera",
  "score": 12,
  "status": "very_unique",
  "summary": "Minimal online presence found. Name appears highly available.",
  "engines": [
    {
      "engine": "brave",
      "score": 10,
      "exact_hits": 0,
      "loose_hits": 3,
      "total_results_estimate": 150,
      "response_ms": 320
    }
  ],
  "signals": {
    "exact_phrase_found": false,
    "brand_exists": false,
    "company_exists": false,
    "product_exists": false,
    "domain_registered": false,
    "social_handles_found": [],
    "notable_individuals": []
  },
  "total_ms": 650
}
```

### Score Ranges

| Score | Status | Meaning |
|-------|--------|---------|
| 0-20 | `very_unique` | Highly available for branding |
| 21-50 | `somewhat_unique` | Some presence, likely usable |
| 51-100 | `established` | Significant existing presence |

### Quiet Output Format

```
Acmera	12	very_unique
```

---

## `rds register <domain>`

Get registration links and estimated pricing from supported registrars.

### Arguments

| Argument | Required | Description |
|----------|----------|-------------|
| `domain` | Yes | Domain to register (e.g., `myapp.com`) |

### Flags

| Flag | Type | Default | Description |
|------|------|---------|-------------|
| `--registrar` | string | All | Filter to a registrar: `porkbun`, `namecheap`, `godaddy` |

### JSON Output Fields

```json
{
  "domain": "myapp.com",
  "registrars": [
    {
      "name": "Porkbun",
      "slug": "porkbun",
      "url": "https://porkbun.com/checkout/search?q=myapp.com",
      "estimatedPrice": 9.73
    }
  ]
}
```

### Quiet Output Format

```
Porkbun	https://porkbun.com/checkout/search?q=myapp.com
Namecheap	https://www.namecheap.com/domains/registration/results/?domain=myapp.com
GoDaddy	https://www.godaddy.com/domainsearch/find?domainToCheck=myapp.com
```

---

## `rds tlds`

List all supported top-level domains.

### Flags

| Flag | Type | Default | Description |
|------|------|---------|-------------|
| `--type` | string | All | Filter by type: `gTLD` or `ccTLD` |
| `--category` | string | All | Filter by category name (e.g., `technology`, `business`) |

### JSON Output Fields

```json
{
  "total": 150,
  "categories": [
    {
      "name": "technology",
      "label": "Technology",
      "description": "Tech-focused TLDs",
      "count": 15,
      "tlds": ["io", "dev", "app", "tech", "ai"]
    }
  ]
}
```

### Quiet Output Format

```
com
net
io
dev
```

---

## `rds health`

Check RobotDomainSearch API health status.

### JSON Output Fields

```json
{
  "status": "ok",
  "version": "1.2.3",
  "tlds": 150
}
```

### Quiet Output Format

```
ok
```

---

## `rds version`

Print CLI version, commit hash, build date, and configured API URL.

### JSON Output Fields

```json
{
  "version": "0.1.1",
  "commit": "abc1234",
  "date": "2025-01-15T10:00:00Z",
  "api_url": "https://api.robotdomainsearch.com"
}
```

---

## API-Only Endpoints

These endpoints are available via the REST API but do not yet have CLI support:

### `/v1/valuation` — Domain Valuation ⚡ PAID ($0.02–$0.08)

Get an estimated market value for a domain.

**Cost:** $0.02 for basic valuation, $0.08 for detailed analysis.

```bash
# API request (requires x402-compatible HTTP client)
curl "https://api.robotdomainsearch.com/v1/valuation?domain=example.com"
```

**Response:**
```json
{
  "domain": "example.com",
  "valuation": {
    "estimate_low": 5000,
    "estimate_mid": 12000,
    "estimate_high": 25000,
    "currency": "USD",
    "confidence": 0.85
  },
  "factors": {
    "length": 0.8,
    "tld_popularity": 0.95,
    "keyword_value": 0.7,
    "brandability": 0.85
  }
}
```

---

## x402 Payment Flow

For paid endpoints, the API uses the [x402 protocol](https://x402.org) for instant micropayments:

1. **Request:** Your client calls a paid endpoint
2. **402 Response:** API returns `402 Payment Required` with:
   - `X-Payment-Required: true`
   - `X-Payment-Amount: 0.05` (USDC)
   - `X-Payment-Address: 0x...` (recipient wallet)
   - `X-Payment-Network: base` (Base mainnet)
3. **Payment:** Your wallet sends USDC to the specified address
4. **Retry:** Re-send the original request with `X-Payment-Proof: <txhash>`
5. **Response:** API returns the data

**For agents:** The `awal` wallet (part of Coinbase AgentKit) handles this automatically.

**For manual testing:**
```bash
# 1. Call endpoint (get 402)
curl -I "https://api.robotdomainsearch.com/intel?domain=example.com"

# 2. Send USDC payment on Base mainnet

# 3. Retry with proof
curl "https://api.robotdomainsearch.com/intel?domain=example.com" \
  -H "X-Payment-Proof: 0x123abc..."
```

---

## Common Patterns

### Parse JSON Output with jq

```bash
# Get available domains
rds check --name myapp --json | jq '.results[] | select(.available) | .domain'

# Get auction prices
rds auctions --json | jq '.auctions[] | {domain, price: .price_usd}'

# Check if a domain is parked
rds intel example.com --json | jq '.parked'
```

### Scripting with Quiet Mode

```bash
# Check multiple domains and filter available ones
for domain in myapp.com myapp.io myapp.dev; do
  result=$(rds check --domain "$domain" -q)
  if echo "$result" | grep -q "available"; then
    echo "Available: $domain"
  fi
done
```

### Error Handling

```bash
# Check exit code
if rds health --quiet > /dev/null 2>&1; then
  echo "API is up"
else
  echo "API is down"
fi
```

### Complete Domain Research Flow

```bash
# 1. Check availability
rds check --name mystartup --tld com,io,dev,ai --json > availability.json

# 2. For available domains, get registration links
jq -r '.results[] | select(.available) | .domain' availability.json | while read domain; do
  echo "=== $domain ==="
  rds register "$domain" --json
done

# 3. Check presence (paid)
rds presence "mystartup" --json

# 4. For taken domains, check parking status (paid)
jq -r '.results[] | select(.available == false) | .domain' availability.json | while read domain; do
  rds intel "$domain" --json
done
```
