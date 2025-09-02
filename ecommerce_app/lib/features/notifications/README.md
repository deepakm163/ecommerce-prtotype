# Notifications Feature

This feature provides a comprehensive notification system for the ecommerce application, supporting multiple channels and notification types.

## Features

### 🚀 **Multi-Channel Support**
- **Push Notifications**: Firebase Cloud Messaging (FCM)
- **Email Notifications**: SendGrid/Postmark via Cloud Functions
- **WhatsApp Notifications**: Twilio API via Cloud Functions (opt-in only)

### 📱 **Notification Types**
- **Orders**: Order status updates, confirmations, shipping info
- **Delivery**: Real-time delivery tracking, driver updates
- **Promotions**: Special offers, discounts, deals
- **Security**: Account security alerts, login notifications
- **Marketing**: Newsletters, promotional content
- **System**: App updates, maintenance notifications

### ⚙️ **User Preferences**
- Channel-specific toggles (push, email, WhatsApp)
- Category-based preferences
- Granular control over notification types
- Opt-in/opt-out for marketing communications

### 📊 **Analytics & Tracking**
- Delivery status tracking
- Read/unread status
- Notification performance metrics
- User engagement analytics

## Architecture

### **Domain Layer**
```
domain/
├── models/
│   ├── notification_preference.dart
│   └── notification_message.dart
├── repositories/
│   └── notification_repository.dart
└── usecases/
    ├── manage_notification_preferences_usecase.dart
    └── send_notification_usecase.dart
```

### **Data Layer**
```
data/
├── repositories/
│   └── firestore_notification_repository.dart
├── services/
│   └── fcm_notification_service.dart
└── providers/
    └── notification_providers.dart
```

### **Presentation Layer**
```
presentation/
├── screens/
│   ├── notification_preferences_screen.dart
│   └── notifications_list_screen.dart
└── widgets/
    ├── notification_tile.dart
    ├── preference_switch_tile.dart
    ├── category_preference_tile.dart
    └── notification_filter_bottom_sheet.dart
```

## Setup & Configuration

### **1. Firebase Configuration**

#### **Firestore Collections**
- `notification_preferences`: User notification settings
- `notifications`: Sent notification history
- `scheduled_notifications`: Future notifications
- `fcm_tokens`: User FCM tokens for push notifications

#### **Security Rules**
```javascript
// Notification preferences
match /notification_preferences/{prefId} {
  allow read: if isAuthenticated() && 
              (request.auth.uid == resource.data.userId || 
               isAdmin(resource.data.tenantId));
  allow create, update: if isAuthenticated() && 
                       request.auth.uid == request.resource.data.userId;
  allow delete: if isAdmin(resource.data.tenantId);
}
```

### **2. Cloud Functions**

#### **Required Dependencies**
```json
{
  "dependencies": {
    "nodemailer": "^6.9.0",
    "twilio": "^4.0.0"
  }
}
```

#### **Environment Configuration**
```bash
# Email (SendGrid/Postmark)
firebase functions:config:set email.user="your-email@domain.com"
firebase functions:config:set email.password="your-password"
firebase functions:config:set email.from="noreply@yourapp.com"

# Twilio (WhatsApp)
firebase functions:config:set twilio.account_sid="your-account-sid"
firebase functions:config:set twilio.auth_token="your-auth-token"
firebase functions:config:set twilio.whatsapp_number="+1234567890"
```

### **3. Flutter Dependencies**

Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_messaging: ^15.1.3
  flutter_local_notifications: ^18.0.1
  flutter_riverpod: ^2.6.1
```

## Usage

### **1. Initialize FCM Service**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Initialize FCM service
  final fcmService = FCMNotificationService();
  await fcmService.initialize();
  
  runApp(MyApp());
}
```

### **2. Manage User Preferences**
```dart
class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends ConsumerState<NotificationPreferencesScreen> {
  @override
  Widget build(BuildContext context) {
    final preferencesNotifier = ref.watch(notificationPreferencesNotifierProvider({
      'userId': 'user123',
      'tenantId': 'tenant456',
    }));

    return preferencesNotifier.when(
      data: (preferences) => _buildPreferencesUI(preferences),
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```

### **3. Send Notifications**
```dart
class NotificationService {
  final SendNotificationUseCase _useCase;
  
  // Send order status notification
  Future<void> notifyOrderUpdate({
    required String userId,
    required String tenantId,
    required String orderId,
    required String orderStatus,
  }) async {
    await _useCase.sendOrderStatusNotification(
      userId: userId,
      tenantId: tenantId,
      orderId: orderId,
      orderStatus: orderStatus,
    );
  }
  
  // Send promotional notification
  Future<void> sendPromoNotification({
    required String userId,
    required String tenantId,
    required String title,
    required String body,
  }) async {
    await _useCase.sendPromotionalNotification(
      userId: userId,
      tenantId: tenantId,
      title: title,
      body: body,
    );
  }
}
```

