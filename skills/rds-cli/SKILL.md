---
name: rds-cli
description: Install and use the RobotDomainSearch CLI for domain availability checks, WHOIS lookups, auction browsing, ENS name queries, parking detection, and online presence scoring. Includes free and x402-paid endpoints.
---

# RDS CLI — RobotDomainSearch Command-Line Tool

The `rds` CLI is a domain research toolkit powered by the [RobotDomainSearch API](https://robotdomainsearch.com). Use it to check domain availability, look up WHOIS data, browse auctions, detect parked domains, query ENS names, and score online name presence.

**Current version:** v0.1.1

## Alternative: MCP Server

For AI agents that support [Model Context Protocol](https://modelcontextprotocol.io/), the **MCP server** provides the same capabilities without needing a CLI:

```bash
# Quick install
npx -y @robotdomainsearch/mcp
```

See [`rds-mcp` skill](../rds-mcp/SKILL.md) for full MCP documentation, or visit [robotdomainsearch.com/mcp](https://robotdomainsearch.com/mcp).

**npm package:** [`@robotdomainsearch/mcp`](https://www.npmjs.com/package/@robotdomainsearch/mcp)

---

## Installation

### Option A: Homebrew (macOS/Linux) — Recommended

```bash
brew install robotdomainsearch/tap/rds
```

### Option B: Download Binary

Detect the platform and install the latest release:

```bash
# Detect OS and architecture
OS=$(uname -s | tr '[:upper:]' '[:lower:]')   # darwin or linux
ARCH=$(uname -m)
case "$ARCH" in
  x86_64)  ARCH="amd64" ;;
  aarch64) ARCH="arm64" ;;
  arm64)   ARCH="arm64" ;;
esac

# Download latest release
VERSION="v0.1.1"
curl -sSL "https://github.com/robotdomainsearch/releases/releases/download/${VERSION}/rds_${OS}_${ARCH}.tar.gz" -o /tmp/rds.tar.gz

# Extract and install
tar -xzf /tmp/rds.tar.gz -C /tmp
chmod +x /tmp/rds

# Move to PATH (choose one)
sudo mv /tmp/rds /usr/local/bin/rds      # system-wide
# OR: mv /tmp/rds ~/.local/bin/rds       # user-local (ensure ~/.local/bin is in PATH)

# Verify
rds version
```

### Option C: Curl Installer

```bash
curl -sSL https://raw.githubusercontent.com/robotdomainsearch/skills/main/scripts/install.sh | sh
```

---

## Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `RDS_API_URL` | `https://api.robotdomainsearch.com` | API base URL (override for self-hosted) |

No API key is required for public endpoints. The CLI uses the public RobotDomainSearch API.

---

## Pricing & x402 Payments

RobotDomainSearch offers both **free** and **paid** endpoints.

### Free Endpoints (60 req/min per IP)

| Command | Endpoint | Description |
|---------|----------|-------------|
| `rds check` | `/check` | Domain availability across 511+ TLDs |
| `rds whois` | `/whois` | WHOIS/RDAP registration data |
| `rds tlds` | `/tlds` | List supported TLDs |
| `rds register` | `/register` | Registrar links and pricing |
| `rds auctions` | `/auctions` | Live domain auctions |
| `rds aftermarket` | `/v1/aftermarket` | Aftermarket listings |
| `rds ens` | `/v1/ens/*` | ENS name checks and metadata |

### Paid x402 Endpoints (USDC on Base)

| Command | Endpoint | Price | Description |
|---------|----------|-------|-------------|
| `rds intel` | `/intel` | **$0.05** | Domain intelligence (parking detection, screenshots) |
| `rds presence` | `/v1/name-search-presence` | **$0.02** | Online name presence scoring |
| — | `/v1/valuation` | **$0.02–$0.08** | Domain valuation (API only, CLI coming soon) |

### How x402 Payments Work

[x402](https://x402.org) is an internet-native payment protocol. When you call a paid endpoint:

1. The API returns `402 Payment Required` with payment details
2. Your wallet (e.g., `awal`) automatically pays in USDC on Base mainnet
3. The API completes your request

**For agents:** Use the [awal wallet](https://github.com/coinbase/agentkit) or any x402-compatible wallet. No API keys or accounts needed — just fund your wallet with USDC on Base.

**For humans:** The CLI will prompt for payment when hitting paid endpoints. Ensure you have an x402-compatible wallet configured.

---

## Global Flags

All commands support these flags:

| Flag | Description |
|------|-------------|
| `--json` | Output raw JSON (for piping to `jq`, scripting) |
| `--quiet`, `-q` | Minimal tab-separated output for scripting |
| `--api-url <url>` | Override the API base URL |

**Agent tip:** Always use `--json` when you need to parse output programmatically. Use `--quiet` for simple status checks.

---

## Commands

### `rds check` — Check Domain Availability

Check if domain names are available for registration.

```bash
# Check a name across top 20 TLDs
rds check --name myapp

# Check specific TLDs
rds check --name myapp --tld com,net,io,dev

# Check full domain(s)
rds check --domain myapp.com,myapp.io

# Check by TLD category
rds check --name myapp --category technology

# JSON output for parsing
rds check --name myapp --tld com --json
```

**Flags:** `--name`, `--tld`, `--domain`, `--category`

### `rds whois <domain>` — WHOIS/RDAP Lookup

Look up registration data: registrar, dates, nameservers, DNSSEC.

```bash
rds whois example.com
rds whois example.com --refresh    # bypass cache
rds whois example.com --json
```

**Flags:** `--refresh`

### `rds auctions` — Browse Domain Auctions

Search live auctions across Namecheap, Sedo, and Dynadot.

```bash
rds auctions
rds auctions --ending-within 24h --sort ending_soon
rds auctions --query ai --tld com --min-price 100
rds auctions --hot --limit 10
rds auctions --source sedo --sort price_asc --json
```

**Flags:** `--query` (`-s`), `--tld`, `--source`, `--ending-within`, `--sort`, `--min-price`, `--max-price`, `--min-bids`, `--quality-min`, `--hot`, `--limit`, `--offset`

**Sort options:** `ending_soon`, `most_bids`, `price_asc`, `price_desc`, `quality`, `newest`
**Sources:** `namecheap`, `sedo`, `dynadot`
**Ending within:** `1h`, `6h`, `24h`, `3d`, `7d`

### `rds aftermarket <domain>` — Aftermarket Listings

Check if a domain is listed on aftermarket platforms (Sedo, Dan, Afternic, etc.).

```bash
rds aftermarket premium.com
rds aftermarket premium.com --sources sedo,dan
rds aftermarket premium.com --json
```

**Flags:** `--sources`, `--currency`

### `rds ens` — ENS Name Commands

Interact with Ethereum Name Service (.eth) names.

```bash
# Check ENS name availability and price
rds ens check vitalik.eth

# Get ENS metadata (owner, resolver, text records)
rds ens metadata vitalik.eth

# Check ENS service health
rds ens health
```

**Subcommands:** `check <name>`, `metadata <name>`, `health`

### `rds intel <domain>` — Domain Intelligence ⚡ PAID

Get domain intel: parking detection, screenshots, redirect tracing.

**Cost:** $0.05 per request (USDC on Base via x402)

```bash
rds intel parked-domain.com
rds intel example.com --json
```

Returns: availability, parked status, confidence score, parking signals, screenshot URL, final URL, load time.

### `rds presence <name>` — Online Name Presence ⚡ PAID

Score the online footprint of a name or brand. Lower score = more unique.

**Cost:** $0.02 per request (USDC on Base via x402)

```bash
rds presence "Acmera"
rds presence "Vercel" --json
rds presence "MyStartup" --engines brave,perplexity
```

**Flags:** `--engines`

Returns: uniqueness score (0-100), per-engine results, signals (brand, company, product, domain, social handles).

### `rds register <domain>` — Registration Links

Get registration links and pricing from Porkbun, Namecheap, and GoDaddy.

```bash
rds register myapp.com
rds register myapp.com --registrar porkbun
rds register myapp.com --json
```

**Flags:** `--registrar`

### `rds tlds` — List Supported TLDs

List all supported top-level domains.

```bash
rds tlds
rds tlds --type gTLD
rds tlds --category technology
rds tlds --json
```

**Flags:** `--type`, `--category`

### `rds health` — API Health Check

Check RobotDomainSearch API status.

```bash
rds health
rds health --json
```

### `rds version` — Version Info

Print CLI version, commit, build date, and API URL.

```bash
rds version
rds version --json
```

---

## Operational Notes

- **Rate limiting:** Free endpoints allow 60 requests per minute per IP. Paid endpoints have no rate limits.
- **Caching:** WHOIS data is cached. Use `--refresh` to bypass cache when needed.
- **JSON output:** Always prefer `--json` for automation. Pipe to `jq` for field extraction.
- **Error handling:** Non-zero exit codes indicate errors. With `--json`, errors include an `error` field.
- **x402 payments:** Paid endpoints require USDC on Base. The `awal` wallet auto-handles payments for agents.

---

## Data Safety

The RDS CLI only sends the domain names and parameters you specify to the RobotDomainSearch API:

- **No telemetry** — The CLI does not send analytics or usage data
- **No local storage** — No files are written to disk (except for installation)
- **HTTPS only** — All API communication uses TLS encryption
- **No API keys** — Public endpoints work without authentication

For paid endpoints, your wallet address is used for payment but no other personal data is collected.

---

## Detailed Reference

For complete flag documentation, output field descriptions, and advanced examples, see [references/commands.md](references/commands.md).
