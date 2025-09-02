# Catalog System

The Catalog System is a comprehensive solution for managing products, categories, variants, and inventory in a multi-tenant e-commerce application.

## 🏗️ Architecture

The system follows Clean Architecture principles with clear separation of concerns:

```
lib/features/catalog/
├── domain/           # Business logic and entities
│   ├── models/       # Data models
│   ├── repositories/ # Repository interfaces
│   └── usecases/     # Business use cases
├── data/             # Data layer implementation
│   ├── repositories/ # Firestore repository implementation
│   └── seeders/      # Sample data seeders
└── presentation/     # UI components (to be implemented)
```

## 📊 Data Models

### Category
- **id**: Unique identifier
- **tenantId**: Multi-tenant support
- **name**: Category name
- **parentId**: Hierarchical structure support
- **position**: Sorting order
- **createdAt/updatedAt**: Timestamps

### Product
- **id**: Unique identifier
- **tenantId**: Multi-tenant support
- **name**: Product name
- **description**: Product description
- **price**: Base price
- **currency**: Price currency
- **categoryId**: Category reference
- **images**: List of image URLs
- **type**: Product type (simple, configurable, bundle, digital, service)
- **meta**: Flexible metadata storage
- **isActive/isFeatured**: Status flags
- **sortOrder**: Display order

### ProductVariant
- **id**: Unique identifier
- **productId**: Product reference
- **size/color**: Common variant attributes
- **stock**: Inventory level
- **priceDelta**: Price adjustment from base
- **sku/barcode**: Inventory identifiers
- **weight**: Shipping weight
- **attributes**: Flexible variant attributes

## 🔥 Firestore Collections

### Categories
```json
{
  "id": "category_id",
  "tenantId": "tenant_123",
  "name": "Electronics",
  "parentId": null,
  "position": 1,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

### Products
```json
{
  "id": "product_id",
  "tenantId": "tenant_123",
  "name": "iPhone 15 Pro",
  "description": "Latest iPhone with advanced features",
  "price": 999.99,
  "currency": "USD",
  "categoryId": "smartphones_category_id",
  "images": ["url1", "url2"],
  "type": "simple",
  "meta": {
    "brand": "Apple",
    "storage": "128GB"
  },
  "isActive": true,
  "isFeatured": true,
  "sortOrder": 1,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

### Variants
```json
{
  "id": "variant_id",
  "productId": "product_id",
  "size": "M",
  "color": "White",
  "stock": 75,
  "priceDelta": 0.0,
  "sku": "OXF-M-WHITE",
  "weight": 0.3,
  "attributes": {
    "neck": "16\"",
    "sleeve": "33\""
  },
  "isActive": true,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

## 🚀 Usage Examples

### Getting Products
```dart
final repository = FirestoreCatalogRepository();
final products = await repository.getProducts(
  tenantId: 'tenant_123',
  categoryId: 'electronics_category',
  limit: 20,
);
```

### Creating a Product
```dart
final product = Product(
  id: '',
  tenantId: 'tenant_123',
  name: 'New Product',
  description: 'Product description',
  price: 99.99,
  currency: 'USD',
  categoryId: 'category_id',
  images: ['image_url'],
  type: ProductType.simple,
  meta: {'brand': 'Brand Name'},
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

final productId = await repository.createProduct(product);
```

### Managing Inventory
```dart
// Check stock availability
final isAvailable = await repository.checkStockAvailability(
  variantId: 'variant_id',
  quantity: 5,
);

// Reserve stock
await repository.reserveStock(
  variantId: 'variant_id',
  quantity: 3,
);

// Update stock levels
await repository.updateStock(
  variantId: 'variant_id',
  newStock: 100,
);
```

### Searching Products
```dart
final searchResults = await repository.searchProducts(
  tenantId: 'tenant_123',
  query: 'iPhone',
);
```

## 🔐 Security Rules

The system includes comprehensive Firestore security rules:

- **Read Access**: Authenticated users can read all catalog data
- **Write Access**: Only admin users can create/update/delete catalog items
- **Tenant Isolation**: Users can only manage data within their tenant
- **Image Access**: Product images are publicly readable, but only admins can upload/delete

## 📱 Storage Structure

Product images are stored in Firebase Storage with the following structure:
```
products/
├── {productId}/
│   ├── images/
│   │   ├── {timestamp}_1.jpg
│   │   ├── {timestamp}_2.jpg
│   │   └── ...
```

## 🌱 Data Seeding

The system includes a comprehensive seeder for testing:

```dart
final seeder = CatalogSeeder(repository);
await seeder.seedCatalog('tenant_123');
```

This creates:
- 7 categories (Electronics, Clothing, Home & Garden with subcategories)
- 4 sample products (iPhone, MacBook, Shirt, Dress)
- Multiple variants with different sizes, colors, and configurations
- Realistic pricing and inventory levels

## 📈 Features

- **Multi-tenant Support**: Complete tenant isolation
- **Hierarchical Categories**: Parent-child category relationships
- **Flexible Product Types**: Simple, configurable, bundle, digital, service
- **Rich Metadata**: Extensible product and variant attributes
- **Inventory Management**: Stock tracking, reservation, and release
- **Image Management**: Firebase Storage integration
- **Search Capabilities**: Basic text search (consider Algolia for production)
- **Batch Operations**: Efficient bulk updates
- **Analytics**: Product counts, category distributions, low stock alerts

## 🔮 Future Enhancements

- **Advanced Search**: Full-text search with filters
- **Product Reviews**: Rating and review system
- **Inventory Alerts**: Low stock notifications
- **Bulk Import/Export**: CSV/Excel support
- **Product Analytics**: Views, conversions, performance metrics
- **SEO Optimization**: Meta tags, structured data
- **Multi-language Support**: Internationalization
- **Product Recommendations**: AI-powered suggestions

## 🧪 Testing

The system is designed for easy testing with:
- Mock repository implementations
- Sample data seeders
- Comprehensive error handling
- Unit test coverage

## 📚 Dependencies

- `cloud_firestore`: Firestore database operations
- `firebase_storage`: Image storage and management
- `flutter_riverpod`: State management (to be implemented)
- `go_router`: Navigation (to be implemented)

## 🚀 Getting Started

1. Ensure Firebase is properly configured
2. Deploy Firestore security rules
3. Deploy Storage security rules
4. Use the seeder to populate sample data
5. Implement UI components using the repository

## 📞 Support

For questions or issues, refer to the main project documentation or create an issue in the project repository.
