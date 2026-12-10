---
name: sandbox-stable
description: Maintain existing Cloudflare Sandbox apps on @cloudflare/sandbox 0.x, the legacy library with getSandbox() and the exported Sandbox class. Use sandbox-next for new sandbox work and apps on 1.x, and sandbox-migrate-to-next to move a 0.x app to 1.0.
---

# Sandbox SDK 0.x (legacy)

Sandbox SDK 0.x gives a Worker a `Sandbox` class built on [Cloudflare Containers](https://developers.cloudflare.com/containers/index.md). It is no longer the default npm release: `npm i @cloudflare/sandbox` installs 1.x, which is a different library.

**Prefer the [Sandbox SDK 0.x docs](https://developers.cloudflare.com/sandbox/sdk/index.md) and the installed 0.x types over memory.** The pages under `/sandbox/` outside `/sandbox/sdk/` describe 1.x and do not apply here. This skill is a gate, a contract, and a retrieval map.

Check the [support window for 0.x](https://developers.cloudflare.com/sandbox/sdk/migrate/index.md#support-for-sandbox-sdk-0x) before planning work: 0.x receives bug and security fixes for a limited time and no new features. Existing apps can keep shipping on 0.x. Tell the user about the support window, and do not start a port unless they ask.

## 1. Gate: confirm the version

Read the installed `@cloudflare/sandbox` version from `package.json` and the lockfile before writing code.

| If you find | Action |
| --- | --- |
| `@cloudflare/sandbox` 0.x with `getSandbox()` or an exported `Sandbox` class | Stay here. |
| `@cloudflare/sandbox` 1.x, a Durable Object class that calls `this.ctx.container`, or no sandbox code yet | Load `sandbox-next`. Do not start new work on 0.x. |
| The user wants to move to 1.0 | Load `sandbox-migrate-to-next`. Do not half-apply 1.x APIs to a 0.x app. |

Keep the npm package and the `docker.io/cloudflare/sandbox` image on the same 0.x version. Pin both; an unpinned install or upgrade resolves to 1.x and breaks the app. The migration guide names the last 0.x release to pin to.

## 2. Contract

- `await sandbox.exec(command)` takes a **command string**, runs it in a shell session, and resolves when the command **finishes**, with buffered `stdout`, `stderr`, and `exitCode`.
- Long-running and streaming work use the 0.x command APIs (`startProcess`, `execStream`, and related helpers). Do not use 1.x argument arrays or `process.output()` handles here.
- Sessions preserve working directory and environment across commands. See the Sessions docs when state must carry across calls.
- Browser terminals use `sandbox.terminal(request)` and the session helpers.
- Avoid these 0.x features in new work, because they are deprecated: the HTTP and WebSocket transports, `exposePort()`, default sessions, and the separate streaming methods. Prefer RPC transport. See the [deprecation changelog entry](https://developers.cloudflare.com/changelog/post/2026-06-09-deprecating-sandbox-sdk-features/).
- Keep non-secret configuration in the sandbox environment and live credentials in the Worker. Use outbound handlers when processes call external APIs.
- Production preview hostnames need wildcard DNS on a custom domain.
- A self-deployed bridge stays on the same 0.x package and image. See [Bridge](https://developers.cloudflare.com/sandbox/sdk/bridge/index.md).

Minimal shape:

```ts
import { getSandbox, proxyToSandbox, Sandbox } from "@cloudflare/sandbox";

export { Sandbox };

const sandbox = getSandbox(env.Sandbox, "user-123");
const result = await sandbox.exec('python3 -c "print(2 + 2)"');
// result.stdout, result.exitCode, result.success
```

## 3. Retrieve: open the page for the task

Fetch the page before implementing. Installed 0.x types win over guesses.

| You need to | Open |
| --- | --- |
| Orient | [Sandbox SDK 0.x](https://developers.cloudflare.com/sandbox/sdk/index.md) · [Concepts](https://developers.cloudflare.com/sandbox/sdk/concepts/index.md) |
| First Worker, template, Docker | [Getting started](https://developers.cloudflare.com/sandbox/sdk/get-started/index.md) |
| `exec`, streaming, background processes | [Commands API](https://developers.cloudflare.com/sandbox/sdk/api/commands/index.md) · [Execute commands](https://developers.cloudflare.com/sandbox/sdk/guides/execute-commands/index.md) · [Background processes](https://developers.cloudflare.com/sandbox/sdk/guides/background-processes/index.md) · [Streaming output](https://developers.cloudflare.com/sandbox/sdk/guides/streaming-output/index.md) |
| Sessions and shell state across commands | [Sessions concept](https://developers.cloudflare.com/sandbox/sdk/concepts/sessions/index.md) · [Sessions API](https://developers.cloudflare.com/sandbox/sdk/api/sessions/index.md) |
| `getSandbox` options, sleep, destroy | [Lifecycle API](https://developers.cloudflare.com/sandbox/sdk/api/lifecycle/index.md) · [Sandbox options](https://developers.cloudflare.com/sandbox/sdk/configuration/sandbox-options/index.md) |
| Wrangler, Dockerfile, environment variables, transport | [Configuration](https://developers.cloudflare.com/sandbox/sdk/configuration/index.md) |
| Files | [Files API](https://developers.cloudflare.com/sandbox/sdk/api/files/index.md) · [Manage files](https://developers.cloudflare.com/sandbox/sdk/guides/manage-files/index.md) · [File watching](https://developers.cloudflare.com/sandbox/sdk/api/file-watching/index.md) |
| Buckets and mounts | [Storage API](https://developers.cloudflare.com/sandbox/sdk/api/storage/index.md) · [Mount buckets](https://developers.cloudflare.com/sandbox/sdk/guides/mount-buckets/index.md) |
| Backups | [Backups API](https://developers.cloudflare.com/sandbox/sdk/api/backups/index.md) · [Backup and restore](https://developers.cloudflare.com/sandbox/sdk/guides/backup-restore/index.md) |
| Ports and preview URLs | [Ports API](https://developers.cloudflare.com/sandbox/sdk/api/ports/index.md) · [Expose services](https://developers.cloudflare.com/sandbox/sdk/guides/expose-services/index.md) · [Custom domain](https://developers.cloudflare.com/sandbox/sdk/guides/preview-urls-custom-domain/index.md) |
| Tunnels | [Tunnels API](https://developers.cloudflare.com/sandbox/sdk/api/tunnels/index.md) |
| WebSockets and Workers connections | [WebSocket connections](https://developers.cloudflare.com/sandbox/sdk/guides/websocket-connections/index.md) · [Workers connections](https://developers.cloudflare.com/sandbox/sdk/guides/workers-connections/index.md) |
| Browser or PTY terminal | [Terminal API](https://developers.cloudflare.com/sandbox/sdk/api/terminal/index.md) · [Browser terminals](https://developers.cloudflare.com/sandbox/sdk/guides/browser-terminals/index.md) |
| Code interpreter | [Interpreter API](https://developers.cloudflare.com/sandbox/sdk/api/interpreter/index.md) · [Code execution](https://developers.cloudflare.com/sandbox/sdk/guides/code-execution/index.md) |
| Git in the sandbox | [Git workflows](https://developers.cloudflare.com/sandbox/sdk/guides/git-workflows/index.md) |
| Secrets and egress | [Outbound traffic](https://developers.cloudflare.com/sandbox/sdk/guides/outbound-traffic/index.md) |
| Docker-in-Docker | [Docker in Docker](https://developers.cloudflare.com/sandbox/sdk/guides/docker-in-docker/index.md) |
| Deploy | [Deploy a Sandbox application](https://developers.cloudflare.com/sandbox/sdk/guides/deploy/index.md) |
| Limits and pricing | [Platform](https://developers.cloudflare.com/sandbox/sdk/platform/index.md) |
| Self-deployed bridge | [Bridge](https://developers.cloudflare.com/sandbox/sdk/bridge/index.md) · [Bridge HTTP API](https://developers.cloudflare.com/sandbox/sdk/bridge/http-api/index.md) |
| Everything else | [Guides](https://developers.cloudflare.com/sandbox/sdk/guides/index.md) · [API reference](https://developers.cloudflare.com/sandbox/sdk/api/index.md) |
| Move to 1.0 | `sandbox-migrate-to-next` · [Migrate from Sandbox SDK 0.x](https://developers.cloudflare.com/sandbox/sdk/migrate/index.md) |

To find deprecated 0.x features in a codebase while staying on 0.x:

```sh
rg 'SANDBOX_TRANSPORT|transport:|exposePort\(|enableDefaultSession|execStream\(|readFileStream|writeFileStream'
```

## 4. Before you ship

- The npm package and container image are pinned to the same 0.x version.
- Typecheck against the installed 0.x types.
- No live secrets in the sandbox environment.
- The user knows the 0.x support window. Move to 1.0 with `sandbox-migrate-to-next` only when they ask.

## Skill feedback

If the user reports that this skill gave incorrect or outdated guidance, or is missing information, read [references/skill-feedback.md](references/skill-feedback.md).
