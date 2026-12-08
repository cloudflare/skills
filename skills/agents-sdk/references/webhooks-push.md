# Webhooks & Push Notifications

## Webhooks

Follow the Quick start in the
[Webhooks documentation](https://developers.cloudflare.com/agents/agent-class/communication-channels/webhooks/index.md)
to verify and route external webhooks to agent instances.

Read the raw request body once per handler, await provider-specific signature
verification, and reject missing or invalid signatures. Only then parse the same
body and use authenticated payload data to determine the target agent.

**Tips:** Deduplicate deliveries using stored event IDs. Queue slow work with
`queue()` and acknowledge accepted deliveries promptly (200/202).

## Push Notifications

Fetch https://developers.cloudflare.com/agents/agent-class/communication-channels/webhooks/push-notifications/index.md for complete documentation.

Web Push via VAPID from agents. Store subscriptions in agent state, send via `web-push`.

```bash
npm install web-push
```

```typescript
import webpush from "web-push";

export class NotifyAgent extends Agent<Env, State> {
  @callable()
  async subscribe(subscription: PushSubscription) {
    this.setState({
      ...this.state,
      subscriptions: [...this.state.subscriptions, subscription]
    });
  }

  async sendReminder(payload: { message: string }, schedule: Schedule) {
    for (const sub of this.state.subscriptions) {
      try {
        await webpush.sendNotification(sub, JSON.stringify({
          title: "Reminder",
          body: payload.message
        }), {
          vapidDetails: {
            subject: "mailto:you@example.com",
            publicKey: this.env.VAPID_PUBLIC_KEY,
            privateKey: this.env.VAPID_PRIVATE_KEY
          }
        });
      } catch (err) {
        if (err.statusCode === 404 || err.statusCode === 410) {
          // Remove expired subscription
        }
      }
    }
  }
}
```

VAPID keys: generate with `npx web-push generate-vapid-keys`, store as secrets.
