import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/notification_message.dart';
import '../widgets/notification_tile.dart';
import '../widgets/notification_filter_bottom_sheet.dart';

class NotificationsListScreen extends ConsumerStatefulWidget {
  final String userId;
  final String tenantId;

  const NotificationsListScreen({
    super.key,
    required this.userId,
    required this.tenantId,
  });

  @override
  ConsumerState<NotificationsListScreen> createState() => _NotificationsListScreenState();
}

class _NotificationsListScreenState extends ConsumerState<NotificationsListScreen> {
  List<NotificationMessage> _notifications = [];
  bool _isLoading = true;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;
  
  NotificationType? _selectedType;
  NotificationStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications({bool refresh = false}) async {
    try {
      if (refresh) {
        setState(() {
          _isLoading = true;
          _lastDocument = null;
          _hasMore = true;
        });
      }

      // TODO: Get repository from provider
      // final repository = ref.read(notificationRepositoryProvider);
      // final notifications = await repository.getUserNotifications(
      //   widget.userId,
      //   widget.tenantId,
      //   limit: 20,
      //   lastDocument: _lastDocument,
      //   type: _selectedType,
      //   status: _selectedStatus,
      // );

      // Mock data for now
      await Future.delayed(const Duration(milliseconds: 500));
      final mockNotifications = _generateMockNotifications();

      setState(() {
        if (refresh) {
          _notifications = mockNotifications;
        } else {
          _notifications.addAll(mockNotifications);
        }
        _isLoading = false;
        _hasMore = mockNotifications.length >= 20;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load notifications: $e')),
        );
      }
    }
  }

  List<NotificationMessage> _generateMockNotifications() {
    final now = DateTime.now();
    return List.generate(10, (index) {
      final types = NotificationType.values;
      final statuses = NotificationStatus.values;
      
      return NotificationMessage(
        id: 'mock_$index',
        userId: widget.userId,
        tenantId: widget.tenantId,
        title: 'Mock Notification ${index + 1}',
        body: 'This is a mock notification for testing purposes. It contains sample content to demonstrate the UI.',
        type: types[index % types.length],
        priority: NotificationPriority.normal,
        status: statuses[index % statuses.length],
        channels: ['push', 'email'],
        scheduledAt: now.subtract(Duration(hours: index)),
        createdAt: now.subtract(Duration(hours: index)),
        updatedAt: now.subtract(Duration(hours: index)),
        data: {'mock': true, 'index': index},
      );
    });
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      // TODO: Get repository from provider
      // final repository = ref.read(notificationRepositoryProvider);
      // await repository.markNotificationAsRead(notificationId);

      setState(() {
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(
            status: NotificationStatus.read,
            readAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mark notification as read: $e')),
        );
      }
    }
  }

  Future<void> _deleteNotification(String notificationId) async {
    try {
      // TODO: Get repository from provider
      // final repository = ref.read(notificationRepositoryProvider);
      // await repository.deleteNotification(notificationId);

      setState(() {
        _notifications.removeWhere((n) => n.id == notificationId);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete notification: $e')),
        );
      }
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => NotificationFilterBottomSheet(
        selectedType: _selectedType,
        selectedStatus: _selectedStatus,
        onApply: (type, status) {
          setState(() {
            _selectedType = type;
            _selectedStatus = status;
          });
          _loadNotifications(refresh: true);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadNotifications(refresh: true),
          ),
        ],
      ),
      body: _isLoading && _notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: () => _loadNotifications(refresh: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: _notifications.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _notifications.length) {
                        return _buildLoadMoreButton();
                      }
                      
                      final notification = _notifications[index];
                      return NotificationTile(
                        notification: notification,
                        onTap: () => _markAsRead(notification.id),
                        onDelete: () => _deleteNotification(notification.id),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll see your notifications here when they arrive',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: ElevatedButton(
          onPressed: _hasMore ? () => _loadNotifications() : null,
          child: const Text('Load More'),
        ),
      ),
    );
  }
}
