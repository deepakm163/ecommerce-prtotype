import '../models/cart.dart';
import '../repositories/cart_repository.dart';

class ManageCartUseCase {
  final CartRepository repository;

  ManageCartUseCase(this.repository);

  Future<Cart> getCart(String userId, String tenantId) async {
    try {
      final cart = await repository.getCart(userId, tenantId);
      if (cart == null) {
        return await repository.createCart(userId, tenantId);
      }
      return cart;
    } catch (e) {
      throw Exception('Failed to get cart: $e');
    }
  }

  Future<void> updateItemQuantity({
    required String userId,
    required String tenantId,
    required String itemId,
    required int quantity,
  }) async {
    try {
      if (quantity < 0) {
        throw Exception('Quantity cannot be negative');
      }

      await repository.updateCartItem(userId, tenantId, itemId, quantity);
    } catch (e) {
      throw Exception('Failed to update item quantity: $e');
    }
  }

  Future<void> removeItem({
    required String userId,
    required String tenantId,
    required String itemId,
  }) async {
    try {
      await repository.removeItemFromCart(userId, tenantId, itemId);
    } catch (e) {
      throw Exception('Failed to remove item: $e');
    }
  }

  Future<void> removeProduct({
    required String userId,
    required String tenantId,
    required String productId,
    String? variantId,
  }) async {
    try {
      await repository.removeProductFromCart(userId, tenantId, productId, variantId);
    } catch (e) {
      throw Exception('Failed to remove product: $e');
    }
  }

  Future<void> clearCart(String userId, String tenantId) async {
    try {
      await repository.clearCart(userId, tenantId);
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  Future<Cart> recalculateCart({
    required String userId,
    required String tenantId,
    double taxRate = 0.0,
    double discountAmount = 0.0,
  }) async {
    try {
      final cart = await getCart(userId, tenantId);
      final recalculatedCart = await repository.calculateCartTotals(
        cart,
        taxRate: taxRate,
        discountAmount: discountAmount,
      );
      await repository.updateCart(recalculatedCart);
      return recalculatedCart;
    } catch (e) {
      throw Exception('Failed to recalculate cart: $e');
    }
  }

  Future<int> getCartItemCount(String userId, String tenantId) async {
    try {
      return await repository.getCartItemCount(userId, tenantId);
    } catch (e) {
      throw Exception('Failed to get cart item count: $e');
    }
  }
}
