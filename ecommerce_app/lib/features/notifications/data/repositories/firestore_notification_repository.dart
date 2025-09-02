import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_functions/firebase_functions.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/models/notification_message.dart';
import '../../domain/models/notification_preference.dart';

class FirestoreNotificationRepository implements NotificationRepository {
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;
  final FirebaseFunctions _functions;

  FirestoreNotificationRepository({
    FirebaseFirestore? firestore,
    FirebaseMessaging? messaging,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _messaging = messaging ?? FirebaseMessaging.instance,
       _functions = functions ?? FirebaseFunctions.instance;

  // Notification Preferences
  @override
  Future<NotificationPreference?> getUserPreferences(String userId, String tenantId) async {
    try {
      final doc = await _firestore
          .collection('notification_preferences')
          .where('userId', isEqualTo: userId)
          .where('tenantId', isEqualTo: tenantId)
          .limit(1)
          .get();

      if (doc.docs.isEmpty) return null;
      return NotificationPreference.fromFirestore(doc.docs.first);
    } catch (e) {
      throw Exception('Failed to get user preferences: $e');
    }
  }

  @override
  Future<void> saveUserPreferences(NotificationPreference preferences) async {
    try {
      if (preferences.id.isEmpty) {
        // Create new document
        await _firestore
            .collection('notification_preferences')
            .add(preferences.toFirestore());
      } else {
        // Update existing document
        await _firestore
            .collection('notification_preferences')
            .doc(preferences.id)
            .set(preferences.toFirestore());
      }
    } catch (e) {
      throw Exception('Failed to save user preferences: $e');
    }
  }

  @override
  Future<void> updateUserPreferences(String userId, String tenantId, Map<String, dynamic> updates) async {
    try {
      final doc = await _firestore
          .collection('notification_preferences')
          .where('userId', isEqualTo: userId)
          .where('tenantId', isEqualTo: tenantId)
          .limit(1)
          .get();

      if (doc.docs.isEmpty) {
        throw Exception('User preferences not found');
      }

      await doc.docs.first.reference.update(updates);
    } catch (e) {
      throw Exception('Failed to update user preferences: $e');
    }
  }

  // Notification Messages
  @override
  Future<List<NotificationMessage>> getUserNotifications(
    String userId, 
    String tenantId, {
    int? limit,
    DocumentSnapshot? lastDocument,
    NotificationType? type,
    NotificationStatus? status,
  }) async {
    try {
      Query query = _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('tenantId', isEqualTo: tenantId)
          .orderBy('createdAt', descending: true);

      if (type != null) {
        query = query.where('type', isEqualTo: type.toString().split('.').last);
      }

      if (status != null) {
        query = query.where('status', isEqualTo: status.toString().split('.').last);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => NotificationMessage.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user notifications: $e');
    }
  }

  @override
  Future<NotificationMessage?> getNotificationById(String notificationId) async {
    try {
      final doc = await _firestore
          .collection('notifications')
          .doc(notificationId)
          .get();

      if (!doc.exists) return null;
      return NotificationMessage.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get notification by ID: $e');
    }
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({
        'status': 'read',
        'readAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  @override
  Future<void> markNotificationAsDelivered(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({
        'status': 'delivered',
        'sentAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to mark notification as delivered: $e');
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  // FCM Token Management
  @override
  Future<void> saveFCMToken(String userId, String tenantId, String token) async {
    try {
      await _firestore
          .collection('fcm_tokens')
          .doc('${userId}_$tenantId')
          .set({
        'userId': userId,
        'tenantId': tenantId,
        'token': token,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to save FCM token: $e');
    }
  }

  @override
  Future<void> removeFCMToken(String userId, String tenantId, String token) async {
    try {
      await _firestore
          .collection('fcm_tokens')
          .doc('${userId}_$tenantId')
          .delete();
    } catch (e) {
      throw Exception('Failed to remove FCM token: $e');
    }
  }

  @override
  Future<List<String>> getUserFCMTokens(String userId, String tenantId) async {
    try {
      final doc = await _firestore
          .collection('fcm_tokens')
          .doc('${userId}_$tenantId')
          .get();

      if (!doc.exists) return [];
      return [doc.data()?['token'] ?? ''];
    } catch (e) {
      throw Exception('Failed to get user FCM tokens: $e');
    }
  }

  // Bulk Operations
  @override
  Future<void> sendBulkNotifications(List<NotificationMessage> notifications) async {
    try {
      final batch = _firestore.batch();
      
      for (final notification in notifications) {
        final docRef = _firestore.collection('notifications').doc();
        batch.set(docRef, notification.toFirestore());
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send bulk notifications: $e');
    }
  }

  @override
  Future<void> scheduleNotification(NotificationMessage notification) async {
    try {
      await _firestore
          .collection('scheduled_notifications')
          .add(notification.toFirestore());
    } catch (e) {
      throw Exception('Failed to schedule notification: $e');
    }
  }

  @override
  Future<void> cancelScheduledNotification(String notificationId) async {
    try {
      await _firestore
          .collection('scheduled_notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      throw Exception('Failed to cancel scheduled notification: $e');
    }
  }

  // Analytics
  @override
  Future<Map<String, dynamic>> getNotificationStats(String tenantId, DateTime startDate, DateTime endDate) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('tenantId', isEqualTo: tenantId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      final notifications = snapshot.docs
          .map((doc) => NotificationMessage.fromFirestore(doc))
          .toList();

      final stats = <String, dynamic>{
        'total': notifications.length,
        'byType': <String, int>{},
        'byStatus': <String, int>{},
        'byChannel': <String, int>{},
      };

      for (final notification in notifications) {
        // Count by type
        final type = notification.type.toString().split('.').last;
        stats['byType'][type] = (stats['byType'][type] ?? 0) + 1;

        // Count by status
        final status = notification.status.toString().split('.').last;
        stats['byStatus'][status] = (stats['byStatus'][status] ?? 0) + 1;

        // Count by channel
        for (final channel in notification.channels) {
          stats['byChannel'][channel] = (stats['byChannel'][channel] ?? 0) + 1;
        }
      }

      return stats;
    } catch (e) {
      throw Exception('Failed to get notification stats: $e');
    }
  }

  @override
  Future<Map<String, int>> getDeliveryStats(String tenantId, DateTime startDate, DateTime endDate) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('tenantId', isEqualTo: tenantId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      final notifications = snapshot.docs
          .map((doc) => NotificationMessage.fromFirestore(doc))
          .toList();

      final stats = <String, int>{
        'total': notifications.length,
        'delivered': 0,
        'failed': 0,
        'pending': 0,
        'read': 0,
      };

      for (final notification in notifications) {
        final status = notification.status.toString().split('.').last;
        if (stats.containsKey(status)) {
          stats[status] = (stats[status] ?? 0) + 1;
        }
      }

      return stats;
    } catch (e) {
      throw Exception('Failed to get delivery stats: $e');
    }
  }

  // Helper method for saving notifications
  Future<void> saveNotification(NotificationMessage notification) async {
    try {
      await _firestore
          .collection('notifications')
          .add(notification.toFirestore());
    } catch (e) {
      throw Exception('Failed to save notification: $e');
    }
  }
}
