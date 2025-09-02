import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics;
  final FirebaseCrashlytics _crashlytics;
  final FirebasePerformance _performance;
  final FirebaseFirestore _firestore;

  AnalyticsService({
    FirebaseAnalytics? analytics,
    FirebaseCrashlytics? crashlytics,
    FirebasePerformance? performance,
    FirebaseFirestore? firestore,
  })  : _analytics = analytics ?? FirebaseAnalytics.instance,
        _crashlytics = crashlytics ?? FirebaseCrashlytics.instance,
        _performance = performance ?? FirebasePerformance.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> logEvent(String name, {Map<String, Object?>? parameters, String? userId, String? tenantId, Map<String, dynamic>? context}) async {
    await _analytics.logEvent(name: name, parameters: parameters);
    await _firestore.collection('logs').add({
      'event': name,
      'userId': userId,
      'tenantId': tenantId,
      'context': context,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setUserId(String? userId) async {
    await _analytics.setUserId(id: userId);
    if (userId != null) {
      await _crashlytics.setUserIdentifier(userId);
    }
  }

  Future<T> trace<T>(String name, Future<T> Function(Trace trace) action) async {
    final trace = _performance.newTrace(name);
    await trace.start();
    try {
      final result = await action(trace);
      return result;
    } finally {
      await trace.stop();
    }
  }

  Future<void> recordError(dynamic exception, StackTrace stack, {Map<String, dynamic>? context}) async {
    await _crashlytics.recordError(exception, stack, information: context?.entries.map((e) => '${e.key}:${e.value}').toList());
    await _firestore.collection('logs').add({
      'event': 'error',
      'context': context,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
