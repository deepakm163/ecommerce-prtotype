import '../models/product.dart';
import '../repositories/catalog_repository.dart';

class GetProductsUseCase {
  final CatalogRepository repository;

  GetProductsUseCase(this.repository);

  Future<List<Product>> call({
    required String tenantId,
    String? categoryId,
    int? limit,
    DocumentSnapshot? lastDocument,
    String? searchQuery,
    bool featuredOnly = false,
    String? sortBy,
    bool ascending = true,
  }) async {
    try {
      List<Product> products;
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        products = await repository.searchProducts(tenantId, searchQuery);
      } else if (featuredOnly) {
        products = await repository.getFeaturedProducts(tenantId);
      } else if (categoryId != null) {
        products = await repository.getProductsByCategory(tenantId, categoryId);
      } else {
        products = await repository.getProducts(
          tenantId,
          categoryId: categoryId,
          limit: limit,
          lastDocument: lastDocument,
        );
      }

      // Apply sorting if specified
      if (sortBy != null) {
        products = _sortProducts(products, sortBy, ascending);
      }

      return products;
    } catch (e) {
      throw Exception('Failed to get products: $e');
    }
  }

  List<Product> _sortProducts(List<Product> products, String sortBy, bool ascending) {
    switch (sortBy) {
      case 'name':
        products.sort((a, b) => ascending 
          ? a.name.compareTo(b.name) 
          : b.name.compareTo(a.name));
        break;
      case 'price':
        products.sort((a, b) => ascending 
          ? a.price.compareTo(b.price) 
          : b.price.compareTo(a.price));
        break;
      case 'createdAt':
        products.sort((a, b) => ascending 
          ? a.createdAt.compareTo(b.createdAt) 
          : b.createdAt.compareTo(a.createdAt));
        break;
      case 'sortOrder':
        products.sort((a, b) => ascending 
          ? a.sortOrder.compareTo(b.sortOrder) 
          : b.sortOrder.compareTo(a.sortOrder));
        break;
      default:
        // Default sorting by sortOrder
        products.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
    return products;
  }
}
