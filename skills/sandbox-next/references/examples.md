# Sandbox examples

Pointers only. Prefer the repository tree and the docs.

<https://github.com/cloudflare/sandbox-sdk/tree/main/examples>

Start from the [minimal sandbox template](https://github.com/cloudflare/sandbox-sdk/tree/main/examples/minimal): a `Dockerfile`, a sandbox for each name in the URL, and file reads and writes with `@cloudflare/sandbox`.

For task walkthroughs with complete code, use the docs guides instead of guessing from an example: [commands](https://developers.cloudflare.com/sandbox/commands/index.md), [files](https://developers.cloudflare.com/sandbox/files/index.md), [previews](https://developers.cloudflare.com/sandbox/previews/index.md), and [coding agents](https://developers.cloudflare.com/sandbox/coding-agents/index.md).

Check that an example's `@cloudflare/sandbox` version matches the project before copying from it. Examples written for 0.x use `getSandbox()` and do not apply to 1.x.
