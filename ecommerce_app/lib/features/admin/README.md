# Admin Dashboard Feature

## Overview

The Admin Dashboard is a comprehensive management interface for ecommerce administrators and managers. It provides CRUD operations for products, orders, shipments, and themes, along with analytics and reporting capabilities.

## Features

### 🔐 Role-Based Access Control
- **Admin Role**: Full access to all features
- **Manager Role**: Limited access based on permissions
- **Support Role**: Read-only access to assigned areas

### 📊 Dashboard Analytics
- Revenue statistics and trends
- Order completion rates
- Product performance metrics
- Customer growth analytics
- Real-time data visualization

### 🛍️ Product Management
- Create, read, update, delete products
- Bulk operations (update, delete, status toggle)
- Inventory management
- Category organization
- Product status management

### 📦 Order Management
- View and manage all orders
- Update order status and payment status
- Add order notes and comments
- Cancel orders with reasons
- Process refunds
- Bulk order operations

### 🚚 Shipment Management
- Create and track shipments
- Assign drivers to shipments
- Update shipment status
- Track delivery progress
- Manage carriers and tracking numbers

### 🎨 Theme Management
- Create and customize themes
- Color scheme management
- Font and layout customization
- Theme activation and deactivation
- Theme duplication and versioning

### 👥 User Management
- Admin user administration
- Role and permission management
- User status management
- Access control configuration

## Architecture

### Domain Layer
```
lib/features/admin/domain/
├── models/
│   ├── admin_user.dart          # Admin user model with roles and permissions
│   └── admin_dashboard_stats.dart # Dashboard statistics model
├── repositories/
│   └── admin_repository.dart    # Abstract repository interface
└── usecases/
    ├── admin_dashboard_usecase.dart    # Dashboard analytics logic
    ├── admin_products_usecase.dart     # Product management logic
    ├── admin_orders_usecase.dart       # Order management logic
    ├── admin_shipments_usecase.dart    # Shipment management logic
    └── admin_themes_usecase.dart      # Theme management logic
```

### Data Layer
```
lib/features/admin/data/
├── repositories/
│   └── firestore_admin_repository.dart # Firebase implementation
└── providers/
    └── admin_providers.dart            # Riverpod state management
```

### Presentation Layer
```
lib/features/admin/presentation/
├── routes/
│   └── admin_routes.dart              # Flutter web routing
├── screens/
│   ├── admin_layout_screen.dart       # Main layout wrapper
│   ├── admin_dashboard_screen.dart    # Dashboard overview
│   ├── admin_products_screen.dart     # Products management
│   ├── admin_orders_screen.dart       # Orders management
│   ├── admin_drivers_screen.dart      # Drivers management
│   ├── admin_themes_screen.dart       # Themes management
│   └── admin_settings_screen.dart     # Admin settings
└── widgets/
    ├── admin_sidebar.dart             # Navigation sidebar
    ├── admin_header.dart              # Section header
    └── stat_card.dart                 # Statistics display
```

## Routing

### Admin Routes
- `/admin` - Main dashboard
- `/admin/orders` - Orders management
- `/admin/products` - Products management
- `/admin/drivers` - Drivers management
- `/admin/themes` - Themes management
- `/admin/settings` - Admin settings

### Route Configuration
```dart
// Add admin routes to your main router
final router = GoRouter(
  routes: [
    ...AdminRoutes.getRoutes(),
    // Other routes...
  ],
);
```

## State Management

### Riverpod Providers
```dart
// Repository providers
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return FirestoreAdminRepository();
});

// Use case providers
final adminDashboardUseCaseProvider = Provider<AdminDashboardUseCase>((ref) {
  final repository = ref.watch(adminRepositoryProvider);
  return AdminDashboardUseCase(repository);
});

// State notifiers
final adminDashboardNotifierProvider = StateNotifierProvider.family<
    AdminDashboardNotifier, 
    AsyncValue<AdminDashboardStats>, 
    String>((ref, tenantId) {
  final useCase = ref.watch(adminDashboardUseCaseProvider);
  return AdminDashboardNotifier(useCase, tenantId);
});
```

## Security

