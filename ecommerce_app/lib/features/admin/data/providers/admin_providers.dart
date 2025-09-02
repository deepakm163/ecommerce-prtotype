import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/firestore_admin_repository.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../domain/usecases/admin_dashboard_usecase.dart';
import '../../domain/usecases/admin_products_usecase.dart';
import '../../domain/usecases/admin_orders_usecase.dart';
import '../../domain/usecases/admin_shipments_usecase.dart';
import '../../domain/usecases/admin_themes_usecase.dart';
import '../../domain/models/admin_user.dart';
import '../../domain/models/admin_dashboard_stats.dart';

// Repository providers
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return FirestoreAdminRepository();
});

// Use case providers
final adminDashboardUseCaseProvider = Provider<AdminDashboardUseCase>((ref) {
  final repository = ref.watch(adminRepositoryProvider);
  return AdminDashboardUseCase(repository);
});

final adminProductsUseCaseProvider = Provider<AdminProductsUseCase>((ref) {
  final repository = ref.watch(adminRepositoryProvider);
  return AdminProductsUseCase(repository);
});

final adminOrdersUseCaseProvider = Provider<AdminOrdersUseCase>((ref) {
  final repository = ref.watch(adminRepositoryProvider);
  return AdminOrdersUseCase(repository);
});

final adminShipmentsUseCaseProvider = Provider<AdminShipmentsUseCase>((ref) {
  final repository = ref.watch(adminRepositoryProvider);
  return AdminShipmentsUseCase(repository);
});

final adminThemesUseCaseProvider = Provider<AdminThemesUseCase>((ref) {
  final repository = ref.watch(adminRepositoryProvider);
  return AdminThemesUseCase(repository);
});

// Admin user providers
final adminUserProvider = FutureProvider.family<AdminUser?, Map<String, String>>((ref, params) async {
  final repository = ref.watch(adminRepositoryProvider);
  return await repository.getAdminUser(params['userId']!, params['tenantId']!);
});

final adminUsersProvider = FutureProvider.family<List<AdminUser>, String>((ref, tenantId) async {
  final repository = ref.watch(adminRepositoryProvider);
  return await repository.getAdminUsers(tenantId);
});

// Dashboard stats providers
final dashboardStatsProvider = FutureProvider.family<AdminDashboardStats, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return await useCase.getDashboardStats(
    params['tenantId']!,
    params['startDate']!,
    params['endDate']!,
  );
});

final revenueStatsProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return await useCase.getRevenueStats(
    params['tenantId']!,
    params['startDate']!,
    params['endDate']!,
  );
});

final orderStatsProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return await useCase.getOrderStats(
    params['tenantId']!,
    params['startDate']!,
    params['endDate']!,
  );
});

final productStatsProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return await useCase.getProductStats(
    params['tenantId']!,
    params['startDate']!,
    params['endDate']!,
  );
});

final customerStatsProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return await useCase.getCustomerStats(
    params['tenantId']!,
    params['startDate']!,
    params['endDate']!,
  );
});

// Products providers
final adminProductsProvider = FutureProvider.family<List<Map<String, dynamic>>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminProductsUseCaseProvider);
  return await useCase.getProducts(
    params['tenantId']!,
    limit: params['limit'],
    lastDocument: params['lastDocument'],
    searchQuery: params['searchQuery'],
    categoryId: params['categoryId'],
    isActive: params['isActive'],
  );
});

final adminProductProvider = FutureProvider.family<Map<String, dynamic>?, Map<String, String>>((ref, params) async {
  final useCase = ref.watch(adminProductsUseCaseProvider);
  return await useCase.getProduct(params['productId']!, params['tenantId']!);
});

// Orders providers
final adminOrdersProvider = FutureProvider.family<List<Map<String, dynamic>>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminOrdersUseCaseProvider);
  return await useCase.getOrders(
    params['tenantId']!,
    limit: params['limit'],
    lastDocument: params['lastDocument'],
    status: params['status'],
    customerId: params['customerId'],
    startDate: params['startDate'],
    endDate: params['endDate'],
  );
});

final adminOrderProvider = FutureProvider.family<Map<String, dynamic>?, Map<String, String>>((ref, params) async {
  final useCase = ref.watch(adminOrdersUseCaseProvider);
  return await useCase.getOrder(params['orderId']!, params['tenantId']!);
});

