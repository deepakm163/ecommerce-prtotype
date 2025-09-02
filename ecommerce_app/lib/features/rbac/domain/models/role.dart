import 'package:cloud_firestore/cloud_firestore.dart';

class Role {
  final String id;
  final String tenantId;
  final String name; // admin, manager, staff, driver, customer
  final List<String> permissions;

  Role({
    required this.id,
    required this.tenantId,
    required this.name,
    this.permissions = const [],
  });

  factory Role.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Role(
      id: doc.id,
      tenantId: d['tenantId'] ?? '',
      name: d['name'] ?? '',
      permissions: List<String>.from(d['permissions'] ?? const []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tenantId': tenantId,
      'name': name,
      'permissions': permissions,
    };
  }
}