### Firestore Rules
```javascript
// Admin users collection - restricted to admin and manager roles
match /admin_users/{adminUserId} {
  allow read: if isAuthenticated() && 
              (request.auth.uid == resource.data.userId || 
               isAdmin(resource.data.tenantId));
  allow create, update, delete: if isAuthenticated() && 
                               isAdmin(resource.data.tenantId);
}

// Admin analytics collection - restricted to admin and manager roles
match /admin_analytics/{analyticsId} {
  allow read, write: if isAuthenticated() && 
                     isAdmin(resource.data.tenantId);
}

// Admin reports collection - restricted to admin and manager roles
match /admin_reports/{reportId} {
  allow read, write: if isAuthenticated() && 
                     isAdmin(resource.data.tenantId);
}
```

### Permission System
```dart
class AdminUser {
  bool hasPermission(String permission) {
    return permissions.contains(permission) || role == AdminRole.admin;
  }
  
  bool canManageProducts() => hasPermission('manage_products');
  bool canManageOrders() => hasPermission('manage_orders');
  bool canManageShipments() => hasPermission('manage_shipments');
  bool canManageThemes() => hasPermission('manage_themes');
  bool canViewAnalytics() => hasPermission('view_analytics');
}
```

## Usage Examples

### Dashboard Statistics
```dart
class AdminDashboardScreen extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context) {
    final dashboardStats = ref.watch(
      adminDashboardNotifierProvider(_selectedTenantId),
    );
    
    return dashboardStats.when(
      data: (stats) => _buildDashboardContent(stats),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _buildErrorState(error),
    );
  }
}
```

### Product Management
```dart
class AdminProductsScreen extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(
      adminProductsNotifierProvider(_selectedTenantId),
    );
    
    return productsState.when(
      data: (products) => _buildProductsContent(products),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _buildErrorState(error),
    );
  }
}
```

### CRUD Operations
```dart
// Create product
await ref.read(adminProductsNotifierProvider(_tenantId).notifier)
  .createProduct(productData);

// Update product
await ref.read(adminProductsNotifierProvider(_tenantId).notifier)
  .updateProduct(productId, updates);

// Delete product
await ref.read(adminProductsNotifierProvider(_tenantId).notifier)
  .deleteProduct(productId);

// Toggle status
await ref.read(adminProductsNotifierProvider(_tenantId).notifier)
  .toggleProductStatus(productId, isActive);
```

## Dependencies

### Required Packages
```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  go_router: ^12.1.3
  cloud_firestore: ^4.13.6
  firebase_functions: ^4.5.8
```

### Firebase Services
- **Cloud Firestore**: Database for admin data
- **Cloud Functions**: Backend logic for analytics and reports
- **Firebase Auth**: User authentication and role management

## Setup Instructions

### 1. Firebase Configuration
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project
firebase init

# Deploy Firestore rules
firebase deploy --only firestore:rules
```

### 2. Flutter Dependencies
```bash
# Add dependencies to pubspec.yaml
flutter pub add flutter_riverpod go_router cloud_firestore firebase_functions

# Install dependencies
flutter pub get
```

### 3. Firebase Project Setup
```bash
# Create Firestore collections
# - admin_users
# - admin_analytics
# - admin_reports

# Set up security rules
# - Deploy updated firestore.rules
```

### 4. Admin User Creation
```dart
// Create admin user in Firestore
final adminUser = AdminUser(
  id: 'admin_user_id',
  userId: 'firebase_auth_uid',
  tenantId: 'tenant_id',
  role: AdminRole.admin,
  permissions: [
    'manage_products',
    'manage_orders',
    'manage_shipments',
    'manage_themes',
    'view_analytics',
  ],
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

await adminRepository.createAdminUser(adminUser);
```

## Customization

### Theme Customization
```dart
// Customize admin theme colors
final adminTheme = ThemeData(
  primaryColor: Colors.blue[800],
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.light,
  ),
  // Add more theme customizations...
);
```

### Permission Customization
```dart
// Add custom permissions
class AdminUser {
  bool canManageInventory() => hasPermission('manage_inventory');
  bool canViewReports() => hasPermission('view_reports');
  bool canExportData() => hasPermission('export_data');
}
```

### UI Customization
```dart
// Customize sidebar navigation
final navigationItems = [
  {
    'section': 'custom_section',
    'title': 'Custom Section',
    'icon': Icons.custom_icon,
    'route': '/admin/custom',
  },
  // Add more navigation items...
];
```

## Testing

### Unit Tests
```bash
# Run unit tests
flutter test test/features/admin/

