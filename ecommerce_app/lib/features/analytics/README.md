# Observability & Alerts

## Services
- Firebase Analytics (events, user properties)
- Crashlytics (crash/error reporting)
- Performance Monitoring (traces, network)
- Firestore logs (custom server/client events)

## Client Integration
```dart
final analytics = ref.read(analyticsServiceProvider);
await analytics.setUserId(userId);
await analytics.logEvent('view_product', parameters: {'productId': id}, userId: userId, tenantId: tenantId);
await analytics.trace('checkout', (trace) async {
  // work...
  return true;
});
```

## Cloud Functions
- `logServerEvent`: callable to log events to `logs`
- `checkApiLatency`: every 5m computes p95 latency and emits alert if >500ms
- `checkPaymentFailures`: every 5m checks failure count and emits alert
- `onFirebaseAlerts`: ingests Firebase Alerts Pub/Sub to `logs`

## Alerting
1. Firebase Alerts → enable routing to Pub/Sub topic `firebase-alerts`
2. Create Cloud Monitoring alerting policies:
   - Crashlytics: “New crash detected” or increase in crash-free users drop
   - Performance: Alert if `request` trace p95 > 500ms for 5m
   - Custom logs: Create log-based metrics on `logs.event` values like `alert_api_latency`/`alert_payment_failures` and alert when count > 0
3. (Optional) Integrate with Slack/email via Cloud Monitoring notification channels

## Security
- Firestore rules restrict `logs` writes to authenticated users; reads restricted to admins/managers by tenant.

## CI
- Functions auto-deployed via GitHub Actions on changes under `functions/`.