// Shipments providers
final adminShipmentsProvider = FutureProvider.family<List<Map<String, dynamic>>, Map<String, dynamic>>((ref, params) async {
  final useCase = ref.watch(adminShipmentsUseCaseProvider);
  return await useCase.getShipments(
    params['tenantId']!,
    limit: params['limit'],
    lastDocument: params['lastDocument'],
    status: params['status'],
    orderId: params['orderId'],
  );
});

final adminShipmentProvider = FutureProvider.family<Map<String, dynamic>?, Map<String, String>>((ref, params) async {
  final useCase = ref.watch(adminShipmentsUseCaseProvider);
  return await useCase.getShipment(params['shipmentId']!, params['tenantId']!);
});

// Themes providers
final adminThemesProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, tenantId) async {
  final useCase = ref.watch(adminThemesUseCaseProvider);
  return await useCase.getThemes(tenantId);
});

final adminThemeProvider = FutureProvider.family<Map<String, dynamic>?, Map<String, String>>((ref, params) async {
  final useCase = ref.watch(adminThemesUseCaseProvider);
  return await useCase.getTheme(params['themeId']!, params['tenantId']!);
});

// State notifiers for managing admin state
class AdminDashboardNotifier extends StateNotifier<AsyncValue<AdminDashboardStats>> {
  final AdminDashboardUseCase _useCase;
  final String _tenantId;

  AdminDashboardNotifier(this._useCase, this._tenantId) : super(const AsyncValue.loading()) {
    _loadDashboardStats();
  }

