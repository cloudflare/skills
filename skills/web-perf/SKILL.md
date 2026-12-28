---
name: web-perf
description: Audit, diagnose, or optimize website loading and interaction performance, Core Web Vitals, and Lighthouse performance scores.
---

# Web Performance Audit

Your knowledge of web performance metrics, thresholds, and tooling APIs may be outdated. **Prefer retrieval over pre-training** when citing specific numbers or recommendations.

## Retrieval Sources

| Source | How to retrieve | Use for |
|--------|----------------|---------|
| web.dev | `https://web.dev/articles/vitals` | Core Web Vitals thresholds, definitions |
| Chrome DevTools docs | `https://developer.chrome.com/docs/devtools/performance` | Tooling APIs, trace analysis |
| Lighthouse scoring | `https://developer.chrome.com/docs/lighthouse/performance/performance-scoring` | Score weights, metric thresholds |

## FIRST: Verify MCP Tools Available

Discover available browser and performance tools before starting. Use the capabilities available for the requested audit. If trace tools are unavailable, continue any useful source or network analysis and state which measurements could not be collected.

If the user wants Chrome DevTools MCP setup, consult its [installation guide](https://github.com/ChromeDevTools/chrome-devtools-mcp#quick-start) and use the latest package version. Only change MCP configuration when setup is within the user's authorized scope; otherwise ask first. For clients using `command` and `args`, an example server entry is:

```json
"chrome-devtools": {
  "command": "npx",
  "args": ["-y", "chrome-devtools-mcp@latest"]
}
```

To run the browser on Cloudflare instead of locally, see [Browser Run with MCP clients](https://developers.cloudflare.com/browser-run/cdp/mcp-clients/index.md).

## Key Guidelines

- **Be assertive**: Verify claims by checking network requests, DOM, or codebase—then state findings definitively.
- **Verify before recommending**: Confirm something is unused before suggesting removal.
- **Quantify impact**: Use estimated savings from insights. Don't prioritize changes with 0ms impact.
- **Skip non-issues**: If render-blocking resources have 0ms estimated impact, note but don't recommend action.
- **Be specific**: Say "compress hero.png (450KB) to WebP" not "optimize images".
- **Prioritize ruthlessly**: A site with 200ms LCP and 0 CLS is already excellent—say so.

## Quick Reference

Page tools require a `pageId`. Get `<pageId>` from `list_pages`.

| Task | Tool Call |
|------|-----------|
| Load page | `navigate_page(pageId: <pageId>, url: "...")` |
| Start trace | `performance_start_trace(pageId: <pageId>, autoStop: true, reload: true, ignoreCache: true)` |
| Analyze insight | `performance_analyze_insight(pageId: <pageId>, insightSetId: "...", insightName: "...")` |
| List requests | `list_network_requests(pageId: <pageId>, resourceTypes: ["script", "stylesheet", ...])` |
| Request details | `get_network_request(pageId: <pageId>, reqid: <reqid>)` |
| A11y audit | `lighthouse_audit(pageId: <pageId>, mode: "snapshot")` |

## Workflow

Copy this checklist to track progress:

```
Audit Progress:
- [ ] Phase 1: Performance trace (navigate + record)
- [ ] Phase 2: Core Web Vitals analysis (includes CLS culprits)
- [ ] Phase 3: Network analysis
- [ ] Phase 4: Accessibility check
- [ ] Phase 5: Codebase analysis (skip if third-party site)
- [ ] Phase 6: Interaction trace (INP)
```

### Phase 1: Performance Trace

Performance traces may send the page URL to Google's CrUX API. Before tracing a private or internal URL, confirm the MCP server runs with `--no-performance-crux`. If it does not, or you cannot tell, ask the user before tracing.

1. Navigate to the target URL:
   ```
   navigate_page(pageId: <pageId>, url: "<target-url>")
   ```

2. Optional, to test a slower device, since a trace is unthrottled by default. Set network, CPU and screen size in one call, because each `emulate` call replaces the last. Call it with only `pageId` to reset:
   ```
   emulate(pageId: <pageId>, cpuThrottlingRate: 4, networkConditions: "Slow 4G", viewport: "390x844x3,mobile,touch")
   ```

3. Start a performance trace with reload to capture cold-load metrics. `ignoreCache: true` skips the HTTP cache but not a service worker's own cache, so say so if the site has one:
   ```
   performance_start_trace(pageId: <pageId>, autoStop: true, reload: true, ignoreCache: true)
   ```
   With throttling on, `autoStop: true` can end the trace before the main content appears and report a falsely low LCP. Use `autoStop: false` instead, and stop only once the page has finished loading and the main content is visible:
   ```
   performance_start_trace(pageId: <pageId>, reload: true, autoStop: false, ignoreCache: true)
   performance_stop_trace(pageId: <pageId>)
   ```

4. Wait for trace completion, then retrieve results. Report any throttling with them. Only the latest trace can be analyzed, so finish Phase 2 before recording another.

**Troubleshooting:**
- If trace returns empty or fails, verify the page loaded correctly with `navigate_page` first
- If insight names don't match, inspect the trace response to list available insights

### Phase 2: Core Web Vitals Analysis

Use `performance_analyze_insight` to extract key metrics.

**Note:** Insight names may vary across Chrome DevTools versions. If an insight name doesn't work, check the `insightSetId` from the trace response to discover available insights.

Common insight names:

| Metric | Insight Name | What to Look For |
|--------|--------------|------------------|
| LCP | `LCPBreakdown` | Time to largest contentful paint; breakdown of TTFB, resource load, render delay |
| CLS | `CLSCulprits` | Elements causing layout shifts (images without dimensions, injected content, font swaps) |
| Render Blocking | `RenderBlocking` | CSS/JS blocking first paint |
| Document Latency | `DocumentLatency` | Server response time issues |
| Network Dependencies | `NetworkDependencyTree` | Request chains delaying critical resources |

Example:
```
performance_analyze_insight(pageId: <pageId>, insightSetId: "<id-from-trace>", insightName: "LCPBreakdown")
```

**Key thresholds (good/needs-improvement/poor):**
- TTFB: < 800ms / < 1.8s / > 1.8s
- FCP: < 1.8s / < 3s / > 3s
- LCP: < 2.5s / < 4s / > 4s
- INP: < 200ms / < 500ms / > 500ms
- TBT: < 200ms / < 600ms / > 600ms
- CLS: < 0.1 / < 0.25 / > 0.25
- Speed Index: < 3.4s / < 5.8s / > 5.8s

**Real-user data:** a trace is a lab measurement. If the site uses Cloudflare Web Analytics, compare it with the [Core Web Vitals](https://developers.cloudflare.com/web-analytics/data-metrics/core-web-vitals/index.md) from real visits, which break LCP and INP into sub-parts.

### Phase 3: Network Analysis

List all network requests to identify optimization opportunities:
```
list_network_requests(pageId: <pageId>, resourceTypes: ["script", "stylesheet", "document", "font", "image"])
```

**Look for:**

1. **Render-blocking resources**: JS/CSS in `<head>` without `async`/`defer`/`media` attributes
2. **Network chains**: Resources discovered late because they depend on other resources loading first (e.g., CSS imports, JS-loaded fonts)
3. **Missing preloads**: Critical resources (fonts, hero images, key scripts) not preloaded
4. **Caching issues**: Missing or weak `Cache-Control`, `ETag`, or `Last-Modified` headers
5. **Large payloads**: Uncompressed or oversized JS/CSS bundles
6. **Unused preconnects**: If flagged, verify by checking if ANY requests went to that origin. If zero requests, it's definitively unused—recommend removal. If requests exist but loaded late, the preconnect may still be valuable.

For detailed request info:
```
get_network_request(pageId: <pageId>, reqid: <reqid>)
```

### Phase 4: Accessibility Check

Run an automated audit:
```
lighthouse_audit(pageId: <pageId>, mode: "snapshot")
```

It covers checks such as color contrast and missing names and labels. Snapshot mode audits the page as currently rendered, so to audit a mobile layout, set the viewport with `emulate` first and pass `device: "mobile"`. Long element lists are cut off, so read the saved report for the rest. If the tool is unavailable, use `take_snapshot(pageId: <pageId>, verbose: true)` for names and structure only.

A clean result does not prove the page is accessible, so also check:

- **Duplicate IDs**, which the audit may not report: `evaluate_script` with `() => [...document.querySelectorAll('[id]')].map(e => e.id).filter((id, i, all) => all.indexOf(id) !== i)`
- **Keyboard traps:** `press_key` with `Tab` and `Shift+Tab`, then `take_snapshot` to confirm focus can leave each component in both directions. A modal dialog should keep focus inside, so check instead that the keyboard can close it and focus returns to the page
- **Visible focus:** `take_screenshot` after a key press

For deeper testing, see the [a11y-debugging skill](https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/skills/a11y-debugging/SKILL.md).

## Phase 5: Codebase Analysis

**Skip if auditing a third-party site without codebase access.**

Analyze the codebase to understand where improvements can be made.

### Detect Framework & Bundler

Search for configuration files to identify the stack:

| Tool | Config Files |
|------|--------------|
| Webpack | `webpack.config.js`, `webpack.*.js` |
| Vite | `vite.config.js`, `vite.config.ts` |
| Rollup | `rollup.config.js`, `rollup.config.mjs` |
| esbuild | `esbuild.config.js`, build scripts with `esbuild` |
| Parcel | `.parcelrc`, `package.json` (parcel field) |
| Next.js | `next.config.js`, `next.config.mjs` |
| Nuxt | `nuxt.config.js`, `nuxt.config.ts` |
| SvelteKit | `svelte.config.js` |
| Astro | `astro.config.mjs` |

Also check `package.json` for framework dependencies and build scripts.

### Tree-Shaking & Dead Code

- **Webpack**: Check for `mode: 'production'`, `sideEffects` in package.json, `usedExports` optimization
- **Vite/Rollup**: Tree-shaking enabled by default; check for `treeshake` options
- **Look for**: Barrel files (`index.js` re-exports), large utility libraries imported wholesale (lodash, moment)

### Unused JS/CSS

- Check for CSS-in-JS vs. static CSS extraction
- Look for PurgeCSS/UnCSS configuration (Tailwind's `content` config)
- Identify dynamic imports vs. eager loading

### Polyfills

- Check for `@babel/preset-env` targets and `useBuiltIns` setting
- Look for `core-js` imports (often oversized)
- Check `browserslist` config for overly broad targeting

### Compression & Minification

- Check for `terser`, `esbuild`, or `swc` minification
- Look for gzip/brotli compression in build output or server config
- Check for source maps in production builds (should be external or disabled)

## Phase 6: Interaction Trace (INP)

A load trace does not measure INP. A lab trace gives the latency of the interaction you chose, not the page's INP across real visits, so report it that way. Do this last, since a click can navigate away from the page. Choose an interaction that is safe to run, since a click can submit a form or change data. If it could, or you cannot tell, ask the user before clicking:
```
performance_start_trace(pageId: <pageId>, reload: false, autoStop: false)
click(pageId: <pageId>, uid: "<uid-from-take_snapshot>")
performance_stop_trace(pageId: <pageId>)
performance_analyze_insight(pageId: <pageId>, insightSetId: "<id-from-trace>", insightName: "INPBreakdown")
```

## Output Format

Present findings as:

1. **Core Web Vitals Summary** - Table with metric, value, and rating (good/needs-improvement/poor)
2. **Top Issues** - Prioritized list of problems with estimated impact (high/medium/low)
3. **Recommendations** - Specific, actionable fixes with code snippets or config changes
4. **Codebase Findings** - Framework/bundler detected, optimization opportunities (omit if no codebase access)
5. **Accessibility** - Failing audits with the affected elements, and the manual check results
6. **Not Measured** - Anything skipped or unavailable, and why

## Skill feedback

If the user reports that this skill gave incorrect or outdated guidance, or is missing information, read [references/skill-feedback.md](references/skill-feedback.md).
