import 'package:flutter/material.dart';
import '../../domain/models/notification_message.dart';

class NotificationFilterBottomSheet extends StatefulWidget {
  final NotificationType? selectedType;
  final NotificationStatus? selectedStatus;
  final Function(NotificationType?, NotificationStatus?) onApply;

  const NotificationFilterBottomSheet({
    super.key,
    this.selectedType,
    this.selectedStatus,
    required this.onApply,
  });

  @override
  State<NotificationFilterBottomSheet> createState() => _NotificationFilterBottomSheetState();
}

class _NotificationFilterBottomSheetState extends State<NotificationFilterBottomSheet> {
  NotificationType? _selectedType;
  NotificationStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.selectedType;
    _selectedStatus = widget.selectedStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          _buildTypeFilter(),
          _buildStatusFilter(),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Filter Notifications',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeFilter() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notification Type',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                label: 'All',
                selected: _selectedType == null,
                onTap: () => setState(() => _selectedType = null),
              ),
              ...NotificationType.values.map((type) => _buildFilterChip(
                label: _getTypeLabel(type),
                selected: _selectedType == type,
                onTap: () => setState(() => _selectedType = type),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notification Status',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                label: 'All',
                selected: _selectedStatus == null,
                onTap: () => setState(() => _selectedStatus = null),
              ),
              ...NotificationStatus.values.map((status) => _buildFilterChip(
                label: _getStatusLabel(status),
                selected: _selectedStatus == status,
                onTap: () => setState(() => _selectedStatus = status),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected 
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected 
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context).colorScheme.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _selectedType = null;
                  _selectedStatus = null;
                });
              },
              child: const Text('Clear All'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(_selectedType, _selectedStatus);
                Navigator.of(context).pop();
              },
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(NotificationType type) {
    switch (type) {
      case NotificationType.order:
        return 'Orders';
      case NotificationType.delivery:
        return 'Delivery';
      case NotificationType.promotion:
        return 'Promotions';
      case NotificationType.security:
        return 'Security';
      case NotificationType.marketing:
        return 'Marketing';
      case NotificationType.system:
        return 'System';
    }
  }

  String _getStatusLabel(NotificationStatus status) {
    switch (status) {
      case NotificationStatus.pending:
        return 'Pending';
      case NotificationStatus.sent:
        return 'Sent';
      case NotificationStatus.delivered:
        return 'Delivered';
      case NotificationStatus.failed:
        return 'Failed';
      case NotificationStatus.read:
        return 'Read';
    }
  }
}
