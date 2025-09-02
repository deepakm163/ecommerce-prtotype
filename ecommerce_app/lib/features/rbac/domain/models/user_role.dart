import 'package:cloud_firestore/cloud_firestore.dart';

class UserRole {
  final String id;
  final String userId;
  final String roleId;
  final String tenantId;

  UserRole({
    required this.id,
    required this.userId,
    required this.roleId,
    required this.tenantId,
  });

  factory UserRole.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserRole(
      id: doc.id,
      userId: d['userId'] ?? '',
      roleId: d['roleId'] ?? '',
      tenantId: d['tenantId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'roleId': roleId,
      'tenantId': tenantId,
    };
  }
}
