import 'package:cloud_firestore/cloud_firestore.dart';

enum AdminRole { admin, manager, support }

class AdminUser {
  final String id;
  final String userId;
  final String tenantId;
  final AdminRole role;
  final List<String> permissions;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  AdminUser({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.role,
    this.permissions = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  factory AdminUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminUser(
      id: doc.id,
      userId: data['userId'] ?? '',
      tenantId: data['tenantId'] ?? '',
      role: AdminRole.values.firstWhere(
        (e) => e.toString().split('.').last == data['role'],
        orElse: () => AdminRole.support,
      ),
      permissions: List<String>.from(data['permissions'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'tenantId': tenantId,
      'role': role.toString().split('.').last,
      'permissions': permissions,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  AdminUser copyWith({
    String? id,
    String? userId,
    String? tenantId,
    AdminRole? role,
    List<String>? permissions,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return AdminUser(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  bool hasPermission(String permission) {
    return permissions.contains(permission) || role == AdminRole.admin;
  }

  bool canManageUsers() => hasPermission('manage_users');
  bool canManageProducts() => hasPermission('manage_products');
  bool canManageOrders() => hasPermission('manage_orders');
  bool canManageShipments() => hasPermission('manage_shipments');
  bool canManageThemes() => hasPermission('manage_themes');
  bool canViewAnalytics() => hasPermission('view_analytics');

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdminUser &&
        other.id == id &&
        other.userId == userId &&
        other.tenantId == tenantId;
  }

  @override
  int get hashCode => id.hashCode ^ userId.hashCode ^ tenantId.hashCode;

  @override
  String toString() {
    return 'AdminUser(id: $id, userId: $userId, tenantId: $tenantId, role: $role)';
  }
}
