import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/firestore_notification_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/usecases/manage_notification_preferences_usecase.dart';
import '../../domain/usecases/send_notification_usecase.dart';
import '../services/fcm_notification_service.dart';

// Repository providers
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return FirestoreNotificationRepository();
});

// Use case providers
final manageNotificationPreferencesUseCaseProvider = Provider<ManageNotificationPreferencesUseCase>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return ManageNotificationPreferencesUseCase(repository);
});

final sendNotificationUseCaseProvider = Provider<SendNotificationUseCase>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return SendNotificationUseCase(repository);
});

// Service providers
final fcmNotificationServiceProvider = Provider<FCMNotificationService>((ref) {
  return FCMNotificationService();
});

// State providers for notification preferences
final notificationPreferencesProvider = FutureProvider.family<NotificationPreference?, Map<String, String>>((ref, params) async {
  final useCase = ref.watch(manageNotificationPreferencesUseCaseProvider);
  final userId = params['userId']!;
  final tenantId = params['tenantId']!;
  
  return await useCase.getUserPreferences(userId, tenantId);
});

// State providers for notifications list
final notificationsListProvider = FutureProvider.family<List<NotificationMessage>, Map<String, dynamic>>((ref, params) async {
  final repository = ref.watch(notificationRepositoryProvider);
  final userId = params['userId']!;
  final tenantId = params['tenantId']!;
  final limit = params['limit'] ?? 20;
  final type = params['type'];
  final status = params['status'];
  
  return await repository.getUserNotifications(
    userId,
    tenantId,
    limit: limit,
    type: type,
    status: status,
  );
});

// State notifier for notification preferences
class NotificationPreferencesNotifier extends StateNotifier<AsyncValue<NotificationPreference?>> {
  final ManageNotificationPreferencesUseCase _useCase;
  final String _userId;
  final String _tenantId;

  NotificationPreferencesNotifier(this._useCase, this._userId, this._tenantId)
      : super(const AsyncValue.loading()) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      state = const AsyncValue.loading();
      final preferences = await _useCase.getUserPreferences(_userId, _tenantId);
      state = AsyncValue.data(preferences);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> toggleChannel(String channel, bool value) async {
    try {
      await _useCase.toggleChannel(_userId, _tenantId, channel, value);
      await _loadPreferences(); // Reload preferences
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> toggleCategory(String category, bool value) async {
    try {
      await _useCase.toggleCategory(_userId, _tenantId, category, value);
      await _loadPreferences(); // Reload preferences
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await _loadPreferences();
  }
}

final notificationPreferencesNotifierProvider = StateNotifierProvider.family<NotificationPreferencesNotifier, AsyncValue<NotificationPreference?>, Map<String, String>>((ref, params) {
  final useCase = ref.watch(manageNotificationPreferencesUseCaseProvider);
  final userId = params['userId']!;
  final tenantId = params['tenantId']!;
  
  return NotificationPreferencesNotifier(useCase, userId, tenantId);
});

// State notifier for notifications list
class NotificationsListNotifier extends StateNotifier<AsyncValue<List<NotificationMessage>>> {
  final NotificationRepository _repository;
  final String _userId;
  final String _tenantId;
  
  List<NotificationMessage> _allNotifications = [];
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;

  NotificationsListNotifier(this._repository, this._userId, this._tenantId)
      : super(const AsyncValue.loading()) {
    _loadNotifications();
  }

  Future<void> _loadNotifications({bool refresh = false}) async {
    try {
      if (refresh) {
        state = const AsyncValue.loading();
        _allNotifications = [];
        _lastDocument = null;
        _hasMore = true;
      }

      final notifications = await _repository.getUserNotifications(
        _userId,
        _tenantId,
        limit: 20,
        lastDocument: _lastDocument,
      );

      if (refresh) {
        _allNotifications = notifications;
      } else {
        _allNotifications.addAll(notifications);
      }

      _hasMore = notifications.length >= 20;
      if (notifications.isNotEmpty) {
        _lastDocument = notifications.last as DocumentSnapshot;
      }

      state = AsyncValue.data(_allNotifications);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;
    await _loadNotifications();
  }

  Future<void> refresh() async {
    await _loadNotifications(refresh: true);
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markNotificationAsRead(notificationId);
      
      // Update local state
      final index = _allNotifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _allNotifications[index] = _allNotifications[index].copyWith(
          status: NotificationStatus.read,
          readAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        state = AsyncValue.data(_allNotifications);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _repository.deleteNotification(notificationId);
      
      // Update local state
      _allNotifications.removeWhere((n) => n.id == notificationId);
      state = AsyncValue.data(_allNotifications);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final notificationsListNotifierProvider = StateNotifierProvider.family<NotificationsListNotifier, AsyncValue<List<NotificationMessage>>, Map<String, String>>((ref, params) {
  final repository = ref.watch(notificationRepositoryProvider);
  final userId = params['userId']!;
  final tenantId = params['tenantId']!;
  
  return NotificationsListNotifier(repository, userId, tenantId);
});
