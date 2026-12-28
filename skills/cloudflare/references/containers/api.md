# Containers API

Use the [Durable Object Container API](https://developers.cloudflare.com/containers/api/durable-object-container/index.md) for methods, signatures, properties, and examples.

| Task | Documentation |
| --- | --- |
| Forward HTTP, WebSocket, or TCP traffic, or wait for a port | [TCP port API](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#gettcpport), [readiness example](https://developers.cloudflare.com/containers/examples/status-hooks/index.md#observe-readiness-and-exit), and [WebSocket example](https://developers.cloudflare.com/containers/examples/websocket/index.md) |
| Start, stop, or destroy a container | [`start()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#start), [`signal()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#signal), and [`destroy()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#destroy) |
| React to startup, exit, or errors | [`monitor()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#monitor) and [status hooks example](https://developers.cloudflare.com/containers/examples/status-hooks/index.md) |
| Inspect state, set the idle timeout, or keep background work active | [Attributes](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#attributes), [`inspect()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#inspect), and [`setInactivityTimeout()`](https://developers.cloudflare.com/containers/api/durable-object-container/index.md#setinactivitytimeout) |
| Schedule callbacks | [Durable Object alarms](https://developers.cloudflare.com/durable-objects/api/alarms/index.md) |
| Address named instances or select stateless instances | [Scaling and routing](https://developers.cloudflare.com/containers/configuration/scaling-and-routing/index.md) |
