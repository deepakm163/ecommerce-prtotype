import '../models/admin_user.dart';
import '../models/admin_dashboard_stats.dart';

abstract class AdminRepository {
  // Admin User Management
  Future<AdminUser?> getAdminUser(String userId, String tenantId);
  Future<List<AdminUser>> getAdminUsers(String tenantId);
  Future<void> createAdminUser(AdminUser adminUser);
  Future<void> updateAdminUser(AdminUser adminUser);
  Future<void> deleteAdminUser(String adminUserId);
  Future<void> updateAdminUserRole(String adminUserId, String role);
  Future<void> updateAdminUserPermissions(String adminUserId, List<String> permissions);

  // Dashboard Statistics
  Future<AdminDashboardStats> getDashboardStats(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, dynamic>> getRevenueStats(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, dynamic>> getOrderStats(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, dynamic>> getProductStats(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, dynamic>> getCustomerStats(String tenantId, DateTime startDate, DateTime endDate);

  // Product Management
  Future<List<Map<String, dynamic>>> getProducts(String tenantId, {int? limit, DocumentSnapshot? lastDocument, String? searchQuery, String? categoryId, bool? isActive});
  Future<Map<String, dynamic>?> getProduct(String productId, String tenantId);
  Future<void> createProduct(Map<String, dynamic> productData, String tenantId);
  Future<void> updateProduct(String productId, Map<String, dynamic> productData, String tenantId);
  Future<void> deleteProduct(String productId, String tenantId);
  Future<void> toggleProductStatus(String productId, String tenantId, bool isActive);
  Future<void> updateProductInventory(String productId, String tenantId, int quantity);

  // Order Management
  Future<List<Map<String, dynamic>>> getOrders(String tenantId, {int? limit, DocumentSnapshot? lastDocument, String? status, String? customerId, DateTime? startDate, DateTime? endDate});
  Future<Map<String, dynamic>?> getOrder(String orderId, String tenantId);
  Future<void> updateOrderStatus(String orderId, String tenantId, String status);
  Future<void> updateOrderPaymentStatus(String orderId, String tenantId, String paymentStatus);
  Future<void> addOrderNote(String orderId, String tenantId, String note);
  Future<void> cancelOrder(String orderId, String tenantId, String reason);
  Future<void> refundOrder(String orderId, String tenantId, double amount, String reason);

  // Shipment Management
  Future<List<Map<String, dynamic>>> getShipments(String tenantId, {int? limit, DocumentSnapshot? lastDocument, String? status, String? orderId});
  Future<Map<String, dynamic>?> getShipment(String shipmentId, String tenantId);
  Future<void> createShipment(Map<String, dynamic> shipmentData, String tenantId);
  Future<void> updateShipmentStatus(String shipmentId, String tenantId, String status);
  Future<void> updateShipmentTracking(String shipmentId, String tenantId, String trackingNumber, String carrier);
  Future<void> assignDriverToShipment(String shipmentId, String tenantId, String driverId);
  Future<void> deleteShipment(String shipmentId, String tenantId);

  // Theme Management
  Future<List<Map<String, dynamic>>> getThemes(String tenantId);
  Future<Map<String, dynamic>?> getTheme(String themeId, String tenantId);
  Future<void> createTheme(Map<String, dynamic> themeData, String tenantId);
  Future<void> updateTheme(String themeId, Map<String, dynamic> themeData, String tenantId);
  Future<void> deleteTheme(String themeId, String tenantId);
  Future<void> activateTheme(String themeId, String tenantId);
  Future<void> duplicateTheme(String themeId, String tenantId, String newName);

  // User Management
  Future<List<Map<String, dynamic>>> getUsers(String tenantId, {int? limit, DocumentSnapshot? lastDocument, String? searchQuery, String? role});
  Future<Map<String, dynamic>?> getUser(String userId, String tenantId);
  Future<void> updateUserRole(String userId, String tenantId, String role);
  Future<void> updateUserStatus(String userId, String tenantId, bool isActive);
  Future<void> deleteUser(String userId, String tenantId);

  // Analytics and Reports
  Future<Map<String, dynamic>> generateSalesReport(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, dynamic>> generateInventoryReport(String tenantId);
  Future<Map<String, dynamic>> generateCustomerReport(String tenantId, DateTime startDate, DateTime endDate);
  Future<Map<String, dynamic>> exportData(String tenantId, String dataType, DateTime startDate, DateTime endDate);
}
