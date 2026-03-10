---
name: rds-mcp
description: Install and configure the RobotDomainSearch MCP server for domain intelligence in AI agents. Zero config, no API key — just install and ask.
---

# RDS MCP — RobotDomainSearch for AI Agents

The RobotDomainSearch MCP server gives AI agents domain intelligence capabilities via [Model Context Protocol](https://modelcontextprotocol.io/). Check domain availability, look up WHOIS data, browse auctions, and more — all through natural language.

**npm package:** [`@robotdomainsearch/mcp`](https://www.npmjs.com/package/@robotdomainsearch/mcp) (v0.1.2)

## Alternative: CLI Tool

For shell scripting or non-MCP workflows, use the [`rds-cli` skill](../rds-cli/SKILL.md):

```bash
brew install robotdomainsearch/tap/rds
```

---

## Quick Install

```bash
npx -y @robotdomainsearch/mcp
```

That's it. No API key needed.

---

## Configuration by Client

### Claude Desktop

Edit `~/Library/Application Support/Claude/claude_desktop_config.json` (macOS) or `%APPDATA%\Claude\claude_desktop_config.json` (Windows):

```json
{
  "mcpServers": {
    "robotdomainsearch": {
      "command": "npx",
      "args": ["-y", "@robotdomainsearch/mcp"]
    }
  }
}
```

### Claude Code (CLI)

```bash
claude mcp add robotdomainsearch -- npx -y @robotdomainsearch/mcp
```

### Cursor

Add to your Cursor MCP settings:

```json
{
  "robotdomainsearch": {
    "command": "npx",
    "args": ["-y", "@robotdomainsearch/mcp"]
  }
}
```

### Windsurf

Edit your MCP config file:

```json
{
  "mcpServers": {
    "robotdomainsearch": {
      "command": "npx",
      "args": ["-y", "@robotdomainsearch/mcp"]
    }
  }
}
```

### Global Install (Alternative)

For faster startup, install globally:

```bash
npm install -g @robotdomainsearch/mcp
```

Then use `robotdomainsearch-mcp` instead of `npx -y @robotdomainsearch/mcp` in configs.

---

## Available Tools

The MCP server exposes these tools to AI agents:

### `check_domain` — Check Domain Availability

Check if a single domain is available for registration.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `name` | Yes | Domain name without TLD (e.g., `myapp`) |
| `tld` | No | TLD to check (default: `com`) |

**Returns:** availability status, premium flag, RDAP source

**Example prompt:** "Is myapp.com available?"

### `whois_lookup` — WHOIS/RDAP Lookup

Look up registration data for a domain.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `domain` | Yes | Full domain name (e.g., `example.com`) |

**Returns:** registrar, creation/expiry dates, nameservers, status codes

**Example prompt:** "Who owns google.com?"

### `domain_intel` — Domain Intelligence ⚡ PAID ($0.05)

Get domain intelligence including parking detection and screenshots.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `domain` | Yes | Full domain name |

**Returns:** parked status, screenshot URL, page title, redirect chain

**Example prompt:** "Is startup.io a parked domain?"

### `list_tlds` — List Supported TLDs

Get all 511+ supported top-level domains.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `category` | No | Filter by category (e.g., `technology`, `business`) |
| `type` | No | Filter by type (`generic`, `country`, `new`) |

**Returns:** TLD list with categories and RDAP support info

**Example prompt:** "What technology TLDs are available?"

### `get_registration_link` — Get Registrar Links

Get URLs to register an available domain.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `domain` | Yes | Full domain name |
| `registrar` | No | Preferred registrar (`porkbun`, `namecheap`, `godaddy`) |

**Returns:** registration URLs with estimated pricing

**Example prompt:** "Get me links to register coolstartup.dev"

### `search_auctions` — Browse Domain Auctions

Search live domain auctions across platforms.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `q` | No | Search keyword |
| `tld` | No | Filter by TLD |
| `min_price` | No | Minimum price USD |
| `max_price` | No | Maximum price USD |
| `ending_within` | No | Time filter (e.g., `24h`) |

**Returns:** auction listings with bids, prices, end times

**Example prompt:** "Find AI domain auctions under $500"

### `ens_check` — Check ENS Availability

Check ENS (.eth) name availability.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `name` | Yes | ENS name (with or without `.eth`) |

**Returns:** availability, owner address, registration price in ETH/USD

**Example prompt:** "Is vitalik.eth taken?"

### `ens_metadata` — Get ENS Metadata

Get ENS name metadata including social links.

| Parameter | Required | Description |
|-----------|----------|-------------|
| `name` | Yes | ENS name (with or without `.eth`) |

**Returns:** owner, resolver, avatar, social records (twitter, github, email)

**Example prompt:** "What are vitalik.eth's social links?"

---

## Pricing & x402 Payments

Most MCP tools use **free** API endpoints (60 req/min per IP).

### Paid Tools (USDC on Base)

| Tool | Price | Description |
|------|-------|-------------|
| `domain_intel` | **$0.05** | Parking detection, screenshots |
| `name_presence`* | **$0.02** | Online presence scoring |

*Coming soon to MCP server

### How Payments Work

The MCP server uses [x402](https://x402.org) for micropayments:

1. Agent calls a paid tool
2. Server returns payment requirement
3. Agent's wallet (e.g., `awal`) auto-pays in USDC
4. Server completes the request

**For agents with wallets:** Payment is automatic. Just ensure your wallet has USDC on Base mainnet.

**For agents without wallets:** Paid tools will return an error explaining the payment requirement.

---

## Example Conversations

### Domain Search

> **You:** "Check if mycoolstartup.com is available and find alternatives"
>
> **Agent:** Checking mycoolstartup.com...
> - mycoolstartup.com ✗ Taken
> - mycoolstartup.io ✓ Available
> - mycoolstartup.dev ✓ Available
> - mycoolstartup.ai ✗ Taken
>
> 2 alternatives available. Want me to get registration links?

### WHOIS Research

> **You:** "Who owns example.com and when does it expire?"
>
> **Agent:** Looking up example.com...
> - **Registrar:** ICANN
> - **Created:** 1995-08-14
> - **Expires:** 2025-08-13
> - **Status:** Reserved example domain

### Auction Hunting

> **You:** "Find .ai domain auctions under $500 ending today"
>
> **Agent:** Searching auctions...
> - smart.ai — $350 (12 bids, ends in 6h)
> - neural.ai — $480 (8 bids, ends in 3h)
> - ...

### Web3 Names

> **You:** "Is vitalik.eth taken? Get the socials."
>
> **Agent:** vitalik.eth is taken.
> - **Owner:** 0xd8dA...6045
> - **Twitter:** @VitalikButerin
> - **GitHub:** vbuterin

---

## Troubleshooting

### `npx` not found

Make sure Node.js 18+ is installed:

```bash
node --version  # Should be v18+
```

`npx` comes bundled with npm. If missing, reinstall Node.js from [nodejs.org](https://nodejs.org).

### Cached old version

Clear the npx cache and get the latest:

```bash
npx -y @robotdomainsearch/mcp@latest
```

Or clear manually:

```bash
rm -rf ~/.npm/_npx
```

### Binary download fails

The package downloads a platform-specific binary on install. Check:
- Network connectivity
- Firewall/proxy settings

Try installing globally:

```bash
npm install -g @robotdomainsearch/mcp
```

### Tools not appearing in client

1. Confirm server is listed in your MCP settings
2. Restart your AI client after config changes
3. Validate JSON config (no trailing commas)
4. Check that the npx command runs successfully in terminal

---

## Data Safety

The MCP server only sends domain names and query parameters to the RobotDomainSearch API:

- **No telemetry** — No analytics or usage data sent
- **No local storage** — No files written to disk
- **HTTPS only** — All API communication encrypted
- **No API keys** — Public endpoints work without authentication

For paid endpoints, your wallet address is used for payment only.

---

## Links

- [RobotDomainSearch](https://robotdomainsearch.com) — Main website
- [MCP Documentation](https://robotdomainsearch.com/mcp) — Full MCP docs
- [npm Package](https://www.npmjs.com/package/@robotdomainsearch/mcp) — @robotdomainsearch/mcp
- [Model Context Protocol](https://modelcontextprotocol.io/) — MCP specification
- [`rds-cli` skill](../rds-cli/SKILL.md) — CLI alternative
