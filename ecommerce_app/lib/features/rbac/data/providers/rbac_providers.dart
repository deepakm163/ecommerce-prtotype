import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/firestore_rbac_repository.dart';
import '../../domain/repositories/rbac_repository.dart';
import '../../domain/models/role.dart';
import '../../domain/models/user_role.dart';

final rbacRepositoryProvider = Provider<RbacRepository>((ref) {
  return FirestoreRbacRepository(firestore: FirebaseFirestore.instance);
});

final rolesProvider = FutureProvider.family<List<Role>, String>((ref, tenantId) async {
  final repo = ref.watch(rbacRepositoryProvider);
  return repo.getRoles(tenantId);
});

final userRolesProvider = FutureProvider.family<List<UserRole>, Map<String, String>>((ref, params) async {
  final repo = ref.watch(rbacRepositoryProvider);
  return repo.getUserRoles(params['userId']!, params['tenantId']!);
});

class PermissionService {
  final RbacRepository _repo;
  PermissionService(this._repo);

  Future<Set<String>> getUserPermissions(String userId, String tenantId) async {
    final assignments = await _repo.getUserRoles(userId, tenantId);
    if (assignments.isEmpty) return {};
    final roles = await _repo.getRoles(tenantId);
    final roleMap = {for (final r in roles) r.id: r};
    final perms = <String>{};
    for (final a in assignments) {
      final role = roleMap[a.roleId];
      if (role != null) perms.addAll(role.permissions);
    }
    return perms;
  }

  Future<bool> hasPermission(String userId, String tenantId, String permission) async {
    final p = await getUserPermissions(userId, tenantId);
    return p.contains(permission);
  }
}

final permissionServiceProvider = Provider<PermissionService>((ref) {
  final repo = ref.watch(rbacRepositoryProvider);
  return PermissionService(repo);
});
