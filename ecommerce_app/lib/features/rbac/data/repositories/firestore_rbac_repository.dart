import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/rbac_repository.dart';
import '../../domain/models/role.dart';
import '../../domain/models/user_role.dart';

class FirestoreRbacRepository implements RbacRepository {
  final FirebaseFirestore _firestore;
  FirestoreRbacRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<Role>> getRoles(String tenantId) async {
    final snap = await _firestore
        .collection('roles')
        .where('tenantId', isEqualTo: tenantId)
        .get();
    return snap.docs.map((d) => Role.fromFirestore(d)).toList();
  }

  @override
  Future<void> createRole(Role role) async {
    final doc = _firestore.collection('roles').doc();
    await doc.set(role.toFirestore());
  }

  @override
  Future<void> updateRole(String roleId, Map<String, dynamic> updates) async {
    await _firestore.collection('roles').doc(roleId).update(updates);
  }

  @override
  Future<void> deleteRole(String roleId) async {
    await _firestore.collection('roles').doc(roleId).delete();
  }

  @override
  Future<List<UserRole>> getUserRoles(String userId, String tenantId) async {
    final snap = await _firestore
        .collection('user_roles')
        .where('userId', isEqualTo: userId)
        .where('tenantId', isEqualTo: tenantId)
        .get();
    return snap.docs.map((d) => UserRole.fromFirestore(d)).toList();
  }

  @override
  Future<void> assignRole(String userId, String roleId, String tenantId) async {
    final doc = _firestore.collection('user_roles').doc();
    await doc.set({
      'userId': userId,
      'roleId': roleId,
      'tenantId': tenantId,
    });
  }

  @override
  Future<void> removeRole(String assignmentId) async {
    await _firestore.collection('user_roles').doc(assignmentId).delete();
  }
}
