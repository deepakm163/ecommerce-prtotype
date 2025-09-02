import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/notification_preference.dart';
import '../../domain/usecases/manage_notification_preferences_usecase.dart';
import '../widgets/preference_switch_tile.dart';
import '../widgets/category_preference_tile.dart';

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  final String userId;
  final String tenantId;

  const NotificationPreferencesScreen({
    super.key,
    required this.userId,
    required this.tenantId,
  });

  @override
  ConsumerState<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends ConsumerState<NotificationPreferencesScreen> {
  NotificationPreference? _preferences;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      setState(() => _isLoading = true);
      
      // TODO: Get use case from provider
      // final useCase = ref.read(manageNotificationPreferencesUseCaseProvider);
      // _preferences = await useCase.getUserPreferences(widget.userId, widget.tenantId);
      
      if (_preferences == null) {
        // Create default preferences
        // _preferences = await useCase.createDefaultPreferences(widget.userId, widget.tenantId);
        // await useCase.saveUserPreferences(_preferences!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load preferences: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleChannel(String channel, bool value) async {
    if (_preferences == null) return;

    try {
      setState(() => _isSaving = true);
      
      // TODO: Get use case from provider
      // final useCase = ref.read(manageNotificationPreferencesUseCaseProvider);
      // await useCase.toggleChannel(widget.userId, widget.tenantId, channel, value);
      
      setState(() {
        switch (channel) {
          case 'push':
            _preferences = _preferences!.copyWith(pushEnabled: value);
            break;
          case 'email':
            _preferences = _preferences!.copyWith(emailEnabled: value);
            break;
          case 'whatsapp':
            _preferences = _preferences!.copyWith(whatsappEnabled: value);
            break;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${channel.toUpperCase()} notifications ${value ? 'enabled' : 'disabled'}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update ${channel} preference: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _toggleCategory(String category, bool value) async {
    if (_preferences == null) return;

    try {
      setState(() => _isSaving = true);
      
      // TODO: Get use case from provider
      // final useCase = ref.read(manageNotificationPreferencesUseCaseProvider);
      // await useCase.toggleCategory(widget.userId, widget.tenantId, category, value);
      
      final updatedPreferences = Map<String, bool>.from(_preferences!.categoryPreferences)
        ..[category] = value;
      
      setState(() {
        _preferences = _preferences!.copyWith(
          categoryPreferences: updatedPreferences,
        );
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${category.toUpperCase()} notifications ${value ? 'enabled' : 'disabled'}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update ${category} preference: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _preferences == null
              ? const Center(child: Text('Failed to load preferences'))
              : RefreshIndicator(
                  onRefresh: _loadPreferences,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildChannelsSection(),
                        const SizedBox(height: 24),
                        _buildCategoriesSection(),
                        const SizedBox(height: 24),
                        _buildInfoSection(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildChannelsSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Notification Channels',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          PreferenceSwitchTile(
            title: 'Push Notifications',
            subtitle: 'Receive notifications on your device',
            icon: Icons.notifications,
            value: _preferences!.pushEnabled,
            onChanged: (value) => _toggleChannel('push', value),
          ),
          PreferenceSwitchTile(
            title: 'Email Notifications',
            subtitle: 'Receive notifications via email',
            icon: Icons.email,
            value: _preferences!.emailEnabled,
            onChanged: (value) => _toggleChannel('email', value),
          ),
          PreferenceSwitchTile(
            title: 'WhatsApp Notifications',
            subtitle: 'Receive notifications via WhatsApp (opt-in only)',
            icon: Icons.chat,
            value: _preferences!.whatsappEnabled,
            onChanged: (value) => _toggleChannel('whatsapp', value),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Notification Categories',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          CategoryPreferenceTile(
            title: 'Orders',
            subtitle: 'Updates about your orders and purchases',
            icon: Icons.shopping_bag,
            value: _preferences!.categoryPreferences['orders'] ?? false,
            onChanged: (value) => _toggleCategory('orders', value),
          ),
          CategoryPreferenceTile(
            title: 'Delivery',
            subtitle: 'Updates about your deliveries and shipping',
            icon: Icons.local_shipping,
            value: _preferences!.categoryPreferences['delivery'] ?? false,
            onChanged: (value) => _toggleCategory('delivery', value),
          ),
          CategoryPreferenceTile(
            title: 'Promotions',
            subtitle: 'Special offers, discounts, and deals',
            icon: Icons.local_offer,
            value: _preferences!.categoryPreferences['promotions'] ?? false,
            onChanged: (value) => _toggleCategory('promotions', value),
          ),
          CategoryPreferenceTile(
            title: 'Security',
            subtitle: 'Important security alerts and account updates',
            icon: Icons.security,
            value: _preferences!.categoryPreferences['security'] ?? false,
            onChanged: (value) => _toggleCategory('security', value),
          ),
          CategoryPreferenceTile(
            title: 'Marketing',
            subtitle: 'Newsletters and marketing communications',
            icon: Icons.campaign,
            value: _preferences!.categoryPreferences['marketing'] ?? false,
            onChanged: (value) => _toggleCategory('marketing', value),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About Notifications',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '• Push notifications are sent directly to your device\n'
              '• Email notifications are sent to your registered email address\n'
              '• WhatsApp notifications require explicit opt-in and are only used for critical updates\n'
              '• You can change these preferences at any time\n'
              '• Some notifications (like security alerts) cannot be disabled',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
