# RobotDomainSearch Skills

AI agent skills for the [RobotDomainSearch](https://robotdomainsearch.com) CLI — domain intelligence from your terminal.

## Available Skills

| Skill | Description |
|-------|-------------|
| [`rds-cli`](skills/rds-cli/SKILL.md) | Install and use the RDS CLI for domain research |

## Install (AI Agents)

Add the RDS CLI skill to your agent:

```bash
npx skills add erickuhn19/rds-skills
```

Works with Claude Code, OpenClaw, Cursor, Codex, Windsurf, and [40+ other agents](https://skills.sh).

## Install (Humans)

### Homebrew (macOS/Linux)

```bash
brew install robotdomainsearch/tap/rds
```

### Shell Script

```bash
curl -sSL https://raw.githubusercontent.com/erickuhn19/rds-skills/main/scripts/install.sh | sh
```

### Manual Download

Download the latest release from [GitHub Releases](https://github.com/robotdomainsearch/releases/releases/latest).

## Quick Start

```bash
# Check domain availability
rds check --name myapp --tld com,io,dev

# WHOIS lookup
rds whois example.com

# Browse live auctions
rds auctions --ending-within 24h

# Check online name presence
rds presence "MyBrandName"

# Domain intelligence (parking detection)
rds intel parked-domain.com

# ENS name check
rds ens check vitalik.eth
```

## Links

- [RobotDomainSearch](https://robotdomainsearch.com) — Main website
- [API Documentation](https://api.robotdomainsearch.com) — REST API
- [CLI Releases](https://github.com/robotdomainsearch/releases/releases) — Download binaries
- [skills.sh](https://skills.sh) — AI agent skills directory

## License

MIT
