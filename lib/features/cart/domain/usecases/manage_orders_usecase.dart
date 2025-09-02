import '../models/order.dart';
import '../repositories/cart_repository.dart';

class ManageOrdersUseCase {
  final CartRepository repository;

  ManageOrdersUseCase(this.repository);

  Future<Order?> getOrder(String orderId) async {
    try {
      return await repository.getOrder(orderId);
    } catch (e) {
      throw Exception('Failed to get order: $e');
    }
  }

  Future<List<Order>> getUserOrders(String userId, String tenantId) async {
    try {
      return await repository.getUserOrders(userId, tenantId);
    } catch (e) {
      throw Exception('Failed to get user orders: $e');
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await repository.updateOrderStatus(orderId, status);
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  Future<void> updatePaymentStatus(String orderId, PaymentStatus status) async {
    try {
      await repository.updatePaymentStatus(orderId, status);
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }

  Future<void> updateOrderTracking(String orderId, String trackingNumber) async {
    try {
      if (trackingNumber.trim().isEmpty) {
        throw Exception('Tracking number cannot be empty');
      }
      await repository.updateOrderTracking(orderId, trackingNumber);
    } catch (e) {
      throw Exception('Failed to update order tracking: $e');
    }
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      final order = await repository.getOrder(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      if (!order.canBeCancelled) {
        throw Exception('Order cannot be cancelled in current status');
      }

      await repository.cancelOrder(orderId);
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  Future<List<Order>> getOrdersByStatus(String tenantId, OrderStatus status) async {
    try {
      return await repository.getOrdersByStatus(tenantId, status);
    } catch (e) {
      throw Exception('Failed to get orders by status: $e');
    }
  }

  Future<Map<String, int>> getOrderStatusCounts(String tenantId) async {
    try {
      return await repository.getOrderStatusCounts(tenantId);
    } catch (e) {
      throw Exception('Failed to get order status counts: $e');
    }
  }

  // Helper method to get order status display name
  String getOrderStatusDisplayName(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.refunded:
        return 'Refunded';
    }
  }

  // Helper method to get payment status display name
  String getPaymentStatusDisplayName(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
      case PaymentStatus.partiallyRefunded:
        return 'Partially Refunded';
    }
  }
}
