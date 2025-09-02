import '../models/notification_message.dart';
import '../models/notification_preference.dart';

abstract class NotificationRepository {
  // Notification Preferences
  Future<NotificationPreference?> getUserPreferences(String userId, String tenantId);
  Future<void> saveUserPreferences(NotificationPreference preferences);
  Future<void> updateUserPreferences(String userId, String tenantId, Map<String, dynamic> updates);
  
  // Notification Messages
  Future<List<NotificationMessage>> getUserNotifications(
    String userId, 
    String tenantId, {
    int? limit,
    DocumentSnapshot? lastDocument,
    NotificationType? type,
    NotificationStatus? status,
  });
  
  Future<NotificationMessage?> getNotificationById(String notificationId);
  Future<void> markNotificationAsRead(String notificationId);
  Future<void> markNotificationAsDelivered(String notificationId);
  Future<void> deleteNotification(String notificationId);
  
  // FCM Token Management
  Future<void> saveFCMToken(String userId, String tenantId, String token);
  Future<void> removeFCMToken(String userId, String tenantId, String token);
  Future<List<String>> getUserFCMTokens(String userId, String tenantId);
  
  // Bulk Operations
  Future<void> sendBulkNotifications(List<NotificationMessage> notifications);
  Future<void> scheduleNotification(NotificationMessage notification);
  Future<void> cancelScheduledNotification(String notificationId);
  
  // Analytics
  Future<Map<String, dynamic>> getNotificationStats(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, int>> getDeliveryStats(String tenantId, DateTime startDate, DateTime endDate);
}
