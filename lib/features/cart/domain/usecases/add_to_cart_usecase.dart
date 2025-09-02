import '../models/cart_item.dart';
import '../repositories/cart_repository.dart';

class AddToCartUseCase {
  final CartRepository repository;

  AddToCartUseCase(this.repository);

  Future<void> call({
    required String userId,
    required String tenantId,
    required String productId,
    String? variantId,
    required String productName,
    String? variantName,
    required double price,
    required int quantity,
    required String currency,
    String? imageUrl,
    Map<String, dynamic> attributes = const {},
  }) async {
    try {
      // Validate input
      if (quantity <= 0) {
        throw Exception('Quantity must be greater than 0');
      }

      if (price < 0) {
        throw Exception('Price cannot be negative');
      }

      // Create cart item
      final cartItem = CartItem(
        id: '', // Will be set by repository
        productId: productId,
        variantId: variantId,
        productName: productName,
        variantName: variantName,
        price: price,
        quantity: quantity,
        currency: currency,
        imageUrl: imageUrl,
        attributes: attributes,
        addedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Add to cart
      await repository.addItemToCart(userId, tenantId, cartItem);
    } catch (e) {
      throw Exception('Failed to add item to cart: $e');
    }
  }
}
