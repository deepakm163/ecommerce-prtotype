import '../models/cart.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

abstract class CartRepository {
  // Cart operations
  Future<Cart?> getCart(String userId, String tenantId);
  Future<Cart> createCart(String userId, String tenantId);
  Future<void> updateCart(Cart cart);
  Future<void> deleteCart(String cartId);
  Future<void> clearCart(String userId, String tenantId);

  // Cart item operations
  Future<void> addItemToCart(String userId, String tenantId, CartItem item);
  Future<void> updateCartItem(String userId, String tenantId, String itemId, int quantity);
  Future<void> removeItemFromCart(String userId, String tenantId, String itemId);
  Future<void> removeProductFromCart(String userId, String tenantId, String productId, [String? variantId]);

  // Cart calculations
  Future<Cart> calculateCartTotals(Cart cart, {double taxRate = 0.0, double discountAmount = 0.0});
  
  // Order operations
  Future<String> createOrder(Order order);
  Future<Order?> getOrder(String orderId);
  Future<List<Order>> getUserOrders(String userId, String tenantId);
  Future<void> updateOrderStatus(String orderId, OrderStatus status);
  Future<void> updatePaymentStatus(String orderId, PaymentStatus status);
  Future<void> updateOrderTracking(String orderId, String trackingNumber);
  Future<void> cancelOrder(String orderId);

  // Payment operations
  Future<String> createPaymentIntent(String orderId, double amount, String currency);
  Future<void> confirmPayment(String orderId, String paymentIntentId);
  Future<void> refundOrder(String orderId, {double? amount});

  // Analytics
  Future<int> getCartItemCount(String userId, String tenantId);
  Future<List<Order>> getOrdersByStatus(String tenantId, OrderStatus status);
  Future<Map<String, int>> getOrderStatusCounts(String tenantId);
}
