import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/product_variant.dart';

abstract class CatalogRepository {
  // Category operations
  Future<List<Category>> getCategories(String tenantId);
  Future<Category?> getCategory(String categoryId);
  Future<String> createCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String categoryId);
  Future<List<Category>> getSubcategories(String parentCategoryId);

  // Product operations
  Future<List<Product>> getProducts(String tenantId, {String? categoryId, int? limit, DocumentSnapshot? lastDocument});
  Future<Product?> getProduct(String productId);
  Future<String> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String productId);
  Future<List<Product>> searchProducts(String tenantId, String query);
  Future<List<Product>> getFeaturedProducts(String tenantId);
  Future<List<Product>> getProductsByCategory(String tenantId, String categoryId);

  // Product Variant operations
  Future<List<ProductVariant>> getProductVariants(String productId);
  Future<ProductVariant?> getProductVariant(String variantId);
  Future<String> createProductVariant(ProductVariant variant);
  Future<void> updateProductVariant(ProductVariant variant);
  Future<void> deleteProductVariant(String variantId);
  Future<void> updateStock(String variantId, int newStock);

  // Inventory operations
  Future<Map<String, int>> getProductStockLevels(String productId);
  Future<void> reserveStock(String variantId, int quantity);
  Future<void> releaseStock(String variantId, int quantity);
  Future<bool> checkStockAvailability(String variantId, int quantity);

  // Image operations
  Future<String> uploadProductImage(String productId, String imagePath);
  Future<void> deleteProductImage(String productId, String imageUrl);
  Future<List<String>> getProductImages(String productId);

  // Batch operations
  Future<void> batchUpdateProducts(List<Product> products);
  Future<void> batchUpdateVariants(List<ProductVariant> variants);
  Future<void> batchUpdateStock(Map<String, int> stockUpdates);

  // Analytics and reporting
  Future<int> getTotalProducts(String tenantId);
  Future<int> getTotalCategories(String tenantId);
  Future<Map<String, int>> getProductsByCategoryCount(String tenantId);
  Future<List<Product>> getLowStockProducts(String tenantId, int threshold);
}
