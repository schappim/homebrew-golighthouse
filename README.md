# Homebrew Tap for golighthouse

The Homebrew tap for [golighthouse](https://github.com/schappim/golighthouse),
a single Go binary that runs Lighthouse on every page of a website, a
technical SEO site audit (the issues of Semrush's Site Audit that can be
measured from the site itself), and every AI agent-readiness check of Cloudflare's
[Is Your Site Agent-Ready?](https://isitagentready.com) scanner, from your own
machine.

## Installation

```bash
# Add the tap
brew tap schappim/golighthouse

# Newer Homebrew asks you to trust third-party taps
brew trust schappim/golighthouse

# Install golighthouse
brew install golighthouse

# Upgrade to the latest version
brew upgrade golighthouse
```

Lighthouse needs Node.js and Chrome. golighthouse uses the ones on your
machine when they are new enough, and otherwise downloads its own copies into
its cache on first use. `golighthouse doctor` shows what it will use.

## Usage

```bash
# AI agent readiness: score, level, evidence and fixes (a few seconds)
golighthouse agent example.com
golighthouse agent example.com --prompt             # fix list for a coding agent
golighthouse agent example.com --only dnsAid        # re-check after a fix

# Technical SEO audit of every page: errors, warnings and notices
golighthouse audit example.com
golighthouse audit example.com --prompt             # fix list for a coding agent

# Lighthouse on every page found in the sitemap (or by following links)
golighthouse lighthouse example.com
golighthouse lighthouse example.com --per-section 3 # sample 3 pages per top-level path
golighthouse lighthouse example.com/pricing --page  # one page

# Both, with report.html, report.md and summary.json
golighthouse scan example.com --open

# In CI: exit code 3 when a threshold is missed
golighthouse scan example.com --min-score performance=80 --min-agent-score 90 --min-level 4
```

Every command takes `--json` for scripting, and `golighthouse mcp` serves the
same tools to AI apps over MCP.

## AI agents

The formula installs an [Agent Skills](https://agentskills.io) skill that
teaches coding agents (Claude Code, Codex, Gemini CLI, Cursor, OpenCode…) to
audit a site with golighthouse and work through the fixes:

```bash
ln -s "$(brew --prefix)/opt/golighthouse/share/golighthouse/skills/golighthouse" ~/.agents/skills/golighthouse
```

## Documentation

For complete documentation, see the [golighthouse README](https://github.com/schappim/golighthouse).

## License

MIT License
