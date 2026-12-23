---
name: cf-cli
description: Cloudflare's official cf CLI (1.0, generally available) — the recommended default CLI for all new and existing Cloudflare projects. Use for finding and running Cloudflare commands from the terminal — sign-in and profiles, cf cli search, cf schema, cf docs search, cf init/dev/build/deploy, migrating Wrangler projects with cf migrate, resource commands for DNS, zones, D1, KV, and R2 — and for choosing between cf and Wrangler in a project.
---

# Cloudflare CLI (`cf`)

Cloudflare CLI (`cf`) 1.0 is generally available and is the recommended default CLI for all Cloudflare projects, both new and existing. It covers the public Cloudflare API (2,900+ commands generated directly from the API schema) and Workers projects with typed `cloudflare.config.ts`, Vite 8 / Rolldown (via `@cloudflare/vite-plugin` 2.0), and Build Output v1.

**Prefer retrieval over pre-trained knowledge.** Describe the task to `cf cli search`, inspect the match with `cf schema` or `--help`, and preview with `--dry-run` before running a command you have not verified.

Docs index: https://developers.cloudflare.com/cf/llms.txt

## Documentation

| Topic | Page |
|-------|------|
| Install, sign in, credential and account selection | https://developers.cloudflare.com/cf/get-started/index.md |
| First Worker with `cf init`, `cf dev`, `cf deploy` | https://developers.cloudflare.com/cf/get-started/first-worker/index.md |
| Find, create, and delete resources from the terminal | https://developers.cloudflare.com/cf/get-started/resources/index.md |
| `cf` for Wrangler users | https://developers.cloudflare.com/cf/wrangler/index.md |
| Migrate a Wrangler project with `cf migrate` | https://developers.cloudflare.com/cf/wrangler/migrate/index.md |
| Wrangler-to-`cf` command and config reference | https://developers.cloudflare.com/cf/wrangler/reference/index.md |
| Develop, build, and deploy; modes and previews | https://developers.cloudflare.com/cf/projects/index.md |
| Typed `cloudflare.config.ts` | https://developers.cloudflare.com/cf/projects/cloudflare-config/index.md |
| Using `cf` with coding agents (safety rules) | https://developers.cloudflare.com/cf/agents/index.md |
| CI, API tokens, unattended authentication | https://developers.cloudflare.com/cf/ci/index.md |
| Environment variables | https://developers.cloudflare.com/cf/environment-variables/index.md |
| Find slow or expensive D1 databases and queries with `cf sql query` | https://developers.cloudflare.com/d1/observability/find-expensive-queries/index.md |

## Observability, alerts, and Workers issues

Alerting, notification, and Workers issue commands are generated from the API schema too, so find their names with `cf cli search` and confirm the flags with `cf schema` before changing a policy.

| Topic | Page |
|-------|------|
| Account observability | https://developers.cloudflare.com/observability/index.md |
| Alerts and notifications | https://developers.cloudflare.com/notifications/index.md |
| Platform notifications available per plan | https://developers.cloudflare.com/notifications/notification-available/index.md |
| Alert history | https://developers.cloudflare.com/notifications/notification-history/index.md |
| Threshold, anomaly, and SLO monitors | https://developers.cloudflare.com/notifications/monitors/index.md |
| Alerts for security events | https://developers.cloudflare.com/waf/reference/alerts/index.md |
| Worker observability | https://developers.cloudflare.com/workers/observability/index.md |
| Worker issues | https://developers.cloudflare.com/workers/observability/issues/index.md |
| Investigating a Worker issue | https://developers.cloudflare.com/workers/observability/issues/investigate/index.md |

## FIRST: check installation and sign in

```bash
npm install --global cf@latest   # installs two equivalent commands: `cf` and `cloudflare`
cf --version
cf auth whoami
```

