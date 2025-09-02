import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../../domain/models/category.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_variant.dart';
import '../../domain/repositories/catalog_repository.dart';

class FirestoreCatalogRepository implements CatalogRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  FirestoreCatalogRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance;

  // Category operations
  @override
  Future<List<Category>> getCategories(String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('categories')
          .where('tenantId', isEqualTo: tenantId)
          .orderBy('position')
          .get();

      return querySnapshot.docs
          .map((doc) => Category.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }

  @override
  Future<Category?> getCategory(String categoryId) async {
    try {
      final doc = await _firestore
          .collection('categories')
          .doc(categoryId)
          .get();

      if (doc.exists) {
        return Category.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get category: $e');
    }
  }

  @override
  Future<String> createCategory(Category category) async {
    try {
      final docRef = await _firestore
          .collection('categories')
          .add(category.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create category: $e');
    }
  }

  @override
  Future<void> updateCategory(Category category) async {
    try {
      await _firestore
          .collection('categories')
          .doc(category.id)
          .update(category.toFirestore());
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore
          .collection('categories')
          .doc(categoryId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  @override
  Future<List<Category>> getSubcategories(String parentCategoryId) async {
    try {
      final querySnapshot = await _firestore
          .collection('categories')
          .where('parentId', isEqualTo: parentCategoryId)
          .orderBy('position')
          .get();

      return querySnapshot.docs
          .map((doc) => Category.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get subcategories: $e');
    }
  }

  // Product operations
  @override
  Future<List<Product>> getProducts(
    String tenantId, {
    String? categoryId,
    int? limit,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection('products')
          .where('tenantId', isEqualTo: tenantId)
          .where('isActive', isEqualTo: true);

      if (categoryId != null) {
        query = query.where('categoryId', isEqualTo: categoryId);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final querySnapshot = await query.orderBy('sortOrder').get();

      return querySnapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get products: $e');
    }
  }

  @override
  Future<Product?> getProduct(String productId) async {
    try {
      final doc = await _firestore
          .collection('products')
          .doc(productId)
          .get();

      if (doc.exists) {
        return Product.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get product: $e');
    }
  }

  @override
  Future<String> createProduct(Product product) async {
    try {
      final docRef = await _firestore
          .collection('products')
          .add(product.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      await _firestore
          .collection('products')
          .doc(product.id)
          .update(product.toFirestore());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore
          .collection('products')
          .doc(productId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  @override
  Future<List<Product>> searchProducts(String tenantId, String query) async {
    try {
      // Note: Firestore doesn't support full-text search natively
      // This is a basic implementation - consider using Algolia or similar for production
      final querySnapshot = await _firestore
          .collection('products')
          .where('tenantId', isEqualTo: tenantId)
          .where('isActive', isEqualTo: true)
          .get();

      final products = querySnapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();

      // Basic search in memory (not scalable for large datasets)
      return products.where((product) {
        final searchLower = query.toLowerCase();
        return product.name.toLowerCase().contains(searchLower) ||
               product.description.toLowerCase().contains(searchLower);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  @override
  Future<List<Product>> getFeaturedProducts(String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('tenantId', isEqualTo: tenantId)
          .where('isActive', isEqualTo: true)
          .where('isFeatured', isEqualTo: true)
          .orderBy('sortOrder')
          .get();

      return querySnapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get featured products: $e');
    }
  }

  @override
  Future<List<Product>> getProductsByCategory(String tenantId, String categoryId) async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('tenantId', isEqualTo: tenantId)
          .where('categoryId', isEqualTo: categoryId)
          .where('isActive', isEqualTo: true)
          .orderBy('sortOrder')
          .get();

      return querySnapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get products by category: $e');
    }
  }

  // Product Variant operations
  @override
  Future<List<ProductVariant>> getProductVariants(String productId) async {
    try {
      final querySnapshot = await _firestore
          .collection('variants')
          .where('productId', isEqualTo: productId)
          .where('isActive', isEqualTo: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductVariant.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get product variants: $e');
    }
  }

  @override
  Future<ProductVariant?> getProductVariant(String variantId) async {
    try {
      final doc = await _firestore
          .collection('variants')
          .doc(variantId)
          .get();

      if (doc.exists) {
        return ProductVariant.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get product variant: $e');
    }
  }

  @override
  Future<String> createProductVariant(ProductVariant variant) async {
    try {
      final docRef = await _firestore
          .collection('variants')
          .add(variant.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create product variant: $e');
    }
  }

  @override
  Future<void> updateProductVariant(ProductVariant variant) async {
    try {
      await _firestore
          .collection('variants')
          .doc(variant.id)
          .update(variant.toFirestore());
    } catch (e) {
      throw Exception('Failed to update product variant: $e');
    }
  }

  @override
  Future<void> deleteProductVariant(String variantId) async {
    try {
      await _firestore
          .collection('variants')
          .doc(variantId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete product variant: $e');
    }
  }

  @override
  Future<void> updateStock(String variantId, int newStock) async {
    try {
      await _firestore
          .collection('variants')
          .doc(variantId)
          .update({
        'stock': newStock,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update stock: $e');
    }
  }

  // Inventory operations
  @override
  Future<Map<String, int>> getProductStockLevels(String productId) async {
    try {
      final variants = await getProductVariants(productId);
      final stockLevels = <String, int>{};
      
      for (final variant in variants) {
        stockLevels[variant.id] = variant.stock;
      }
      
      return stockLevels;
    } catch (e) {
      throw Exception('Failed to get stock levels: $e');
    }
  }

  @override
  Future<void> reserveStock(String variantId, int quantity) async {
    try {
      final variant = await getProductVariant(variantId);
      if (variant == null) {
        throw Exception('Variant not found');
      }
      
      if (variant.stock < quantity) {
        throw Exception('Insufficient stock');
      }
      
      await updateStock(variantId, variant.stock - quantity);
    } catch (e) {
      throw Exception('Failed to reserve stock: $e');
    }
  }

  @override
  Future<void> releaseStock(String variantId, int quantity) async {
    try {
      final variant = await getProductVariant(variantId);
      if (variant == null) {
        throw Exception('Variant not found');
      }
      
      await updateStock(variantId, variant.stock + quantity);
    } catch (e) {
      throw Exception('Failed to release stock: $e');
    }
  }

  @override
  Future<bool> checkStockAvailability(String variantId, int quantity) async {
    try {
      final variant = await getProductVariant(variantId);
      if (variant == null) {
        return false;
      }
      
      return variant.stock >= quantity;
    } catch (e) {
      throw Exception('Failed to check stock availability: $e');
    }
  }

  // Image operations
  @override
  Future<String> uploadProductImage(String productId, String imagePath) async {
    try {
      final file = File(imagePath);
      final ref = _storage.ref().child('products/$productId/images/${DateTime.now().millisecondsSinceEpoch}.jpg');
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  @override
  Future<void> deleteProductImage(String productId, String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  @override
  Future<List<String>> getProductImages(String productId) async {
    try {
      final product = await getProduct(productId);
      return product?.images ?? [];
    } catch (e) {
      throw Exception('Failed to get product images: $e');
    }
  }

  // Batch operations
  @override
  Future<void> batchUpdateProducts(List<Product> products) async {
    try {
      final batch = _firestore.batch();
      
      for (final product in products) {
        final docRef = _firestore.collection('products').doc(product.id);
        batch.update(docRef, product.toFirestore());
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch update products: $e');
    }
  }

  @override
  Future<void> batchUpdateVariants(List<ProductVariant> variants) async {
    try {
      final batch = _firestore.batch();
      
      for (final variant in variants) {
        final docRef = _firestore.collection('variants').doc(variant.id);
        batch.update(docRef, variant.toFirestore());
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch update variants: $e');
    }
  }

  @override
  Future<void> batchUpdateStock(Map<String, int> stockUpdates) async {
    try {
      final batch = _firestore.batch();
      
      for (final entry in stockUpdates.entries) {
        final docRef = _firestore.collection('variants').doc(entry.key);
        batch.update(docRef, {
          'stock': entry.value,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to batch update stock: $e');
    }
  }

  // Analytics and reporting
  @override
  Future<int> getTotalProducts(String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('tenantId', isEqualTo: tenantId)
          .where('isActive', isEqualTo: true)
          .count()
          .get();
      
      return querySnapshot.count;
    } catch (e) {
      throw Exception('Failed to get total products: $e');
    }
  }

  @override
  Future<int> getTotalCategories(String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('categories')
          .where('tenantId', isEqualTo: tenantId)
          .count()
          .get();
      
      return querySnapshot.count;
    } catch (e) {
      throw Exception('Failed to get total categories: $e');
    }
  }

  @override
  Future<Map<String, int>> getProductsByCategoryCount(String tenantId) async {
    try {
      final categories = await getCategories(tenantId);
      final counts = <String, int>{};
      
      for (final category in categories) {
        final products = await getProductsByCategory(tenantId, category.id);
        counts[category.id] = products.length;
      }
      
      return counts;
    } catch (e) {
      throw Exception('Failed to get products by category count: $e');
    }
  }

  @override
  Future<List<Product>> getLowStockProducts(String tenantId, int threshold) async {
    try {
      final products = await getProducts(tenantId);
      final lowStockProducts = <Product>[];
      
      for (final product in products) {
        final variants = await getProductVariants(product.id);
        final hasLowStock = variants.any((variant) => variant.stock <= threshold);
        
        if (hasLowStock) {
          lowStockProducts.add(product);
        }
      }
      
      return lowStockProducts;
    } catch (e) {
      throw Exception('Failed to get low stock products: $e');
    }
  }
}
