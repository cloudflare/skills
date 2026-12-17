# Cloudflare Skills

A collection of [Agent Skills](https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills) for building on Cloudflare, Workers, the Agents SDK, and the wider Cloudflare Developer Platform.

## Installing

Use the native plugin where supported to install both Cloudflare guidance and the Cloudflare MCP server. Agents that only support the Agent Skills standard can install the skills separately.

### Codex

Install from the Cloudflare plugin marketplace:

```sh
codex plugin marketplace add cloudflare/skills
codex plugin add cloudflare@cloudflare
```

Start a new Codex session after installation.

### Claude Code

Install using the [plugin marketplace](https://code.claude.com/docs/en/plugins/install#add-a-marketplace):

```
/plugin marketplace add cloudflare/skills
/plugin install cloudflare@cloudflare
```

### VS Code / GitHub Copilot

Install directly from this repository:

1. Enable `chat.plugins.enabled` in VS Code settings.
2. Open the Command Palette and run **Chat: Install Plugin From Source**.
3. Enter `https://github.com/cloudflare/skills`.

For marketplace installation or troubleshooting, see [VS Code's agent plugin documentation](https://code.visualstudio.com/docs/agent-customization/agent-plugins).

### Cursor

Install from the Cursor Marketplace or add manually via **Settings > Rules > Add Rule > Remote Rule (Github)** with `cloudflare/skills`.

### npx skills

Install using the [`npx skills`](https://skills.sh) CLI:

```
npx skills add https://github.com/cloudflare/skills
```

### GitHub CLI

Install using [`gh skill`](https://cli.github.com/manual/gh_skill) from the GitHub CLI:

```
gh skill install cloudflare/skills
```

### Clone / Copy

Clone this repo and copy the skill folders into the appropriate directory for your agent:

| Agent | Skill Directory | Docs |
|-------|-----------------|------|
| Claude Code | `~/.claude/skills/` | [docs](https://code.claude.com/docs/en/skills) |
| Cursor | `~/.cursor/skills/` | [docs](https://cursor.com/docs/context/skills) |
| OpenCode | `~/.config/opencode/skills/` | [docs](https://opencode.ai/docs/skills/) |
| OpenAI Codex | `~/.codex/skills/` | [docs](https://developers.openai.com/codex/skills/) |
| Pi | `~/.pi/agent/skills/` | [docs](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/skills.md) |

## Skills

Skills are contextual and auto-loaded based on your conversation. When a request matches a skill's triggers, the agent loads and applies the relevant skill to provide accurate, up-to-date guidance.

| Skill | Useful for |
|-------|------------|
| cloudflare | Helps agents discover which Cloudflare products fit their needs, then find the right skills and docs |
| basin | Building analytics workflows with Basin Pipelines, Basin Catalog, and Basin SQL; includes the Data Platform rebrand |
| k2 | Building durable K2 Streams with HTTP or Worker producers and subscription consumers |
| frameworks-on-cloudflare | Astro, SvelteKit, React Router, TanStack Start, Nuxt, Hono, and SPAs on Workers; routes to each framework's Workers guide and agent guidance |
| flagship | Feature flags with Flagship: the Workers binding, OpenFeature SDKs, targeting rules, percentage rollouts, and local flag stores |
| artifacts | Git-compatible versioned storage: the Workers binding, repo-scoped tokens, and pushing commits from a Worker |
| nextjs-on-cloudflare | Next.js on Workers with vinext; routes to vinext's upstream skills and docs |
| agents-sdk | Building stateful AI agents with state, scheduling, RPC, MCP servers, email, and streaming chat |
| durable-objects | Stateful coordination (chat rooms, games, booking), RPC, SQLite, alarms, WebSockets |
| sandbox-next | Sandbox on `@cloudflare/sandbox@next` (1.0 preview); recommended for new projects |
| sandbox-stable | Sandbox on the current stable `@cloudflare/sandbox` package |
| sandbox-migrate-to-next | Port a stable Sandbox app to `@cloudflare/sandbox@next` |
| cf-cli | Cloudflare CLI (`cf`) 1.0 — recommended default CLI for all new and existing Cloudflare projects, including migrating from Wrangler |
| wrangler | Deploying and managing unmigrated Wrangler projects (`wrangler.jsonc` / `wrangler.toml`) across Workers, KV, R2, D1, Vectorize, Queues, and Workflows |
| cloudflare-app-bootstrap | Getting a new or checked-out app to a working local request: bindings, secrets, initial data, and verification |
| workers-best-practices | Writing, reviewing, or configuring production Workers |
| workers-development | Local development and debugging with Local Explorer: binding data, traces, and logs; routes deployed-Worker debugging to observability |
| workers-profiling | Profiling CPU usage and allocation hotspots in deployed Workers and Durable Objects |
| cloudflare-email-service | Implementing or troubleshooting Email Sending, Email Routing, and delivery configuration |
| turnstile-spin | Setting up, repairing, or migrating Turnstile bot verification, including server-side Siteverify |
| web-perf | Auditing Core Web Vitals (FCP, LCP, TBT, CLS), render-blocking resources, network chains |
| cloudflare-one | Designing, configuring, troubleshooting, or reviewing [Cloudflare One](https://developers.cloudflare.com/cloudflare-one/) deployments across Access, Gateway, WARP, Tunnel, Magic WAN, DLP, CASB, posture, and identity, including service-token access for agents and other non-browser clients |
| cloudflare-one-migrations | Migration assessments, policy mapping, rollout plans, and gap analysis for Zscaler, Palo Alto, legacy VPN/SWG, and SASE migrations to Cloudflare One |
| gateway-workers | Writing and reviewing Workers invoked by the Forward action in Gateway HTTP policies |
| programmable-flow-protection | Writing, verifying, testing, and deploying Programmable Flow Protection programs that filter UDP traffic for Magic Transit |

## Repository layout

- `skills/<skill-name>/SKILL.md` contains the skill instructions loaded by agents.
- `skills/<skill-name>/references/` contains skill-specific supporting guides and examples.
- `skills/<skill-name>/scripts/` contains executable helpers for skills that provide API or setup workflows.
- `.claude-plugin/`, `.cursor-plugin/`, `.codex-plugin/`, `.antigravity-plugin/`, and `.agents/plugins/` contain client plugin manifests.
- `.github/scripts/` contains repository documentation and reference checks.
- `.github/workflows/` runs the repository's GitHub Actions checks.
- `plugin.json`, `mcp.json`, `mcp_config.json`, and `.mcp.json` describe the plugin and MCP server configuration.

## Local validation

From the repository root:

```sh
# Check Cloudflare reference files for copied fenced code blocks.
python3 .github/scripts/check-reference-code-blocks.py

# Run the Turnstile skill's offline persistence regression tests.
python3 -I -m unittest discover -s skills/turnstile-spin/tests -p 'test_*.py' -v

# Check shell syntax for the executable Turnstile scripts.
bash -n skills/turnstile-spin/scripts/*.sh
```

Pass `--strict` to make copied code blocks fail locally:

```sh
python3 .github/scripts/check-reference-code-blocks.py --strict
```

## MCP Servers

This plugin includes Cloudflare's main [remote MCP server](https://developers.cloudflare.com/agents/model-context-protocol/cloudflare/servers-for-cloudflare/) for enhanced functionality:

| Server | Purpose |
|--------|---------|
| cloudflare | Access the Cloudflare API and current developer documentation through the Code Mode MCP server |

Cloudflare also publishes product-specific MCP servers. This plugin intentionally bundles only the main `cloudflare` server.
