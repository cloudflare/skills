---
name: sandbox-migrate-to-next
description: Migrate a Cloudflare Sandbox app from @cloudflare/sandbox 0.x to Sandbox SDK 1.0, replacing the package's Sandbox class with a Durable Object class that starts its own container. Use sandbox-next for apps already on 1.x and sandbox-stable to keep maintaining a 0.x app.
---

# Migrate Sandbox SDK 0.x to 1.0

Follow the [migration guide](https://developers.cloudflare.com/sandbox/sdk/migrate/index.md). It is the source of truth for every step, command, and replacement; fetch the page for each step rather than working from memory. This skill gives the order of work and the mistakes that cannot be undone.

Version 1.0 is not an upgrade of the same API. In 0.x the package's `Sandbox` class is the Durable Object. In 1.0 you write the Durable Object class, and it calls the container through `this.ctx.container`. Read [Changes in Sandbox SDK 1.0](https://developers.cloudflare.com/sandbox/sdk/migrate/changes-in-1-0/index.md) first.

Only migrate when the user asks. New projects use `sandbox-next`. Day-to-day work on a 0.x app uses `sandbox-stable`.

## Hard rules

- **The switch is one-way.** The deploy that moves a class to the Durable Object scheduling policy cannot be undone. Rolling back to a 0.x Worker version afterwards does not restore working sandboxes. Never run that deploy without the user's explicit go-ahead.
- **Rehearse on a staging Worker first**, with its own configuration file, a different Worker name, and a different name for each container, and with sandboxes running in it.
- **Files in 0.x containers do not carry over.** Save what users need before the switch, using the backup path the guide describes.
- **No gradual rollout.** A deployment cannot mix the two versions. Choose in place or side by side instead.
- **Install the default tag for 1.x** (`@cloudflare/sandbox`), not `@next`, and do not mix a 0.x package or image with 1.x code.
- **Do not translate call by call from memory.** Sessions, command strings, `getSandbox()` options, hooks, transports, and several helpers have no direct equivalent. Use the [API map](https://developers.cloudflare.com/sandbox/sdk/migrate/api-map/index.md).

## Steps

1. **Check the starting point.** The guide compares 1.0 with the last 0.x release. If the app is on an earlier 0.x release, upgrade the package and the matching image to that release first, and confirm the app still works.
2. **Inventory what the app uses.** Run the search command from [Find the pages your application needs](https://developers.cloudflare.com/sandbox/sdk/migrate/index.md#find-the-pages-your-application-needs) and list the migration page for each name it finds. Show the user the list.
3. **Choose a path with the user**, from [Plan the move to Sandbox SDK 1.0](https://developers.cloudflare.com/sandbox/sdk/migrate/plan-the-move/index.md):
   - In place: one deploy moves every sandbox. Running commands end and files are lost. Suits short-lived sandboxes.
   - [Side by side](https://developers.cloudflare.com/sandbox/sdk/migrate/move-side-by-side/index.md): a 1.0 class under a new name runs next to the 0.x class and each sandbox moves on its next request. Suits long-lived sandboxes.
4. **Write the 1.0 class.** Follow [Replace the Sandbox class](https://developers.cloudflare.com/sandbox/sdk/migrate/replace-the-sandbox-class/index.md): the new base image with the tools your commands use, the `sandbox-shim` helper, the container and class configuration, and the class itself. Keep the class name for an in-place move so each sandbox name reaches the same Durable Object and storage.
5. **Replace each feature** using the page from step 2. Every app needs [Change command calls](https://developers.cloudflare.com/sandbox/sdk/migrate/commands/index.md); most need [Change file calls](https://developers.cloudflare.com/sandbox/sdk/migrate/files/index.md).
6. **Run locally** and send a request to every route that uses a sandbox.
7. **Prepare for the switch** as the plan page describes: an `alarm()` handler that tolerates a leftover 0.x alarm, replacements for `schedule()` callbacks, clients that reconnect when a socket goes silent, and saved files.
8. **Rehearse on staging, then deploy production** with the user's go-ahead, when no long-running commands are active. Use the deploy sequence from the plan page for the project's CLI.
9. **Check and clean up.** Wait a few minutes, send real requests, then remove the old container application as the plan page describes. Deleting a class does not delete its container application.

## Page for each 0.x feature

| 0.x code | Page |
| --- | --- |
| `Sandbox`, `getSandbox()`, `sleepAfter`, `keepAlive`, `envVars`, `onStart()`, `onStop()` | [Replace the Sandbox class](https://developers.cloudflare.com/sandbox/sdk/migrate/replace-the-sandbox-class/index.md) |
| `exec()`, `execStream()`, `createSession()`, timeouts | [Change command calls](https://developers.cloudflare.com/sandbox/sdk/migrate/commands/index.md) |
| `readFile()`, `writeFile()`, `listFiles()`, `watch()` | [Change file calls](https://developers.cloudflare.com/sandbox/sdk/migrate/files/index.md) |
| `startProcess()`, `streamProcessLogs()` | [Move background processes](https://developers.cloudflare.com/sandbox/sdk/migrate/background-processes/index.md) |
| `exposePort()`, `proxyToSandbox()`, `wsConnect()` | [Move preview URLs](https://developers.cloudflare.com/sandbox/sdk/migrate/preview-urls/index.md) |
| `tunnels` | [Move tunnels](https://developers.cloudflare.com/sandbox/sdk/migrate/tunnels/index.md) |
| `terminal()`, `SandboxAddon` | [Move browser terminals](https://developers.cloudflare.com/sandbox/sdk/migrate/terminals/index.md) |
| Outbound rules, `enableInternet`, `interceptHttps`, `gitCheckout()` | [Move outbound rules](https://developers.cloudflare.com/sandbox/sdk/migrate/outbound-traffic/index.md) |
| `mountBucket()` | [Move bucket mounts](https://developers.cloudflare.com/sandbox/sdk/migrate/bucket-mounts/index.md) |
| `createBackup()`, `restoreBackup()` | [Move backups](https://developers.cloudflare.com/sandbox/sdk/migrate/backups/index.md) |
| `runCode()`, `createCodeContext()` | [Replace the code interpreter](https://developers.cloudflare.com/sandbox/sdk/migrate/code-interpreter/index.md) |
| `sandbox/opencode`, `sandbox/openai`, `sandbox/bridge`, `WarmPool`, Docker-in-Docker | [Move other 0.x features](https://developers.cloudflare.com/sandbox/sdk/migrate/other-features/index.md) |
| Anything else | [API map](https://developers.cloudflare.com/sandbox/sdk/migrate/api-map/index.md) |

## Behaviour that changes

Check each against [Change command calls](https://developers.cloudflare.com/sandbox/sdk/migrate/commands/index.md) and [Changes in Sandbox SDK 1.0](https://developers.cloudflare.com/sandbox/sdk/migrate/changes-in-1-0/index.md) while porting:

- `exec()` takes an argument array and runs no shell; wrap 0.x command strings that use pipes or redirects in an explicit shell.
- Each `exec()` starts in `/` and does not inherit the variables passed to `start()` except `PATH`. A 0.x command relied on `/workspace` and the session environment; pass `cwd` and `env` on every call.
- Output arrives as bytes from `process.output()` or as streams on the process.
- A missing executable throws instead of returning exit code 127.
- The container has no Internet access unless `start()` enables it.
- The new base image has none of the tools the 0.x image shipped, such as Python and Git, unless you add them.
- The package stores nothing, retries nothing, and sets no time limits.

## Skill feedback

If the user reports that this skill gave incorrect or outdated guidance, or is missing information, read [references/skill-feedback.md](references/skill-feedback.md).
