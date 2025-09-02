import '../repositories/admin_repository.dart';

class AdminProductsUseCase {
  final AdminRepository _repository;

  AdminProductsUseCase(this._repository);

  Future<List<Map<String, dynamic>>> getProducts(String tenantId, {
    int? limit,
    DocumentSnapshot? lastDocument,
    String? searchQuery,
    String? categoryId,
    bool? isActive,
  }) async {
    return await _repository.getProducts(
      tenantId,
      limit: limit,
      lastDocument: lastDocument,
      searchQuery: searchQuery,
      categoryId: categoryId,
      isActive: isActive,
    );
  }

  Future<Map<String, dynamic>?> getProduct(String productId, String tenantId) async {
    return await _repository.getProduct(productId, tenantId);
  }

  Future<void> createProduct(Map<String, dynamic> productData, String tenantId) async {
    // Validate required fields
    _validateProductData(productData);
    
    // Add metadata
    final enrichedData = {
      ...productData,
      'tenantId': tenantId,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'isActive': productData['isActive'] ?? true,
      'sku': productData['sku'] ?? _generateSKU(productData['name']),
    };

    await _repository.createProduct(enrichedData, tenantId);
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> productData, String tenantId) async {
    // Validate required fields
    _validateProductData(productData);
    
    // Add metadata
    final enrichedData = {
      ...productData,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    await _repository.updateProduct(productId, enrichedData, tenantId);
  }

  Future<void> deleteProduct(String productId, String tenantId) async {
    await _repository.deleteProduct(productId, tenantId);
  }

  Future<void> toggleProductStatus(String productId, String tenantId, bool isActive) async {
    await _repository.toggleProductStatus(productId, tenantId, isActive);
  }

  Future<void> updateProductInventory(String productId, String tenantId, int quantity) async {
    if (quantity < 0) {
      throw ArgumentError('Quantity cannot be negative');
    }
    
    await _repository.updateProductInventory(productId, tenantId, quantity);
  }

  Future<void> bulkUpdateProducts(List<String> productIds, String tenantId, Map<String, dynamic> updates) async {
    for (final productId in productIds) {
      await _repository.updateProduct(productId, updates, tenantId);
    }
  }

  Future<void> bulkDeleteProducts(List<String> productIds, String tenantId) async {
    for (final productId in productIds) {
      await _repository.deleteProduct(productId, tenantId);
    }
  }

  Future<void> bulkToggleProductStatus(List<String> productIds, String tenantId, bool isActive) async {
    for (final productId in productIds) {
      await _repository.toggleProductStatus(productId, tenantId, isActive);
    }
  }

  // Validation methods
  void _validateProductData(Map<String, dynamic> productData) {
    final requiredFields = ['name', 'price', 'description'];
    
    for (final field in requiredFields) {
      if (productData[field] == null || productData[field].toString().trim().isEmpty) {
        throw ArgumentError('$field is required');
      }
    }

    if (productData['price'] != null) {
      final price = double.tryParse(productData['price'].toString());
      if (price == null || price < 0) {
        throw ArgumentError('Price must be a valid positive number');
      }
    }

    if (productData['inventory'] != null) {
      final inventory = int.tryParse(productData['inventory'].toString());
      if (inventory == null || inventory < 0) {
        throw ArgumentError('Inventory must be a valid non-negative integer');
      }
    }
  }

  // Helper methods
  String _generateSKU(String productName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final namePrefix = productName.substring(0, productName.length > 3 ? 3 : productName.length).toUpperCase();
    return '$namePrefix$timestamp';
  }

  String formatPrice(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }

  String formatInventory(int inventory) {
    if (inventory <= 0) return 'Out of Stock';
    if (inventory <= 10) return 'Low Stock ($inventory)';
    return inventory.toString();
  }

  bool isLowStock(int inventory, {int threshold = 10}) {
    return inventory <= threshold;
  }

  String getProductStatus(bool isActive) {
    return isActive ? 'Active' : 'Inactive';
  }
}