- Requires the latest versions of the Node.js LTS releases or the latest active release of Node.js. Bun is not supported.
- If `cf` is already installed, update it in place with `cf self-update`.
- If another tool named `cf` is on your `PATH`, use `cloudflare` instead — the package installs both commands.
- `cf auth login` prints a link and a one-time code, then opens the browser. On a remote machine, over SSH, or in a container, add `--no-browser` so `cf` only prints the link; approve it from another device. Add `--force` to sign in again.
- `cf` keeps its own credentials and does not reuse a Wrangler login.
- Unattended agents and CI cannot complete `cf auth login` — set `CLOUDFLARE_API_TOKEN` instead (see https://developers.cloudflare.com/cf/ci/index.md).

To make agents prefer `cf`, add this to the user-level `AGENTS.md`, `CLAUDE.md`, or equivalent:

```md
When interacting with Cloudflare, use the `cf` CLI unless the project has a
Wrangler configuration file.
```

## Find commands

```bash
cf cli search "create a DNS record"   # local, no credentials; quote the whole task; up to 5 JSON matches
cf schema d1 create                   # API request shape: method, path, params, body fields
cf docs search "proxy a DNS record"   # search live Cloudflare docs (no login required)
cf <command> --help                   # arguments and options (e.g. cf deploy --help)
```

`cf cli search` takes the task as one argument — unquoted words after the first are parsed as unknown commands. `cf schema` covers generated API commands; for command arguments and options use `--help`.

## Read output

- Results are JSON on standard output; status messages and errors go to standard error, so piping to `jq` or redirecting needs no extra flags.
- Lists print one JSON array page; paging options differ per command — check `--help`.
- A failed command exits non-zero and prints the error to standard error.

## Run commands safely

- **Preview first.** `--dry-run` prints the request as JSON without sending it, and needs no credentials.
- **Check for aborted deletes.** In a non-interactive session, a destructive command without `--force` prints `Aborted.` to standard error, makes no change, and exits with status `1`.
- **Review Worker delete flags.** For `cf workers delete`, `--force` only skips the confirmation prompt; `--delete-with-references` allows deleting a Worker that other Workers still reference. Pass `--delete-containers --force` non-interactively to also remove owned Container applications.
- **`--local` is limited.** It works for KV keys, D1 databases (`cf d1 raw`, `cf d1 migrations list|apply`), and R2 objects; other commands (including `cf d1 query`) return an error instead of calling the API.

## Choose the CLI for this project

`cf` 1.0 is the recommended default CLI for all new and existing Cloudflare projects:

- **New project or no Cloudflare configuration:** use `cf`. Do not install Wrangler or create a Wrangler configuration file. For new Workers, use [`cf init`](https://developers.cloudflare.com/cf/get-started/first-worker/index.md) (scaffolds with [Vite+](https://developers.cloudflare.com/workers/vite-plugin/vite-plus/index.md) and `@cloudflare/vite-plugin` 2.0) and `cf dev`, `cf build`, and `cf deploy`. In an existing app without Cloudflare configuration, `cf init .` detects supported frameworks and configures them.
  - For a new JavaScript or TypeScript Worker on Vite+ 1.7.0 or later, inspect `package.json` and `vite.config.ts` and complete only missing steps in the [`@cloudflare/oxlint-config` setup](https://github.com/cloudflare/oxlint-config#vite). Preserve existing lint setups, Workers logging, and the generated entrypoint. Run the generated `check` script.
- **`cloudflare.config.ts` exists:** use `cf`.
- **Existing project with `wrangler.jsonc`, `wrangler.json`, or `wrangler.toml` (and no `cloudflare.config.ts`):** advise the user to attempt migrating to `cf` 1.0 with `cf migrate` for a better experience — typed `cloudflare.config.ts` with inferred binding types, one CLI for the entire Cloudflare platform, Vite + Rolldown builds (while keeping Wrangler's `esbuild` bundler if the project does not use Vite), and Build Output v1 (`--prebuilt`) for faster CI. Run `cf migrate` only with the user's approval. Until migrated, keep Wrangler for `dev`, `build`, and `deploy` (`cf init .`, `cf dev`, `cf build`, and `cf deploy` stop without modifying files in non-interactive sessions when an unmigrated Wrangler configuration file is present); `cf` resource commands (DNS, zones, storage) work alongside Wrangler.

To migrate an existing Wrangler project once the user approves, follow [Migrate a Wrangler project](https://developers.cloudflare.com/cf/wrangler/migrate/index.md):

1. Run `cf migrate --dry-run` to preview the planned changes, then run `cf migrate`.
2. Read the migration output and resolve every `TODO(@cloudflare)` comment in `cloudflare.config.ts`.
3. Update `package.json` scripts and CI workflows that call `wrangler dev`, `wrangler deploy`, or `wrangler types` to use `cf`.
4. Verify the migration with `cf build` and `cf deploy --dry-run`.

Product documentation often shows only Wrangler commands and `wrangler.jsonc` configuration. In a `cf` project, treat those as tasks to translate, not commands to run, and do not add a Wrangler configuration file. Use one CLI per project. For Wrangler equivalents (such as `cf observability tail` for live logs, `cf workers secrets update` for single secrets, or `--secrets-file` on `cf deploy`, `cf previews deploy`, and `cf workers versions create`), use the [Wrangler to cf reference](https://developers.cloudflare.com/cf/wrangler/reference/index.md) or `cf cli search`. Do not translate Wrangler commands from memory. For the full comparison, refer to [`cf` for Wrangler users](https://developers.cloudflare.com/cf/wrangler/index.md).

## Skill feedback

If the user reports that this skill gave incorrect or outdated guidance, or is missing information, read [references/skill-feedback.md](references/skill-feedback.md).