### **4. Display Notifications List**
```dart
class NotificationsListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<NotificationsListScreen> createState() => _NotificationsListScreenState();
}

class _NotificationsListScreenState extends ConsumerState<NotificationsListScreen> {
  @override
  Widget build(BuildContext context) {
    final notificationsNotifier = ref.watch(notificationsListNotifierProvider({
      'userId': 'user123',
      'tenantId': 'tenant456',
    }));

    return notificationsNotifier.when(
      data: (notifications) => ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) => NotificationTile(
          notification: notifications[index],
          onTap: () => _markAsRead(notifications[index].id),
          onDelete: () => _deleteNotification(notifications[index].id),
        ),
      ),
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```

## API Reference

### **Notification Types**

#### **NotificationType**
```dart
enum NotificationType {
  order,      // Order-related notifications
  delivery,   // Delivery and shipping updates
  promotion,  // Promotional offers and deals
  security,   // Security alerts and account updates
  marketing,  // Marketing communications
  system,     // System notifications
}
```

#### **NotificationPriority**
```dart
enum NotificationPriority {
  low,        // Low priority notifications
  normal,     // Standard priority
  high,       // High priority notifications
  urgent,     // Critical notifications
}
```

#### **NotificationStatus**
```dart
enum NotificationStatus {
  pending,    // Notification is scheduled
  sent,       // Notification has been sent
  delivered,  // Notification delivered to device
  failed,     // Notification failed to send
  read,       // User has read the notification
}
```

### **Models**

#### **NotificationPreference**
```dart
class NotificationPreference {
  final String id;
  final String userId;
  final String tenantId;
  final bool pushEnabled;
  final bool emailEnabled;
  final bool whatsappEnabled;
  final Map<String, bool> categoryPreferences;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

#### **NotificationMessage**
```dart
class NotificationMessage {
  final String id;
  final String userId;
  final String tenantId;
  final String title;
  final String body;
  final NotificationType type;
  final NotificationPriority priority;
  final NotificationStatus status;
  final Map<String, dynamic>? data;
  final String? imageUrl;
  final String? actionUrl;
  final List<String> channels;
  final DateTime scheduledAt;
  final DateTime? sentAt;
  final DateTime? readAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

## Best Practices

### **1. User Experience**
- Always respect user preferences
- Provide clear opt-in/opt-out options
- Use appropriate notification priorities
- Include actionable content when possible

### **2. Performance**
- Batch notifications when possible
- Use pagination for large notification lists
- Implement proper error handling
- Cache user preferences locally

### **3. Security**
- Validate user permissions before sending
- Sanitize notification content
- Implement rate limiting for bulk notifications
- Secure API keys and configuration

### **4. Testing**
- Test all notification channels
- Verify user preference handling
- Test notification delivery in different app states
- Validate error scenarios

## Troubleshooting

### **Common Issues**

#### **Push Notifications Not Working**
1. Check FCM token generation
2. Verify Firebase configuration
3. Ensure proper permissions on device
4. Check notification channel setup

#### **Email Notifications Failing**
1. Verify email service credentials
2. Check user email preferences
3. Validate email templates
4. Monitor Cloud Functions logs

#### **WhatsApp Notifications Issues**
1. Verify Twilio configuration
2. Check user opt-in status
3. Validate phone number format
4. Monitor API rate limits

### **Debug Mode**
Enable debug logging in development:
```dart
// In FCM service
void _handleForegroundMessage(RemoteMessage message) {
  print('Received foreground message: ${message.messageId}');
  print('Message data: ${message.data}');
  // ... rest of implementation
}
```

## Future Enhancements

### **Planned Features**
- Rich media notifications (images, videos)
- Notification templates and personalization
- Advanced scheduling options
- A/B testing for notification content
- User engagement analytics dashboard
- Cross-platform notification sync

### **Integration Opportunities**
- Marketing automation platforms
- Customer support systems
- Analytics and reporting tools
- Third-party messaging services

## Support

For technical support or questions about the notifications feature:
- Check the Firebase documentation
- Review Cloud Functions logs
- Consult the Flutter documentation
- Contact the development team

---

**Last Updated**: December 2024  
**Version**: 1.0.0  
**Compatibility**: Flutter 3.8+, Firebase 10+
