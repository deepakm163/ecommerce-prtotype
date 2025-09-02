import '../repositories/notification_repository.dart';
import '../models/notification_preference.dart';

class ManageNotificationPreferencesUseCase {
  final NotificationRepository _repository;

  ManageNotificationPreferencesUseCase(this._repository);

  /// Get user's notification preferences
  Future<NotificationPreference?> getUserPreferences(String userId, String tenantId) async {
    try {
      return await _repository.getUserPreferences(userId, tenantId);
    } catch (e) {
      throw Exception('Failed to get notification preferences: $e');
    }
  }

  /// Save or update user's notification preferences
  Future<void> saveUserPreferences(NotificationPreference preferences) async {
    try {
      await _repository.saveUserPreferences(preferences);
    } catch (e) {
      throw Exception('Failed to save notification preferences: $e');
    }
  }

  /// Update specific notification preferences
  Future<void> updateUserPreferences(
    String userId, 
    String tenantId, 
    Map<String, dynamic> updates
  ) async {
    try {
      await _repository.updateUserPreferences(userId, tenantId, updates);
    } catch (e) {
      throw Exception('Failed to update notification preferences: $e');
    }
  }

  /// Create default preferences for a new user
  Future<NotificationPreference> createDefaultPreferences(String userId, String tenantId) {
    final now = DateTime.now();
    return NotificationPreference(
      id: '', // Will be set by Firestore
      userId: userId,
      tenantId: tenantId,
      pushEnabled: true,
      emailEnabled: true,
      whatsappEnabled: false,
      categoryPreferences: {
        'orders': true,
        'delivery': true,
        'promotions': true,
        'security': true,
        'marketing': false,
      },
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Toggle a specific notification channel
  Future<void> toggleChannel(
    String userId, 
    String tenantId, 
    String channel, 
    bool enabled
  ) async {
    try {
      final updates = <String, dynamic>{};
      
      switch (channel) {
        case 'push':
          updates['pushEnabled'] = enabled;
          break;
        case 'email':
          updates['emailEnabled'] = enabled;
          break;
        case 'whatsapp':
          updates['whatsappEnabled'] = enabled;
          break;
        default:
          throw ArgumentError('Invalid channel: $channel');
      }
      
      updates['updatedAt'] = DateTime.now();
      await _repository.updateUserPreferences(userId, tenantId, updates);
    } catch (e) {
      throw Exception('Failed to toggle notification channel: $e');
    }
  }

  /// Toggle a specific category preference
  Future<void> toggleCategory(
    String userId, 
    String tenantId, 
    String category, 
    bool enabled
  ) async {
    try {
      final preferences = await _repository.getUserPreferences(userId, tenantId);
      if (preferences == null) {
        throw Exception('User preferences not found');
      }

      final updatedPreferences = preferences.copyWith(
        categoryPreferences: Map<String, bool>.from(preferences.categoryPreferences)
          ..[category] = enabled,
        updatedAt: DateTime.now(),
      );

      await _repository.saveUserPreferences(updatedPreferences);
    } catch (e) {
      throw Exception('Failed to toggle category preference: $e');
    }
  }

  /// Get enabled channels for a user
  Future<List<String>> getEnabledChannels(String userId, String tenantId) async {
    try {
      final preferences = await _repository.getUserPreferences(userId, tenantId);
      if (preferences == null) return [];

      final enabledChannels = <String>[];
      if (preferences.pushEnabled) enabledChannels.add('push');
      if (preferences.emailEnabled) enabledChannels.add('email');
      if (preferences.whatsappEnabled) enabledChannels.add('whatsapp');

      return enabledChannels;
    } catch (e) {
      throw Exception('Failed to get enabled channels: $e');
    }
  }

  /// Check if a specific notification type is enabled for a user
  Future<bool> isNotificationTypeEnabled(
    String userId, 
    String tenantId, 
    String notificationType
  ) async {
    try {
      final preferences = await _repository.getUserPreferences(userId, tenantId);
      if (preferences == null) return false;

      return preferences.categoryPreferences[notificationType] ?? false;
    } catch (e) {
      throw Exception('Failed to check notification type: $e');
    }
  }
}
