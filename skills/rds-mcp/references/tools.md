# RDS MCP — Tool Reference

Complete reference for all MCP tools exposed by the RobotDomainSearch server.

## Tool Summary

| Tool | Price | Description |
|------|-------|-------------|
| `check_domain` | Free | Check domain availability |
| `whois_lookup` | Free | WHOIS/RDAP lookup |
| `domain_intel` | $0.05 | Parking detection & screenshots |
| `list_tlds` | Free | List supported TLDs |
| `get_registration_link` | Free | Get registrar URLs |
| `search_auctions` | Free | Browse domain auctions |
| `ens_check` | Free | Check ENS availability |
| `ens_metadata` | Free | Get ENS metadata |

---

## `check_domain`

Check if a single domain is available for registration.

### Parameters

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `name` | string | Yes | — | Domain name without TLD |
| `tld` | string | No | `com` | TLD to check |

### Response

```json
{
  "domain": "myapp.com",
  "available": true,
  "premium": false,
  "source": "rdap",
  "responseMs": 120
}
```

### Fields

| Field | Type | Description |
|-------|------|-------------|
| `domain` | string | Full domain name checked |
| `available` | boolean | Whether domain is available |
| `premium` | boolean | Whether it's a premium-priced domain |
| `source` | string | Data source (`rdap`, `dns`, `cache`) |
| `responseMs` | number | Response time in milliseconds |

---

## `whois_lookup`

Look up WHOIS/RDAP registration data for a domain.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `domain` | string | Yes | Full domain name (e.g., `example.com`) |

### Response

```json
{
  "domain": "example.com",
  "available": false,
  "registrar": {
    "name": "Example Registrar, Inc.",
    "url": "https://example-registrar.com",
    "abuseEmail": "abuse@example-registrar.com"
  },
  "dates": {
    "created": "1995-08-14T00:00:00Z",
    "updated": "2024-08-14T00:00:00Z",
    "expires": "2025-08-13T00:00:00Z"
  },
  "status": ["clientDeleteProhibited", "clientTransferProhibited"],
  "nameservers": ["ns1.example.com", "ns2.example.com"]
}
```

---

## `domain_intel` ⚡ PAID ($0.05)

Get domain intelligence: parking detection, screenshots, redirect tracing.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `domain` | string | Yes | Full domain name |

### Response

```json
{
  "domain": "parked-domain.com",
  "available": false,
  "parked": true,
  "parked_confidence": 0.95,
  "parked_signals": [
    "sedo_parking",
    "buy_this_domain_link",
    "no_unique_content"
  ],
  "screenshot_url": "https://intel.robotdomainsearch.com/screenshots/...",
  "final_url": "https://parked-domain.com/",
  "load_time_ms": 1200
}
```

### Fields

| Field | Type | Description |
|-------|------|-------------|
| `parked` | boolean | Whether domain is parked |
| `parked_confidence` | number | Confidence score (0-1) |
| `parked_signals` | array | Detected parking indicators |
| `screenshot_url` | string | URL to captured screenshot |
| `final_url` | string | URL after redirects |
| `load_time_ms` | number | Page load time |

---

## `list_tlds`

Get all 511+ supported top-level domains.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `category` | string | No | Filter: `technology`, `business`, `creative`, etc. |
| `type` | string | No | Filter: `generic`, `country`, `new` |

### Response

```json
{
  "total": 511,
  "categories": [
    {
      "name": "technology",
      "label": "Technology",
      "count": 45,
      "tlds": ["io", "dev", "app", "tech", "ai", "cloud", "code", "data", "digital", "software"]
    }
  ]
}
```

---

## `get_registration_link`

Get registrar URLs to register available domains.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `domain` | string | Yes | Full domain name |
| `registrar` | string | No | Preferred: `porkbun`, `namecheap`, `godaddy` |

### Response

```json
{
  "domain": "myapp.dev",
  "registrars": [
    {
      "name": "Porkbun",
      "slug": "porkbun",
      "url": "https://porkbun.com/checkout/search?q=myapp.dev",
      "estimatedPrice": 12.15
    },
    {
      "name": "Namecheap",
      "slug": "namecheap",
      "url": "https://www.namecheap.com/domains/registration/results/?domain=myapp.dev"
    },
    {
      "name": "GoDaddy",
      "slug": "godaddy",
      "url": "https://www.godaddy.com/domainsearch/find?domainToCheck=myapp.dev"
    }
  ]
}
```

---

## `search_auctions`

Browse live domain auctions across platforms.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `q` | string | No | Search keyword |
| `tld` | string | No | Filter by TLD |
| `min_price` | number | No | Minimum price USD |
| `max_price` | number | No | Maximum price USD |
| `ending_within` | string | No | Time filter: `1h`, `6h`, `24h`, `3d`, `7d` |
| `sort` | string | No | Sort: `ending_soon`, `price_asc`, `price_desc`, `most_bids` |
| `limit` | number | No | Results per page (default: 25) |

### Response

```json
{
  "auctions": [
    {
      "domain": "premium.ai",
      "tld": "ai",
      "source": "namecheap",
      "source_url": "https://...",
      "current_price": 1500.00,
      "currency": "USD",
      "bid_count": 12,
      "ends_at": "2025-01-20T18:00:00Z",
      "quality_score": 85
    }
  ],
  "meta": {
    "total": 234,
    "limit": 25,
    "offset": 0
  }
}
```

---

## `ens_check`

Check ENS (.eth) name availability and price.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `name` | string | Yes | ENS name (with or without `.eth`) |

### Response

```json
{
  "name": "vitalik.eth",
  "available": false,
  "owner": "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  "price": {
    "wei": "3170979198376458",
    "eth": "0.003170979198376458",
    "usd": 5.25
  }
}
```

---

## `ens_metadata`

Get ENS name metadata including social records.

### Parameters

| Name | Type | Required | Description |
|------|------|----------|-------------|
| `name` | string | Yes | ENS name (with or without `.eth`) |

### Response

```json
{
  "name": "vitalik.eth",
  "owner": "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  "resolver": "0x231b0Ee14048e9dCcD1d247744d114a4EB5E8E63",
  "address": "0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045",
  "avatar": "https://...",
  "records": {
    "url": "https://vitalik.eth.limo",
    "com.twitter": "VitalikButerin",
    "com.github": "vbuterin",
    "email": "..."
  }
}
```

---

## Error Responses

All tools return errors in a consistent format:

```json
{
  "error": "error_code",
  "message": "Human-readable error description"
}
```

### Common Error Codes

| Code | Description |
|------|-------------|
| `invalid_domain` | Domain name is malformed |
| `rate_limited` | Too many requests (60/min for free endpoints) |
| `payment_required` | Paid endpoint, x402 payment needed |
| `not_found` | ENS name doesn't exist |
| `server_error` | Upstream API error |
