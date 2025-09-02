import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

// Callable to log server-side events into Firestore logs
export const logServerEvent = functions.https.onCall(async (data, context) => {
  const event = (data?.event as string) || 'custom_event';
  const tenantId = (data?.tenantId as string) || null;
  const payload = {
    event,
    userId: context.auth?.uid || data?.userId || null,
    tenantId,
    context: data?.context || null,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  };
  await db.collection('logs').add(payload);
  return { status: 'ok' };
});

// Scheduled check: API latency alerts (based on logs with context.latencyMs)
export const checkApiLatency = functions.pubsub.schedule('every 5 minutes').onRun(async () => {
  const now = admin.firestore.Timestamp.now();
  const fiveMinutesAgo = admin.firestore.Timestamp.fromMillis(now.toMillis() - 5 * 60 * 1000);
  const snap = await db
    .collection('logs')
    .where('event', '==', 'api_request')
    .where('timestamp', '>=', fiveMinutesAgo)
    .get();

  if (snap.empty) return null;

  const latencies: number[] = [];
  snap.forEach((doc) => {
    const ctx = (doc.data()?.context as Record<string, unknown>) || {};
    const ms = (ctx['latencyMs'] as number) || 0;
    if (ms > 0) latencies.push(ms);
  });
  if (latencies.length === 0) return null;

  latencies.sort((a, b) => a - b);
  const p95 = latencies[Math.floor(latencies.length * 0.95) - 1] || latencies[latencies.length - 1];
  if (p95 > 500) {
    await db.collection('logs').add({
      event: 'alert_api_latency',
      context: { p95, count: latencies.length },
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });
    functions.logger.warn(`API latency p95=${p95}ms over last 5m`);
  }
  return null;
});

// Scheduled check: Payment failure spike (based on logs with event=payment_failure)
export const checkPaymentFailures = functions.pubsub.schedule('every 5 minutes').onRun(async () => {
  const now = admin.firestore.Timestamp.now();
  const fiveMinutesAgo = admin.firestore.Timestamp.fromMillis(now.toMillis() - 5 * 60 * 1000);
  const snap = await db
    .collection('logs')
    .where('event', '==', 'payment_failure')
    .where('timestamp', '>=', fiveMinutesAgo)
    .get();
  const failures = snap.size;
  const threshold = 5; // tweak per traffic
  if (failures >= threshold) {
    await db.collection('logs').add({
      event: 'alert_payment_failures',
      context: { failures, windowMinutes: 5 },
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });
    functions.logger.warn(`Payment failures detected: ${failures} in last 5m`);
  }
  return null;
});

// Firebase Alerts Pub/Sub (enable alerts routing to Pub/Sub in console)
// Topic typically looks like: projects/{projectId}/topics/firebase-alerts
export const onFirebaseAlerts = functions.pubsub.topic('firebase-alerts').onPublish(async (message) => {
  const alert = message.json || {};
  await db.collection('logs').add({
    event: 'firebase_alert',
    context: alert,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });
  functions.logger.warn('Firebase Alert received', alert);
  return null;
});
