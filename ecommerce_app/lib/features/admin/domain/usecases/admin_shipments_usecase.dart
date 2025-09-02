import 'package:flutter/material.dart';
import '../repositories/admin_repository.dart';

class AdminShipmentsUseCase {
  final AdminRepository _repository;

  AdminShipmentsUseCase(this._repository);

  Future<List<Map<String, dynamic>>> getShipments(String tenantId, {
    int? limit,
    DocumentSnapshot? lastDocument,
    String? status,
    String? orderId,
  }) async {
    return await _repository.getShipments(
      tenantId,
      limit: limit,
      lastDocument: lastDocument,
      status: status,
      orderId: orderId,
    );
  }

  Future<Map<String, dynamic>?> getShipment(String shipmentId, String tenantId) async {
    return await _repository.getShipment(shipmentId, tenantId);
  }

  Future<void> createShipment(Map<String, dynamic> shipmentData, String tenantId) async {
    _validateShipmentData(shipmentData);
    
    final enrichedData = {
      ...shipmentData,
      'tenantId': tenantId,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'status': shipmentData['status'] ?? 'pending',
      'trackingNumber': shipmentData['trackingNumber'] ?? _generateTrackingNumber(),
    };

    await _repository.createShipment(enrichedData, tenantId);
  }

  Future<void> updateShipmentStatus(String shipmentId, String tenantId, String status) async {
    _validateShipmentStatus(status);
    await _repository.updateShipmentStatus(shipmentId, tenantId, status);
  }

  Future<void> updateShipmentTracking(String shipmentId, String tenantId, String trackingNumber, String carrier) async {
    if (trackingNumber.trim().isEmpty) {
      throw ArgumentError('Tracking number cannot be empty');
    }
    if (carrier.trim().isEmpty) {
      throw ArgumentError('Carrier cannot be empty');
    }
    
    await _repository.updateShipmentTracking(shipmentId, tenantId, trackingNumber, carrier);
  }

  Future<void> assignDriverToShipment(String shipmentId, String tenantId, String driverId) async {
    if (driverId.trim().isEmpty) {
      throw ArgumentError('Driver ID cannot be empty');
    }
    
    await _repository.assignDriverToShipment(shipmentId, tenantId, driverId);
  }

  Future<void> deleteShipment(String shipmentId, String tenantId) async {
    await _repository.deleteShipment(shipmentId, tenantId);
  }

  Future<void> bulkUpdateShipmentStatus(List<String> shipmentIds, String tenantId, String status) async {
    _validateShipmentStatus(status);
    for (final shipmentId in shipmentIds) {
      await _repository.updateShipmentStatus(shipmentId, tenantId, status);
    }
  }

  Future<void> bulkAssignDriver(List<String> shipmentIds, String tenantId, String driverId) async {
    if (driverId.trim().isEmpty) {
      throw ArgumentError('Driver ID cannot be empty');
    }
    
    for (final shipmentId in shipmentIds) {
      await _repository.assignDriverToShipment(shipmentId, tenantId, driverId);
    }
  }

  // Validation methods
  void _validateShipmentData(Map<String, dynamic> shipmentData) {
    final requiredFields = ['orderId', 'carrier'];
    
    for (final field in requiredFields) {
      if (shipmentData[field] == null || shipmentData[field].toString().trim().isEmpty) {
        throw ArgumentError('$field is required');
      }
    }
  }

  void _validateShipmentStatus(String status) {
    final validStatuses = [
      'pending',
      'confirmed',
      'in_transit',
      'out_for_delivery',
      'delivered',
      'failed',
      'returned',
      'cancelled',
    ];
    
    if (!validStatuses.contains(status.toLowerCase())) {
      throw ArgumentError('Invalid shipment status: $status');
    }
  }

  // Helper methods
  String _generateTrackingNumber() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 10000).toString().padLeft(4, '0');
    return 'TRK$timestamp$random';
  }

  String getShipmentStatusDisplay(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'in_transit':
        return 'In Transit';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'failed':
        return 'Failed';
      case 'returned':
        return 'Returned';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Color getShipmentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'in_transit':
        return Colors.indigo;
      case 'out_for_delivery':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'returned':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  bool canUpdateShipmentStatus(String currentStatus, String newStatus) {
    // Define valid status transitions
    final validTransitions = {
      'pending': ['confirmed', 'cancelled'],
      'confirmed': ['in_transit', 'cancelled'],
      'in_transit': ['out_for_delivery', 'returned'],
      'out_for_delivery': ['delivered', 'failed', 'returned'],
      'delivered': ['returned'],
      'failed': ['returned'],
      'returned': [],
      'cancelled': [],
    };

    final current = currentStatus.toLowerCase();
    final newStatusLower = newStatus.toLowerCase();
    
    return validTransitions[current]?.contains(newStatusLower) ?? false;
  }

  bool canAssignDriver(String status) {
    final assignableStatuses = ['pending', 'confirmed'];
    return assignableStatuses.contains(status.toLowerCase());
  }

  bool canUpdateTracking(String status) {
    final trackableStatuses = ['confirmed', 'in_transit', 'out_for_delivery'];
    return trackableStatuses.contains(status.toLowerCase());
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String getEstimatedDeliveryDate(DateTime shippedDate, int estimatedDays) {
    final deliveryDate = shippedDate.add(Duration(days: estimatedDays));
    return formatDate(deliveryDate);
  }

  bool isDelayed(DateTime estimatedDate, DateTime? actualDate) {
    if (actualDate == null) {
      return DateTime.now().isAfter(estimatedDate);
    }
    return actualDate.isAfter(estimatedDate);
  }
}