  Future<void> _loadDashboardStats() async {
    try {
      state = const AsyncValue.loading();
      final startDate = DateTime.now().subtract(const Duration(days: 30));
      final endDate = DateTime.now();
      
      final stats = await _useCase.getDashboardStats(_tenantId, startDate, endDate);
      state = AsyncValue.data(stats);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await _loadDashboardStats();
  }

  Future<void> updateDateRange(DateTime startDate, DateTime endDate) async {
    try {
      state = const AsyncValue.loading();
      final stats = await _useCase.getDashboardStats(_tenantId, startDate, endDate);
      state = AsyncValue.data(stats);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final adminDashboardNotifierProvider = StateNotifierProvider.family<AdminDashboardNotifier, AsyncValue<AdminDashboardStats>, String>((ref, tenantId) {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return AdminDashboardNotifier(useCase, tenantId);
});

class AdminProductsNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminProductsUseCase _useCase;
  final String _tenantId;

  AdminProductsNotifier(this._useCase, this._tenantId) : super(const AsyncValue.loading()) {
    _loadProducts();
  }

  Future<void> _loadProducts({String? searchQuery, String? categoryId, bool? isActive}) async {
    try {
      state = const AsyncValue.loading();
      final products = await _useCase.getProducts(
        _tenantId,
        searchQuery: searchQuery,
        categoryId: categoryId,
        isActive: isActive,
      );
      state = AsyncValue.data(products);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await _loadProducts();
  }

  Future<void> search(String query) async {
    await _loadProducts(searchQuery: query);
  }

  Future<void> filterByCategory(String categoryId) async {
    await _loadProducts(categoryId: categoryId);
  }

  Future<void> filterByStatus(bool isActive) async {
    await _loadProducts(isActive: isActive);
  }

  Future<void> createProduct(Map<String, dynamic> productData) async {
    try {
      await _useCase.createProduct(productData, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> productData) async {
    try {
      await _useCase.updateProduct(productId, productData, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _useCase.deleteProduct(productId, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> toggleProductStatus(String productId, bool isActive) async {
    try {
      await _useCase.toggleProductStatus(productId, _tenantId, isActive);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final adminProductsNotifierProvider = StateNotifierProvider.family<AdminProductsNotifier, AsyncValue<List<Map<String, dynamic>>>, String>((ref, tenantId) {
  final useCase = ref.watch(adminProductsUseCaseProvider);
  return AdminProductsNotifier(useCase, tenantId);
});

class AdminOrdersNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminOrdersUseCase _useCase;
  final String _tenantId;

  AdminOrdersNotifier(this._useCase, this._tenantId) : super(const AsyncValue.loading()) {
    _loadOrders();
  }

  Future<void> _loadOrders({String? status, String? customerId, DateTime? startDate, DateTime? endDate}) async {
    try {
      state = const AsyncValue.loading();
      final orders = await _useCase.getOrders(
        _tenantId,
        status: status,
        customerId: customerId,
        startDate: startDate,
        endDate: endDate,
      );
      state = AsyncValue.data(orders);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await _loadOrders();
  }

  Future<void> filterByStatus(String status) async {
    await _loadOrders(status: status);
  }

  Future<void> filterByCustomer(String customerId) async {
    await _loadOrders(customerId: customerId);
  }

  Future<void> filterByDateRange(DateTime startDate, DateTime endDate) async {
    await _loadOrders(startDate: startDate, endDate: endDate);
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _useCase.updateOrderStatus(orderId, _tenantId, status);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updatePaymentStatus(String orderId, String paymentStatus) async {
    try {
      await _useCase.updateOrderPaymentStatus(orderId, _tenantId, paymentStatus);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addOrderNote(String orderId, String note) async {
    try {
      await _useCase.addOrderNote(orderId, _tenantId, note);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _useCase.cancelOrder(orderId, _tenantId, reason);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refundOrder(String orderId, double amount, String reason) async {
    try {
      await _useCase.refundOrder(orderId, _tenantId, amount, reason);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final adminOrdersNotifierProvider = StateNotifierProvider.family<AdminOrdersNotifier, AsyncValue<List<Map<String, dynamic>>>, String>((ref, tenantId) {
  final useCase = ref.watch(adminOrdersUseCaseProvider);
  return AdminOrdersNotifier(useCase, tenantId);
});

class AdminShipmentsNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminShipmentsUseCase _useCase;
  final String _tenantId;

  AdminShipmentsNotifier(this._useCase, this._tenantId) : super(const AsyncValue.loading()) {
    _loadShipments();
  }

  Future<void> _loadShipments({String? status, String? orderId}) async {
    try {
      state = const AsyncValue.loading();
      final shipments = await _useCase.getShipments(
        _tenantId,
        status: status,
        orderId: orderId,
      );
      state = AsyncValue.data(shipments);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await _loadShipments();
  }

  Future<void> filterByStatus(String status) async {
    await _loadShipments(status: status);
  }

  Future<void> filterByOrder(String orderId) async {
    await _loadShipments(orderId: orderId);
  }

  Future<void> createShipment(Map<String, dynamic> shipmentData) async {
    try {
      await _useCase.createShipment(shipmentData, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateShipmentStatus(String shipmentId, String status) async {
    try {
      await _useCase.updateShipmentStatus(shipmentId, _tenantId, status);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateTracking(String shipmentId, String trackingNumber, String carrier) async {
    try {
      await _useCase.updateShipmentTracking(shipmentId, _tenantId, trackingNumber, carrier);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> assignDriver(String shipmentId, String driverId) async {
    try {
      await _useCase.assignDriverToShipment(shipmentId, _tenantId, driverId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteShipment(String shipmentId) async {
    try {
      await _useCase.deleteShipment(shipmentId, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final adminShipmentsNotifierProvider = StateNotifierProvider.family<AdminShipmentsNotifier, AsyncValue<List<Map<String, dynamic>>>, String>((ref, tenantId) {
  final useCase = ref.watch(adminShipmentsUseCaseProvider);
  return AdminShipmentsNotifier(useCase, tenantId);
});

class AdminThemesNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminThemesUseCase _useCase;
  final String _tenantId;

  AdminThemesNotifier(this._useCase, this._tenantId) : super(const AsyncValue.loading()) {
    _loadThemes();
  }

  Future<void> _loadThemes() async {
    try {
      state = const AsyncValue.loading();
      final themes = await _useCase.getThemes(_tenantId);
      state = AsyncValue.data(themes);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await _loadThemes();
  }

  Future<void> createTheme(Map<String, dynamic> themeData) async {
    try {
      await _useCase.createTheme(themeData, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateTheme(String themeId, Map<String, dynamic> themeData) async {
    try {
      await _useCase.updateTheme(themeId, themeData, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteTheme(String themeId) async {
    try {
      await _useCase.deleteTheme(themeId, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> activateTheme(String themeId) async {
    try {
      await _useCase.activateTheme(themeId, _tenantId);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> duplicateTheme(String themeId, String newName) async {
    try {
      await _useCase.duplicateTheme(themeId, _tenantId, newName);
      await refresh();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final adminThemesNotifierProvider = StateNotifierProvider.family<AdminThemesNotifier, AsyncValue<List<Map<String, dynamic>>>, String>((ref, tenantId) {
  final useCase = ref.watch(adminThemesUseCaseProvider);
  return AdminThemesNotifier(useCase, tenantId);
});
