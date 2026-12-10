---
name: sandbox-next
description: Build or maintain Cloudflare sandbox apps on the current release, where a Durable Object you write starts a Linux container through ctx.container and @cloudflare/sandbox 1.x adds file, mount, and backup helpers. Use for new sandbox work and apps on @cloudflare/sandbox 1.x. Use sandbox-stable for apps on 0.x and sandbox-migrate-to-next to move a 0.x app to 1.0.
---

# Sandboxes on Cloudflare (Sandbox SDK 1.x)

Your knowledge of the Sandbox SDK is probably the 0.x library (`getSandbox()`, the exported `Sandbox` class, command strings, sessions). Version 1.0 is a different library. **Prefer the current docs and installed types over memory.** This skill is a gate, a contract, and a retrieval map.

In 1.x you write the Durable Object class. It starts a container through `this.ctx.container` and calls it directly. `@cloudflare/sandbox` holds only small helpers that run inside a container you already started.

## 1. Gate: confirm the version

Read the installed `@cloudflare/sandbox` version from `package.json` and the lockfile before writing code.

| If you find | Action |
| --- | --- |
| No sandbox code yet, or `@cloudflare/sandbox` 1.x | Stay here. |
| `@cloudflare/sandbox` 0.x, `getSandbox()`, `export { Sandbox }`, or a `FROM docker.io/cloudflare/sandbox` base image | Load `sandbox-stable`. Do not apply 1.x APIs to a 0.x app. |
| The user wants to move a 0.x app to 1.0 | Load `sandbox-migrate-to-next`. |

Install the default tag (`npm i @cloudflare/sandbox`). Do not install `@cloudflare/sandbox@next`: that tag does not track the 1.x line. Confirm with `npm view @cloudflare/sandbox dist-tags` when the version matters.

If the code only needs to call methods your Worker defines and does not need Linux, a Dynamic Worker may fit better than a container. See [Choose a sandbox environment](https://developers.cloudflare.com/sandbox/concepts/index.md).

## 2. Contract

Verify each of these against the linked page before relying on it.

- **You own the class.** Declare a Durable Object class with a container that uses the Durable Object scheduling policy (public beta), then call `this.ctx.container.start({ image, entrypoint, enableInternet })`. See [Run a Linux command](https://developers.cloudflare.com/sandbox/get-started/index.md) for the configuration in both `cf` and Wrangler form.
- **`exec()` takes an argument array and runs no shell.** For pipes, redirects, or `&&`, start a shell yourself, such as `["sh", "-c", "npm ci && npm test"]`.
- **Nothing carries between `exec()` calls.** There are no sessions. Each call starts in `/`, even when the image sets `WORKDIR`, and does not inherit the variables passed to `start()` except `PATH`. Pass `cwd` and `env` on every call.
- **`exec()` returns a process handle.** `await process.output()` waits for exit and returns `stdout` and `stderr` as bytes; decode them. A non-zero exit code does not throw. A missing executable does throw.
- **No Internet by default.** A container reaches the Internet only when `start()` passes `enableInternet: true`. To allow one destination, or to add a credential the container never sees, register an outbound handler. See [Credentials and network access](https://developers.cloudflare.com/sandbox/network/index.md).
- **Your image supplies every tool.** `cloudflare/debian-trixie` and `node:24-trixie-slim` do not include Python, Git, `curl`, `wget`, `jq`, or `unzip`.
- **Package helpers need the shim.** `Files`, `S3Mount`, and `DirectoryBackup` need `/usr/local/bin/sandbox-shim` in the image, copied from the `docker.io/cloudflare/sandbox` image whose tag matches the installed package version, and the `nodejs_compat` flag on the Worker. See [`@cloudflare/sandbox` requirements](https://developers.cloudflare.com/sandbox/reference/index.md).
- **Lifetime is your code.** The package does not start, stop, or monitor the container, writes nothing to Durable Object storage, retries nothing, and sets no time limits. Set the inactivity timeout in your class, store any record you need, and bound a command with GNU `timeout`. See [Sandbox lifetime](https://developers.cloudflare.com/sandbox/concepts/lifetime/index.md).
- **A deploy does not replace running containers.** A new image, and any code that runs only at container start, applies to containers started after the deploy.
- **Local development needs Docker running.** Check the Wrangler version the get-started page requires for the image you use.

## 3. Retrieve: open the page for the task

Find other pages in the [Sandbox docs index](https://developers.cloudflare.com/sandbox/llms.txt).

| You need to | Open |
| --- | --- |
| Orient, or choose Containers or Dynamic Workers | [Overview](https://developers.cloudflare.com/sandbox/index.md) · [Choose a sandbox environment](https://developers.cloudflare.com/sandbox/concepts/index.md) |
| Create the first Worker, class, and configuration | [Run a Linux command](https://developers.cloudflare.com/sandbox/get-started/index.md) |
| Look up `start()`, `exec()`, ports, snapshots | [Durable Object container API](https://developers.cloudflare.com/containers/api/durable-object-container/index.md) |
| Run commands, stream output, run background processes, open a terminal | [Run commands in a sandbox](https://developers.cloudflare.com/sandbox/commands/index.md) |
| Move files, keep a workspace, mount R2, back up a directory | [Work with files in a sandbox](https://developers.cloudflare.com/sandbox/files/index.md) |
| Open a web server that runs in a sandbox | [Preview a web application](https://developers.cloudflare.com/sandbox/previews/index.md) |
| Keep credentials out of the sandbox, limit egress, clone a private repository | [Credentials and network access](https://developers.cloudflare.com/sandbox/network/index.md) · [Sandbox security](https://developers.cloudflare.com/sandbox/concepts/security/index.md) |
| List a user's sandboxes, or run code when one stops | [Manage sandboxes](https://developers.cloudflare.com/sandbox/manage/index.md) |
| Run Claude Code, Codex, OpenCode, or another coding agent | [Run coding agents in a sandbox](https://developers.cloudflare.com/sandbox/coding-agents/index.md) |
| Install the package or use `Files`, `S3Mount`, `DirectoryBackup` | [`@cloudflare/sandbox` reference](https://developers.cloudflare.com/sandbox/reference/index.md) |
| Run generated JavaScript without Linux | [Run JavaScript](https://developers.cloudflare.com/sandbox/get-started/dynamic-workers/index.md) |
| Start from a working project | [references/examples.md](references/examples.md) |

## 4. Before you ship

- The `sandbox-shim` image tag matches the installed `@cloudflare/sandbox` version.
- Typecheck against generated types (`cf workers types` or `wrangler types`) after changing the container or class configuration.
- No live credentials in the container environment or image; use outbound handlers.
- Every `exec()` passes the `cwd` and `env` it depends on.
- The class sets how long a sandbox runs and what happens when it stops.

## Skill feedback

If the user reports that this skill gave incorrect or outdated guidance, or is missing information, read [references/skill-feedback.md](references/skill-feedback.md).
