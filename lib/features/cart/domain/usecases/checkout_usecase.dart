import '../models/cart.dart';
import '../models/order.dart';
import '../repositories/cart_repository.dart';

class CheckoutUseCase {
  final CartRepository repository;

  CheckoutUseCase(this.repository);

  Future<Order> call({
    required String userId,
    required String tenantId,
    required double taxRate,
    double discountAmount = 0.0,
    double shippingCost = 0.0,
    DeliverySlot? deliverySlot,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      // Get user's cart
      final cart = await repository.getCart(userId, tenantId);
      if (cart == null || cart.isEmpty) {
        throw Exception('Cart is empty');
      }

      // Calculate final totals
      final finalCart = await repository.calculateCartTotals(
        cart,
        taxRate: taxRate,
        discountAmount: discountAmount,
      );

      // Create order totals
      final orderTotals = OrderTotals(
        subtotal: finalCart.subtotal,
        tax: finalCart.tax,
        discount: finalCart.discount,
        shipping: shippingCost,
        total: finalCart.total + shippingCost,
        currency: finalCart.currency,
      );

      // Create order
      final order = Order(
        id: '', // Will be set by repository
        userId: userId,
        tenantId: tenantId,
        items: finalCart.items,
        status: OrderStatus.pending,
        totals: orderTotals,
        paymentStatus: PaymentStatus.pending,
        deliverySlot: deliverySlot,
        metadata: metadata,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save order
      final orderId = await repository.createOrder(order);
      final createdOrder = order.copyWith(id: orderId);

      // Clear cart after successful order creation
      await repository.clearCart(userId, tenantId);

      return createdOrder;
    } catch (e) {
      throw Exception('Failed to checkout: $e');
    }
  }
}
