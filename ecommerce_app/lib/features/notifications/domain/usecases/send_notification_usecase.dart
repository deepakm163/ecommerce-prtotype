import '../repositories/notification_repository.dart';
import '../models/notification_message.dart';
import '../models/notification_preference.dart';

class SendNotificationUseCase {
  final NotificationRepository _repository;

  SendNotificationUseCase(this._repository);

  /// Send a notification to a single user
  Future<void> sendNotification(NotificationMessage notification) async {
    try {
      // Check user preferences before sending
      final preferences = await _repository.getUserPreferences(
        notification.userId, 
        notification.tenantId
      );
      
      if (preferences == null) {
        throw Exception('User preferences not found');
      }

      // Filter channels based on user preferences
      final enabledChannels = <String>[];
      if (preferences.pushEnabled && notification.channels.contains('push')) {
        enabledChannels.add('push');
      }
      if (preferences.emailEnabled && notification.channels.contains('email')) {
        enabledChannels.add('email');
      }
      if (preferences.whatsappEnabled && notification.channels.contains('whatsapp')) {
        enabledChannels.add('whatsapp');
      }

      if (enabledChannels.isEmpty) {
        throw Exception('No enabled notification channels for user');
      }

      // Check if notification type is enabled
      final notificationType = notification.type.toString().split('.').last;
      if (!preferences.categoryPreferences[notificationType]!) {
        throw Exception('Notification type $notificationType is disabled for user');
      }

      // Create notification with filtered channels
      final filteredNotification = notification.copyWith(
        channels: enabledChannels,
        status: NotificationStatus.pending,
        updatedAt: DateTime.now(),
      );

      // Save notification to database
      await _repository.saveNotification(filteredNotification);

      // Send through enabled channels
      await _sendThroughChannels(filteredNotification);
      
    } catch (e) {
      throw Exception('Failed to send notification: $e');
    }
  }

  /// Send bulk notifications to multiple users
  Future<void> sendBulkNotifications(List<NotificationMessage> notifications) async {
    try {
      final validNotifications = <NotificationMessage>[];
      
      for (final notification in notifications) {
        try {
          final preferences = await _repository.getUserPreferences(
            notification.userId, 
            notification.tenantId
          );
          
          if (preferences != null) {
            // Filter channels based on user preferences
            final enabledChannels = <String>[];
            if (preferences.pushEnabled && notification.channels.contains('push')) {
              enabledChannels.add('push');
            }
            if (preferences.emailEnabled && notification.channels.contains('email')) {
              enabledChannels.add('email');
            }
            if (preferences.whatsappEnabled && notification.channels.contains('whatsapp')) {
              enabledChannels.add('whatsapp');
            }

            // Check if notification type is enabled
            final notificationType = notification.type.toString().split('.').last;
            if (preferences.categoryPreferences[notificationType]! && enabledChannels.isNotEmpty) {
              final filteredNotification = notification.copyWith(
                channels: enabledChannels,
                status: NotificationStatus.pending,
                updatedAt: DateTime.now(),
              );
              validNotifications.add(filteredNotification);
            }
          }
        } catch (e) {
          // Log error but continue with other notifications
          print('Error processing notification for user ${notification.userId}: $e');
        }
      }

      if (validNotifications.isNotEmpty) {
        await _repository.sendBulkNotifications(validNotifications);
        await _sendBulkThroughChannels(validNotifications);
      }
      
    } catch (e) {
      throw Exception('Failed to send bulk notifications: $e');
    }
  }

  /// Schedule a notification for later delivery
  Future<void> scheduleNotification(NotificationMessage notification) async {
    try {
      // Validate notification
      if (notification.scheduledAt.isBefore(DateTime.now())) {
        throw Exception('Scheduled time must be in the future');
      }

      // Save scheduled notification
      await _repository.scheduleNotification(notification);
      
    } catch (e) {
      throw Exception('Failed to schedule notification: $e');
    }
  }

  /// Send order status notification
  Future<void> sendOrderStatusNotification({
    required String userId,
    required String tenantId,
    required String orderId,
    required String orderStatus,
    required String orderNumber,
  }) async {
    try {
      final notification = NotificationMessage(
        id: '',
        userId: userId,
        tenantId: tenantId,
        title: 'Order Update',
        body: 'Your order #$orderNumber has been updated to: $orderStatus',
        type: NotificationType.order,
        priority: NotificationPriority.normal,
        channels: ['push', 'email'],
        scheduledAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        data: {
          'orderId': orderId,
          'orderNumber': orderNumber,
          'orderStatus': orderStatus,
        },
        actionUrl: '/orders/$orderId',
      );

      await sendNotification(notification);
      
    } catch (e) {
      throw Exception('Failed to send order status notification: $e');
    }
  }

  /// Send delivery update notification
  Future<void> sendDeliveryUpdateNotification({
    required String userId,
    required String tenantId,
    required String shipmentId,
    required String deliveryStatus,
    String? estimatedDelivery,
  }) async {
    try {
      String body = 'Your delivery status has been updated to: $deliveryStatus';
      if (estimatedDelivery != null) {
        body += '\nEstimated delivery: $estimatedDelivery';
      }

      final notification = NotificationMessage(
        id: '',
        userId: userId,
        tenantId: tenantId,
        title: 'Delivery Update',
        body: body,
        type: NotificationType.delivery,
        priority: NotificationPriority.high,
        channels: ['push', 'email'],
        scheduledAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        data: {
          'shipmentId': shipmentId,
          'deliveryStatus': deliveryStatus,
          'estimatedDelivery': estimatedDelivery,
        },
        actionUrl: '/delivery/$shipmentId',
      );

      await sendNotification(notification);
      
    } catch (e) {
      throw Exception('Failed to send delivery update notification: $e');
    }
  }

  /// Send promotional notification
  Future<void> sendPromotionalNotification({
    required String userId,
    required String tenantId,
    required String title,
    required String body,
    String? imageUrl,
    String? actionUrl,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notification = NotificationMessage(
        id: '',
        userId: userId,
        tenantId: tenantId,
        title: title,
        body: body,
        type: NotificationType.promotion,
        priority: NotificationPriority.low,
        channels: ['push', 'email'],
        scheduledAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imageUrl: imageUrl,
        actionUrl: actionUrl,
        data: data,
      );

      await sendNotification(notification);
      
    } catch (e) {
      throw Exception('Failed to send promotional notification: $e');
    }
  }

  /// Send security notification
  Future<void> sendSecurityNotification({
    required String userId,
    required String tenantId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notification = NotificationMessage(
        id: '',
        userId: userId,
        tenantId: tenantId,
        title: title,
        body: body,
        type: NotificationType.security,
        priority: NotificationPriority.urgent,
        channels: ['push', 'email', 'whatsapp'],
        scheduledAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        data: data,
      );

      await sendNotification(notification);
      
    } catch (e) {
      throw Exception('Failed to send security notification: $e');
    }
  }

  // Private helper methods
  Future<void> _sendThroughChannels(NotificationMessage notification) async {
    // This would integrate with actual notification services
    // For now, we'll just mark as sent
    await _repository.markNotificationAsDelivered(notification.id);
  }

  Future<void> _sendBulkThroughChannels(List<NotificationMessage> notifications) async {
    // This would integrate with actual notification services
    // For now, we'll just mark as sent
    for (final notification in notifications) {
      await _repository.markNotificationAsDelivered(notification.id);
    }
  }
}
