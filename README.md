# RobotDomainSearch Skills

AI agent skills for [RobotDomainSearch](https://robotdomainsearch.com) — domain intelligence for developers and AI agents.

## Available Skills

| Skill | Description | Best For |
|-------|-------------|----------|
| [`rds-cli`](skills/rds-cli/SKILL.md) | CLI tool for domain research | Shell scripting, terminal use |
| [`rds-mcp`](skills/rds-mcp/SKILL.md) | MCP server for AI agents | Claude, Cursor, Windsurf |

## Quick Comparison

| Feature | CLI | MCP |
|---------|-----|-----|
| Installation | `brew install robotdomainsearch/tap/rds` | `npx -y @robotdomainsearch/mcp` |
| Use case | Terminal, scripts, automation | AI agents, natural language |
| Configuration | None required | Add to MCP config |
| Offline capable | Yes (after install) | No (needs npx or global install) |

## Install (AI Agents)

### Method 1: Skills CLI

```bash
npx skills add robotdomainsearch/skills
```

### Method 2: Direct MCP Config

Add to your agent's MCP settings:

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

Works with Claude Code, Claude Desktop, Cursor, Windsurf, and [40+ other agents](https://skills.sh).

## Install (Humans)

### Homebrew (macOS/Linux)

```bash
brew install robotdomainsearch/tap/rds
```

### Shell Script

```bash
curl -sSL https://raw.githubusercontent.com/robotdomainsearch/skills/main/scripts/install.sh | sh
```

### Manual Download

Download from [GitHub Releases](https://github.com/robotdomainsearch/releases/releases/latest).

## Quick Start

### CLI

```bash
# Check domain availability
rds check --name myapp --tld com,io,dev

# WHOIS lookup
rds whois example.com

# Browse live auctions
rds auctions --ending-within 24h

# Check online name presence ($0.02)
rds presence "MyBrandName"

# Domain intelligence ($0.05)
rds intel parked-domain.com

# ENS name check
rds ens check vitalik.eth
```

### MCP (Natural Language)

Just ask your AI agent:

- "Is mycoolstartup.com available?"
- "Who owns google.com?"
- "Find .ai domain auctions under $500"
- "Is vitalik.eth taken?"

## Pricing

### Free Endpoints (60 req/min)

- Domain availability (`/check`)
- WHOIS/RDAP lookup (`/whois`)
- TLD list (`/tlds`)
- Registration links (`/register`)
- Auctions (`/auctions`)
- Aftermarket listings (`/v1/aftermarket`)
- ENS names (`/v1/ens/*`)

### Paid via x402 (USDC on Base)

| Endpoint | Price | Description |
|----------|-------|-------------|
| `/intel` | $0.05 | Parking detection, screenshots |
| `/v1/name-search-presence` | $0.02 | Online presence scoring |
| `/v1/valuation` | $0.02–$0.08 | Domain valuation |

Payments use the [x402 protocol](https://x402.org) — instant micropayments with USDC on Base mainnet.

## Links

- [RobotDomainSearch](https://robotdomainsearch.com) — Main website
- [API Documentation](https://api.robotdomainsearch.com) — REST API
- [MCP Documentation](https://robotdomainsearch.com/mcp) — MCP server
- [CLI Releases](https://github.com/robotdomainsearch/releases/releases) — Download binaries
- [npm Package](https://www.npmjs.com/package/@robotdomainsearch/mcp) — @robotdomainsearch/mcp
- [skills.sh](https://skills.sh/robotdomainsearch/skills/rds-cli) — AI skills directory

## License

MIT
