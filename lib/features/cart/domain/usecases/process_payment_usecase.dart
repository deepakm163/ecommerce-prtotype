import '../models/order.dart';
import '../repositories/cart_repository.dart';

class ProcessPaymentUseCase {
  final CartRepository repository;

  ProcessPaymentUseCase(this.repository);

  Future<String> createPaymentIntent({
    required String orderId,
    required double amount,
    required String currency,
  }) async {
    try {
      // Validate order exists and is in correct state
      final order = await repository.getOrder(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      if (order.paymentStatus != PaymentStatus.pending) {
        throw Exception('Order payment is not in pending state');
      }

      if (order.status != OrderStatus.pending) {
        throw Exception('Order is not in pending state');
      }

      // Create payment intent
      final paymentIntentId = await repository.createPaymentIntent(
        orderId,
        amount,
        currency,
      );

      return paymentIntentId;
    } catch (e) {
      throw Exception('Failed to create payment intent: $e');
    }
  }

  Future<void> confirmPayment({
    required String orderId,
    required String paymentIntentId,
  }) async {
    try {
      // Validate order exists
      final order = await repository.getOrder(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      if (order.paymentIntentId != paymentIntentId) {
        throw Exception('Payment intent ID mismatch');
      }

      // Confirm payment
      await repository.confirmPayment(orderId, paymentIntentId);
    } catch (e) {
      throw Exception('Failed to confirm payment: $e');
    }
  }

  Future<void> refundOrder({
    required String orderId,
    double? amount,
  }) async {
    try {
      // Validate order exists and is paid
      final order = await repository.getOrder(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      if (order.paymentStatus != PaymentStatus.paid) {
        throw Exception('Order is not paid');
      }

      // Process refund
      await repository.refundOrder(orderId, amount: amount);
    } catch (e) {
      throw Exception('Failed to refund order: $e');
    }
  }
}
