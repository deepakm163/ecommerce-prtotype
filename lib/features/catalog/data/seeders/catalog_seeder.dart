import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/category.dart';
import '../../domain/models/product.dart';
import '../../domain/models/product_variant.dart';
import '../repositories/firestore_catalog_repository.dart';

class CatalogSeeder {
  final FirestoreCatalogRepository _repository;

  CatalogSeeder(this._repository);

  Future<void> seedCatalog(String tenantId) async {
    try {
      print('🌱 Seeding catalog for tenant: $tenantId');
      
      // Seed categories
      final categories = await _seedCategories(tenantId);
      
      // Seed products
      await _seedProducts(tenantId, categories);
      
      print('✅ Catalog seeding completed successfully!');
    } catch (e) {
      print('❌ Error seeding catalog: $e');
      rethrow;
    }
  }

  Future<List<Category>> _seedCategories(String tenantId) async {
    final categories = [
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Electronics',
        parentId: null,
        position: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Clothing',
        parentId: null,
        position: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Home & Garden',
        parentId: null,
        position: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Smartphones',
        parentId: null, // Will be updated after creation
        position: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Laptops',
        parentId: null, // Will be updated after creation
        position: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Men\'s Clothing',
        parentId: null, // Will be updated after creation
        position: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Category(
        id: '',
        tenantId: tenantId,
        name: 'Women\'s Clothing',
        parentId: null, // Will be updated after creation
        position: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    final createdCategories = <Category>[];
    
    for (final category in categories) {
      final categoryId = await _repository.createCategory(category);
      final createdCategory = category.copyWith(id: categoryId);
      createdCategories.add(createdCategory);
    }

    // Update parent-child relationships
    final electronics = createdCategories.firstWhere((c) => c.name == 'Electronics');
    final clothing = createdCategories.firstWhere((c) => c.name == 'Clothing');
    
    final smartphones = createdCategories.firstWhere((c) => c.name == 'Smartphones');
    final laptops = createdCategories.firstWhere((c) => c.name == 'Laptops');
    final mensClothing = createdCategories.firstWhere((c) => c.name == 'Men\'s Clothing');
    final womensClothing = createdCategories.firstWhere((c) => c.name == 'Women\'s Clothing');

    await _repository.updateCategory(smartphones.copyWith(parentId: electronics.id));
    await _repository.updateCategory(laptops.copyWith(parentId: electronics.id));
    await _repository.updateCategory(mensClothing.copyWith(parentId: clothing.id));
    await _repository.updateCategory(womensClothing.copyWith(parentId: clothing.id));

    return createdCategories;
  }

  Future<void> _seedProducts(String tenantId, List<Category> categories) async {
    final electronics = categories.firstWhere((c) => c.name == 'Electronics');
    final smartphones = categories.firstWhere((c) => c.name == 'Smartphones');
    final laptops = categories.firstWhere((c) => c.name == 'Laptops');
    final clothing = categories.firstWhere((c) => c.name == 'Clothing');
    final mensClothing = categories.firstWhere((c) => c.name == 'Men\'s Clothing');
    final womensClothing = categories.firstWhere((c) => c.name == 'Women\'s Clothing');

    // Electronics products
    final smartphoneProduct = Product(
      id: '',
      tenantId: tenantId,
      name: 'iPhone 15 Pro',
      description: 'The latest iPhone with advanced features and stunning design.',
      price: 999.99,
      currency: 'USD',
      categoryId: smartphones.id,
      images: [
        'https://example.com/iphone15pro-1.jpg',
        'https://example.com/iphone15pro-2.jpg',
      ],
      type: ProductType.simple,
      meta: {
        'brand': 'Apple',
        'model': 'iPhone 15 Pro',
        'storage': '128GB',
        'color': 'Natural Titanium',
      },
      isActive: true,
      isFeatured: true,
      sortOrder: 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final laptopProduct = Product(
      id: '',
      tenantId: tenantId,
      name: 'MacBook Pro 16"',
      description: 'Powerful laptop for professionals with M3 Pro chip.',
      price: 2499.99,
      currency: 'USD',
      categoryId: laptops.id,
      images: [
        'https://example.com/macbookpro-1.jpg',
        'https://example.com/macbookpro-2.jpg',
      ],
      type: ProductType.configurable,
      meta: {
        'brand': 'Apple',
        'model': 'MacBook Pro 16"',
        'processor': 'M3 Pro',
        'memory': '16GB',
      },
      isActive: true,
      isFeatured: true,
      sortOrder: 2,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Clothing products
    final mensShirt = Product(
      id: '',
      tenantId: tenantId,
      name: 'Classic Oxford Shirt',
      description: 'Timeless Oxford cotton shirt perfect for any occasion.',
      price: 49.99,
      currency: 'USD',
      categoryId: mensClothing.id,
      images: [
        'https://example.com/oxford-shirt-1.jpg',
        'https://example.com/oxford-shirt-2.jpg',
      ],
      type: ProductType.configurable,
      meta: {
        'brand': 'Classic Wear',
        'material': '100% Cotton',
        'fit': 'Regular',
        'care': 'Machine washable',
      },
      isActive: true,
      isFeatured: false,
      sortOrder: 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final womensDress = Product(
      id: '',
      tenantId: tenantId,
      name: 'Summer Floral Dress',
      description: 'Beautiful floral print dress perfect for summer days.',
      price: 79.99,
      currency: 'USD',
      categoryId: womensClothing.id,
      images: [
        'https://example.com/floral-dress-1.jpg',
        'https://example.com/floral-dress-2.jpg',
      ],
      type: ProductType.configurable,
      meta: {
        'brand': 'Summer Style',
        'material': 'Polyester',
        'fit': 'A-line',
        'care': 'Hand wash recommended',
      },
      isActive: true,
      isFeatured: true,
      sortOrder: 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Create products
    final products = [smartphoneProduct, laptopProduct, mensShirt, womensDress];
    final createdProducts = <Product>[];

    for (final product in products) {
      final productId = await _repository.createProduct(product);
      final createdProduct = product.copyWith(id: productId);
      createdProducts.add(createdProduct);
    }

    // Create variants for configurable products
    await _createProductVariants(createdProducts);
  }

  Future<void> _createProductVariants(List<Product> products) async {
    for (final product in products) {
      if (product.type == ProductType.configurable) {
        List<ProductVariant> variants = [];

        if (product.name.contains('MacBook')) {
          // MacBook variants
          variants = [
            ProductVariant(
              id: '',
              productId: product.id,
              size: null,
              color: null,
              stock: 25,
              priceDelta: 0.0,
              sku: 'MBP-16-M3-16GB-512GB',
              weight: 2.1,
              attributes: {
                'storage': '512GB',
                'memory': '16GB',
                'processor': 'M3 Pro',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            ProductVariant(
              id: '',
              productId: product.id,
              size: null,
              color: null,
              stock: 15,
              priceDelta: 200.0,
              sku: 'MBP-16-M3-16GB-1TB',
              weight: 2.1,
              attributes: {
                'storage': '1TB',
                'memory': '16GB',
                'processor': 'M3 Pro',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          ];
        } else if (product.name.contains('Oxford')) {
          // Shirt variants
          variants = [
            ProductVariant(
              id: '',
              productId: product.id,
              size: 'S',
              color: 'White',
              stock: 50,
              priceDelta: 0.0,
              sku: 'OXF-S-WHITE',
              weight: 0.3,
              attributes: {
                'neck': '15.5"',
                'sleeve': '32"',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            ProductVariant(
              id: '',
              productId: product.id,
              size: 'M',
              color: 'White',
              stock: 75,
              priceDelta: 0.0,
              sku: 'OXF-M-WHITE',
              weight: 0.3,
              attributes: {
                'neck': '16"',
                'sleeve': '33"',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            ProductVariant(
              id: '',
              productId: product.id,
              size: 'L',
              color: 'White',
              stock: 60,
              priceDelta: 0.0,
              sku: 'OXF-L-WHITE',
              weight: 0.3,
              attributes: {
                'neck': '16.5"',
                'sleeve': '34"',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          ];
        } else if (product.name.contains('Floral')) {
          // Dress variants
          variants = [
            ProductVariant(
              id: '',
              productId: product.id,
              size: 'XS',
              color: 'Blue Floral',
              stock: 30,
              priceDelta: 0.0,
              sku: 'FLD-XS-BLUE',
              weight: 0.4,
              attributes: {
                'bust': '32"',
                'waist': '24"',
                'length': '35"',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            ProductVariant(
              id: '',
              productId: product.id,
              size: 'S',
              color: 'Blue Floral',
              stock: 45,
              priceDelta: 0.0,
              sku: 'FLD-S-BLUE',
              weight: 0.4,
              attributes: {
                'bust': '34"',
                'waist': '26"',
                'length': '35"',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            ProductVariant(
              id: '',
              productId: product.id,
              size: 'M',
              color: 'Blue Floral',
              stock: 55,
              priceDelta: 0.0,
              sku: 'FLD-M-BLUE',
              weight: 0.4,
              attributes: {
                'bust': '36"',
                'waist': '28"',
                'length': '35"',
              },
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          ];
        }

        // Create variants
        for (final variant in variants) {
          await _repository.createProductVariant(variant);
        }
      }
    }
  }
}
