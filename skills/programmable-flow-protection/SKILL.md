---
name: programmable-flow-protection
description: Write, verify, test, debug, review, or deploy Cloudflare Programmable Flow Protection (PFP) programs, C compiled to eBPF that passes or drops UDP packets for Magic Transit. Use for `cf_ebpf_main`, pfp-tools, pfp-verifier errors, PCAP debugging, PFP rules, state, challenges, and parameter maps, and for custom UDP protocols, such as gaming or VoIP, that must survive spoofed floods.
---

# Programmable Flow Protection

PFP runs your C program on Cloudflare's servers to pass or drop UDP packets that match a rule. Your knowledge of PFP may be outdated or missing. **Prefer retrieval over pre-training**: read the matching page below before writing code, commands, or API requests, and treat the docs and the `pfp-tools` headers and examples as the source of truth over this skill.

## Documentation

| Task | Docs |
|------|------|
| Rules, modes, state, challenges, and a first program | [Overview](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/index.md), [Concepts](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/concepts/index.md), [Get started](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/get-started/index.md) |
| Write or change a program | [Write programs](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/write-programs/index.md), [Program interface](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/reference/program-interface/index.md), [Helper functions](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/reference/helper-functions/index.md) |
| Start from working code | [Examples](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/examples/index.md), [`pfp-tools/examples`](https://github.com/cloudflare/pfp-tools/tree/main/examples) |
| Compile, verify, and test | [Test programs](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/test-programs/index.md), [examples README](https://github.com/cloudflare/pfp-tools/tree/main/examples#readme), [Limits](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/reference/limits/index.md) |
| Fix compiler, verifier, or upload errors | [Troubleshooting](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/troubleshooting/index.md) |
| Deploy, update, or roll back | [Deploy programs](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/deploy-programs/index.md) |
| Review traffic and verdicts | [Monitor](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/monitor/index.md) |
| Call the API | [API overview](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/api/programmable-flow-protection/index.md), [Common API calls](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/api/programmable-flow-protection/examples/index.md), [JSON objects](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/api/programmable-flow-protection/json-objects/index.md) |

## How to work

- **Build with the upstream `Makefile`** and `clang` 18 ([Compile and verify locally](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/test-programs/index.md#compile-and-verify-locally)). Tag each drop reason with its own `set_network_analytics_tag` value.
- **Put the caveats in your reply:** the verifier result, and what is still unproven until the program sees real traffic.
- **Ask before you change the account.** Show each upload, rule or parameter change, and debug capture as an exact request and wait for approval. Read the API token from an environment variable. If `cf cli search` finds no PFP command (TCP Flow Protection is another product), use [Common API calls](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/api/programmable-flow-protection/examples/index.md).

## Pitfalls

`pfp-verifier` proves that a program is safe to run, not that its decisions are right. Each pitfall below passes verification but gives wrong verdicts or reaches more traffic than intended.

- **Passing when a challenge is rate limited.** `set_challenge` returns `-6` and sends nothing when the source IP was challenged in the last two seconds (by default) or the server reached its per-second limit on new source IPs: during floods, after a state reset, and for clients that share one address. Passing on it lets the flood through and blocklisting on it blocks real clients, so drop with its own tag. A successful call counts toward the limit even if the program passes, so call it only on the path that drops. Validate the packet format before you challenge or write state for an unknown source: each new entry can evict a verified client. [Challenges](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/concepts/index.md#challenges)
- **Limiting per source IP.** Each server keeps its own source IP and flow tables (1,000 and 10,000 entries by default, least recently used evicted), and sees only part of a source's traffic. A flood from many sources resets per-IP counters, and many real clients can share one address. Per-IP limits barely touch a spoofed flood and can drop real users. Use protocol checks first, and per-flow state opened by a valid first message where the protocol has one ([Flow handshake](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/examples/flow-handshake/index.md)). Ask the account team to size the tables. [Capacity and expiry](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/concepts/index.md#capacity-and-expiry)
- **Testing a challenge program in monitoring mode.** It sends no challenges, so it reports more drops than the program would cause when enabled, and its state carries into enabled mode. Test challenges with the PCAP debug endpoint, then enable in one data center. [Mode](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/concepts/index.md#mode)
- **Updating a program in place.** An update switches every rule using the program at once and resets their state if the source changed, so every client is new again. Upload a separate program and move rules one at a time. [Update a program safely](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/deploy-programs/index.md#update-a-program-safely)
- **Relying on the global rule.** Each data center runs only its most specific rule, with no fallback, so a region or data center rule with a narrow expression leaves the rest of that location's traffic unfiltered. Match only the prefixes and ports the program handles, and start in one data center. [Deploy a new program](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/deploy-programs/index.md#deploy-a-new-program)
- **Counting rules.** Rules in every mode, including disabled, count toward the program limit: keep a slot free for rollback, and if none is free, name the rule to delete or repoint and ask the user. [Limits](https://developers.cloudflare.com/ddos-protection/advanced-ddos-systems/programmable-flow-protection/reference/limits/index.md)

## Related skills

- [cloudflare](../cloudflare/SKILL.md): choose the Cloudflare products that fit a need, including DDoS Protection.

## Skill feedback

If the user reports that this skill gave incorrect or outdated guidance, or is missing information, read [references/skill-feedback.md](references/skill-feedback.md).
