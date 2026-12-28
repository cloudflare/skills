# Containers troubleshooting

Use the current documentation to diagnose behavior instead of relying on copied timeout values, resource limits, or lifecycle recipes.

| Symptom or concern | Documentation to read |
| --- | --- |
| Startup timeout or unavailable port | [`start()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#start), [TCP port API](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#gettcpport), [readiness example](https://developers.cloudflare.com/containers/examples/status-hooks/index.md#observe-readiness-and-exit), and [first-deploy provisioning](https://developers.cloudflare.com/containers/get-started/index.md) |
| WebSocket forwarding fails | [WebSocket example](https://developers.cloudflare.com/containers/examples/websocket/index.md) and [TCP port API](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#gettcpport) |
| Background work stops on idle expiry | [Inactivity timeout](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#setinactivitytimeout) and [`monitor()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#monitor) |
| Scheduled callbacks do not run | [Durable Object alarms](https://developers.cloudflare.com/durable-objects/api/alarms/index.md) |
| Shutdown cleanup or filesystem data loss | [Container shutdown and disk lifecycle](https://developers.cloudflare.com/containers/concepts/architecture/index.md#container-shutdown) |
| Out-of-memory errors or resource exhaustion | [FAQ](https://developers.cloudflare.com/containers/faq/index.md) and [limits and instance types](https://developers.cloudflare.com/containers/platform/limits/index.md) |
| Instance count exceeded or unexpected request distribution | [Wrangler configuration](https://developers.cloudflare.com/workers/wrangler/configuration/index.md#containers) and [scaling and routing](https://developers.cloudflare.com/containers/configuration/scaling-and-routing/index.md) |
| Worker and container image versions differ after deployment | [Deployment behavior](https://developers.cloudflare.com/containers/guides/deploy/index.md) and [rollouts](https://developers.cloudflare.com/containers/configuration/rollouts/index.md) |
| Local behavior differs from deployed behavior | [Local development](https://developers.cloudflare.com/containers/guides/local-dev/index.md) |
| Logs, cold starts, or runtime availability questions | [FAQ](https://developers.cloudflare.com/containers/faq/index.md) |
