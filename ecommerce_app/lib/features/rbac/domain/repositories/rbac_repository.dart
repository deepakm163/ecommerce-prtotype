import '../models/role.dart';
import '../models/user_role.dart';

abstract class RbacRepository {
  Future<List<Role>> getRoles(String tenantId);
  Future<void> createRole(Role role);
  Future<void> updateRole(String roleId, Map<String, dynamic> updates);
  Future<void> deleteRole(String roleId);

  Future<List<UserRole>> getUserRoles(String userId, String tenantId);
  Future<void> assignRole(String userId, String roleId, String tenantId);
  Future<void> removeRole(String assignmentId);
}