# Run specific test file
flutter test test/features/admin/domain/usecases/admin_products_usecase_test.dart
```

### Widget Tests
```bash
# Run widget tests
flutter test test/features/admin/presentation/

# Run specific screen test
flutter test test/features/admin/presentation/screens/admin_dashboard_screen_test.dart
```

### Integration Tests
```bash
# Run integration tests
flutter test integration_test/admin_dashboard_test.dart
```

## Performance Considerations

### Data Pagination
```dart
// Implement pagination for large datasets
Future<List<Map<String, dynamic>>> getProducts(
  String tenantId, {
  int? limit,
  DocumentSnapshot? lastDocument,
}) async {
  Query query = _firestore
      .collection('products')
      .where('tenantId', isEqualTo: tenantId)
      .orderBy('createdAt', descending: true);

  if (limit != null) {
    query = query.limit(limit);
  }

  if (lastDocument != null) {
    query = query.startAfterDocument(lastDocument);
  }

  final querySnapshot = await query.get();
  return querySnapshot.docs
      .map((doc) => {'id': doc.id, ...doc.data()})
      .toList();
}
```

### Caching Strategy
```dart
// Implement caching for frequently accessed data
final cachedProductsProvider = FutureProvider.family<
    List<Map<String, dynamic>>, 
    String>((ref, tenantId) async {
  // Check cache first
  final cached = ref.read(productsCacheProvider);
  if (cached.containsKey(tenantId)) {
    return cached[tenantId]!;
  }
  
  // Fetch from repository
  final products = await ref.read(adminRepositoryProvider)
      .getProducts(tenantId);
  
  // Update cache
  ref.read(productsCacheProvider.notifier).update(tenantId, products);
  return products;
});
```

## Troubleshooting

### Common Issues

#### 1. Permission Denied Errors
```dart
// Check if user has admin role
final adminUser = await ref.read(adminRepositoryProvider)
    .getAdminUser(userId, tenantId);

if (adminUser == null || !adminUser.hasPermission('manage_products')) {
  throw Exception('Insufficient permissions');
}
```

#### 2. Firestore Connection Issues
```dart
// Ensure Firebase is initialized
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Check Firestore connection
try {
  await FirebaseFirestore.instance.collection('test').get();
} catch (e) {
  print('Firestore connection failed: $e');
}
```

#### 3. State Management Issues
```dart
// Refresh provider state
ref.refresh(adminProductsNotifierProvider(_tenantId));

// Invalidate cache
ref.invalidate(productsCacheProvider);
```

### Debug Mode
```dart
// Enable debug logging
if (kDebugMode) {
  print('Admin operation: $operation');
  print('User permissions: ${adminUser.permissions}');
  print('Tenant ID: $tenantId');
}
```

## Future Enhancements

### Planned Features
- [ ] Real-time notifications for admin actions
- [ ] Advanced analytics and reporting
- [ ] Bulk import/export functionality
- [ ] Multi-language support
- [ ] Mobile-responsive design improvements
- [ ] Advanced search and filtering
- [ ] Audit logging for all admin actions
- [ ] Integration with external analytics tools

### Performance Improvements
- [ ] Implement virtual scrolling for large lists
- [ ] Add data compression for analytics
- [ ] Optimize Firestore queries
- [ ] Implement offline-first architecture
- [ ] Add background sync capabilities

## Contributing

### Development Guidelines
1. Follow the existing code structure and patterns
2. Add comprehensive tests for new features
3. Update documentation for any API changes
4. Ensure proper error handling and validation
5. Follow Flutter best practices and conventions

### Code Review Checklist
- [ ] Code follows project structure
- [ ] Tests are included and passing
- [ ] Documentation is updated
- [ ] Error handling is implemented
- [ ] Performance considerations are addressed
- [ ] Security rules are updated if needed

## Support

### Getting Help
- Check the troubleshooting section above
- Review Firebase documentation
- Consult Flutter documentation
- Open an issue in the project repository

### Resources
- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Documentation](https://docs.flutter.dev/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Go Router Documentation](https://gorouter.dev/)

---

**Note**: This admin dashboard is designed for multi-tenant ecommerce applications. Ensure proper tenant isolation and security measures are in place before deploying to production.
