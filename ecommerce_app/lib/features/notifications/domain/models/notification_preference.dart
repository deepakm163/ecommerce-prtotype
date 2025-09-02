import 'package:cloud_firestore/cloud_firestore.dart';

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

  NotificationPreference({
    required this.id,
    required this.userId,
    required this.tenantId,
    this.pushEnabled = true,
    this.emailEnabled = true,
    this.whatsappEnabled = false,
    this.categoryPreferences = const {
      'orders': true,
      'delivery': true,
      'promotions': true,
      'security': true,
      'marketing': false,
    },
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationPreference.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationPreference(
      id: doc.id,
      userId: data['userId'] ?? '',
      tenantId: data['tenantId'] ?? '',
      pushEnabled: data['pushEnabled'] ?? true,
      emailEnabled: data['emailEnabled'] ?? true,
      whatsappEnabled: data['whatsappEnabled'] ?? false,
      categoryPreferences: Map<String, bool>.from(data['categoryPreferences'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'tenantId': tenantId,
      'pushEnabled': pushEnabled,
      'emailEnabled': emailEnabled,
      'whatsappEnabled': whatsappEnabled,
      'categoryPreferences': categoryPreferences,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  NotificationPreference copyWith({
    String? id,
    String? userId,
    String? tenantId,
    bool? pushEnabled,
    bool? emailEnabled,
    bool? whatsappEnabled,
    Map<String, bool>? categoryPreferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationPreference(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      whatsappEnabled: whatsappEnabled ?? this.whatsappEnabled,
      categoryPreferences: categoryPreferences ?? this.categoryPreferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationPreference &&
        other.id == id &&
        other.userId == userId &&
        other.tenantId == tenantId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ userId.hashCode ^ tenantId.hashCode;
  }

  @override
  String toString() {
    return 'NotificationPreference(id: $id, userId: $userId, tenantId: $tenantId, pushEnabled: $pushEnabled, emailEnabled: $emailEnabled, whatsappEnabled: $whatsappEnabled)';
  }
}
