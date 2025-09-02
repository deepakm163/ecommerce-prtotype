import 'package:flutter/material.dart';
import '../repositories/admin_repository.dart';

class AdminOrdersUseCase {
  final AdminRepository _repository;

  AdminOrdersUseCase(this._repository);

  Future<List<Map<String, dynamic>>> getOrders(String tenantId, {
    int? limit,
    DocumentSnapshot? lastDocument,
    String? status,
    String? customerId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await _repository.getOrders(
      tenantId,
      limit: limit,
      lastDocument: lastDocument,
      status: status,
      customerId: customerId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<Map<String, dynamic>?> getOrder(String orderId, String tenantId) async {
    return await _repository.getOrder(orderId, tenantId);
  }

  Future<void> updateOrderStatus(String orderId, String tenantId, String status) async {
    _validateOrderStatus(status);
    await _repository.updateOrderStatus(orderId, tenantId, status);
  }

  Future<void> updateOrderPaymentStatus(String orderId, String tenantId, String paymentStatus) async {
    _validatePaymentStatus(paymentStatus);
    await _repository.updateOrderPaymentStatus(orderId, tenantId, paymentStatus);
  }

  Future<void> addOrderNote(String orderId, String tenantId, String note) async {
    if (note.trim().isEmpty) {
      throw ArgumentError('Note cannot be empty');
    }
    await _repository.addOrderNote(orderId, tenantId, note);
  }

  Future<void> cancelOrder(String orderId, String tenantId, String reason) async {
    if (reason.trim().isEmpty) {
      throw ArgumentError('Cancellation reason is required');
    }
    await _repository.cancelOrder(orderId, tenantId, reason);
  }

  Future<void> refundOrder(String orderId, String tenantId, double amount, String reason) async {
    if (amount <= 0) {
      throw ArgumentError('Refund amount must be positive');
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError('Refund reason is required');
    }
    await _repository.refundOrder(orderId, tenantId, amount, reason);
  }

  Future<void> bulkUpdateOrderStatus(List<String> orderIds, String tenantId, String status) async {
    _validateOrderStatus(status);
    for (final orderId in orderIds) {
      await _repository.updateOrderStatus(orderId, tenantId, status);
    }
  }

  Future<void> bulkUpdatePaymentStatus(List<String> orderIds, String tenantId, String paymentStatus) async {
    _validatePaymentStatus(paymentStatus);
    for (final orderId in orderIds) {
      await _repository.updateOrderPaymentStatus(orderId, tenantId, paymentStatus);
    }
  }

  // Validation methods
  void _validateOrderStatus(String status) {
    final validStatuses = [
      'pending',
      'confirmed',
      'processing',
      'shipped',
      'delivered',
      'cancelled',
      'returned',
      'refunded',
    ];
    
    if (!validStatuses.contains(status.toLowerCase())) {
      throw ArgumentError('Invalid order status: $status');
    }
  }

  void _validatePaymentStatus(String paymentStatus) {
    final validPaymentStatuses = [
      'pending',
      'paid',
      'failed',
      'refunded',
      'partially_refunded',
      'cancelled',
    ];
    
    if (!validPaymentStatuses.contains(paymentStatus.toLowerCase())) {
      throw ArgumentError('Invalid payment status: $paymentStatus');
    }
  }

  // Helper methods
  String getOrderStatusDisplay(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'processing':
        return 'Processing';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      case 'returned':
        return 'Returned';
      case 'refunded':
        return 'Refunded';
      default:
        return status;
    }
  }

  String getPaymentStatusDisplay(String paymentStatus) {
    switch (paymentStatus.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'paid':
        return 'Paid';
      case 'failed':
        return 'Failed';
      case 'refunded':
        return 'Refunded';
      case 'partially_refunded':
        return 'Partially Refunded';
      case 'cancelled':
        return 'Cancelled';
      default:
        return paymentStatus;
    }
  }

  Color getOrderStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'processing':
        return Colors.indigo;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'returned':
        return Colors.red;
      case 'refunded':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Color getPaymentStatusColor(String paymentStatus) {
    switch (paymentStatus.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.grey;
      case 'partially_refunded':
        return Colors.amber;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  bool canUpdateOrderStatus(String currentStatus, String newStatus) {
    // Define valid status transitions
    final validTransitions = {
      'pending': ['confirmed', 'cancelled'],
      'confirmed': ['processing', 'cancelled'],
      'processing': ['shipped', 'cancelled'],
      'shipped': ['delivered', 'returned'],
      'delivered': ['returned'],
      'cancelled': [],
      'returned': ['refunded'],
      'refunded': [],
    };

    final current = currentStatus.toLowerCase();
    final newStatusLower = newStatus.toLowerCase();
    
    return validTransitions[current]?.contains(newStatusLower) ?? false;
  }

  bool canCancelOrder(String status) {
    final cancellableStatuses = ['pending', 'confirmed', 'processing'];
    return cancellableStatuses.contains(status.toLowerCase());
  }

  bool canRefundOrder(String status, String paymentStatus) {
    final refundableStatuses = ['delivered', 'returned'];
    final refundablePaymentStatuses = ['paid', 'partially_refunded'];
    
    return refundableStatuses.contains(status.toLowerCase()) &&
           refundablePaymentStatuses.contains(paymentStatus.toLowerCase());
  }

  String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
