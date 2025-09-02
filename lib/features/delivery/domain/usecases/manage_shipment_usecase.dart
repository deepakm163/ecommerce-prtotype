import '../models/shipment.dart';
import '../repositories/delivery_repository.dart';

class ManageShipmentUseCase {
  final DeliveryRepository repository;

  ManageShipmentUseCase(this.repository);

  Future<String> createShipment({
    required String orderId,
    required Location pickupLocation,
    required Location dropoffLocation,
    String? trackingNumber,
    String? notes,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      final shipment = Shipment(
        id: '', // Will be set by repository
        orderId: orderId,
        driverId: null,
        status: ShipmentStatus.pending,
        pickupLocation: pickupLocation,
        dropoffLocation: dropoffLocation,
        startedAt: null,
        deliveredAt: null,
        trackingNumber: trackingNumber,
        notes: notes,
        metadata: metadata,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      return await repository.createShipment(shipment);
    } catch (e) {
      throw Exception('Failed to create shipment: $e');
    }
  }

  Future<void> assignDriver(String shipmentId, String driverId) async {
    try {
      final shipment = await repository.getShipment(shipmentId);
      if (shipment == null) {
        throw Exception('Shipment not found');
      }

      if (!shipment.canBeAssigned) {
        throw Exception('Shipment cannot be assigned in current status');
      }

      await repository.assignDriver(shipmentId, driverId);
    } catch (e) {
      throw Exception('Failed to assign driver: $e');
    }
  }

  Future<void> updateShipmentStatus(String shipmentId, ShipmentStatus status) async {
    try {
      final shipment = await repository.getShipment(shipmentId);
      if (shipment == null) {
        throw Exception('Shipment not found');
      }

      // Validate status transition
      if (!_isValidStatusTransition(shipment.status, status)) {
        throw Exception('Invalid status transition from ${shipment.status} to $status');
      }

      await repository.updateShipmentStatus(shipmentId, status);
    } catch (e) {
      throw Exception('Failed to update shipment status: $e');
    }
  }

  Future<void> pickupShipment(String shipmentId) async {
    try {
      await updateShipmentStatus(shipmentId, ShipmentStatus.pickedUp);
    } catch (e) {
      throw Exception('Failed to pickup shipment: $e');
    }
  }

  Future<void> startTransit(String shipmentId) async {
    try {
      await updateShipmentStatus(shipmentId, ShipmentStatus.inTransit);
    } catch (e) {
      throw Exception('Failed to start transit: $e');
    }
  }

  Future<void> deliverShipment(String shipmentId) async {
    try {
      await updateShipmentStatus(shipmentId, ShipmentStatus.delivered);
    } catch (e) {
      throw Exception('Failed to deliver shipment: $e');
    }
  }

  Future<void> cancelShipment(String shipmentId) async {
    try {
      await updateShipmentStatus(shipmentId, ShipmentStatus.cancelled);
    } catch (e) {
      throw Exception('Failed to cancel shipment: $e');
    }
  }

  Future<void> failShipment(String shipmentId) async {
    try {
      await updateShipmentStatus(shipmentId, ShipmentStatus.failed);
    } catch (e) {
      throw Exception('Failed to mark shipment as failed: $e');
    }
  }

  Future<Shipment?> getShipment(String shipmentId) async {
    try {
      return await repository.getShipment(shipmentId);
    } catch (e) {
      throw Exception('Failed to get shipment: $e');
    }
  }

  Future<Shipment?> getShipmentByOrderId(String orderId) async {
    try {
      return await repository.getShipmentByOrderId(orderId);
    } catch (e) {
      throw Exception('Failed to get shipment by order ID: $e');
    }
  }

  Future<List<Shipment>> getShipmentsByDriver(String driverId) async {
    try {
      return await repository.getShipmentsByDriver(driverId);
    } catch (e) {
      throw Exception('Failed to get shipments by driver: $e');
    }
  }

  Future<List<Shipment>> getShipmentsByStatus(ShipmentStatus status) async {
    try {
      return await repository.getShipmentsByStatus(status);
    } catch (e) {
      throw Exception('Failed to get shipments by status: $e');
    }
  }

  Future<void> updateShipment(Shipment shipment) async {
    try {
      await repository.updateShipment(shipment);
    } catch (e) {
      throw Exception('Failed to update shipment: $e');
    }
  }

  // Helper method to validate status transitions
  bool _isValidStatusTransition(ShipmentStatus currentStatus, ShipmentStatus newStatus) {
    switch (currentStatus) {
      case ShipmentStatus.pending:
        return newStatus == ShipmentStatus.assigned || 
               newStatus == ShipmentStatus.cancelled;
      case ShipmentStatus.assigned:
        return newStatus == ShipmentStatus.pickedUp || 
               newStatus == ShipmentStatus.cancelled ||
               newStatus == ShipmentStatus.failed;
      case ShipmentStatus.pickedUp:
        return newStatus == ShipmentStatus.inTransit || 
               newStatus == ShipmentStatus.failed;
      case ShipmentStatus.inTransit:
        return newStatus == ShipmentStatus.delivered || 
               newStatus == ShipmentStatus.failed;
      case ShipmentStatus.delivered:
        return false; // Cannot transition from delivered
      case ShipmentStatus.failed:
        return newStatus == ShipmentStatus.assigned; // Can reassign after failure
      case ShipmentStatus.cancelled:
        return false; // Cannot transition from cancelled
    }
  }

  // Helper method to get status display name
  String getStatusDisplayName(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return 'Pending';
      case ShipmentStatus.assigned:
        return 'Assigned';
      case ShipmentStatus.pickedUp:
        return 'Picked Up';
      case ShipmentStatus.inTransit:
        return 'In Transit';
      case ShipmentStatus.delivered:
        return 'Delivered';
      case ShipmentStatus.failed:
        return 'Failed';
      case ShipmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  // Helper method to get status color
  String getStatusColor(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return '#FFA500'; // Orange
      case ShipmentStatus.assigned:
        return '#2196F3'; // Blue
      case ShipmentStatus.pickedUp:
        return '#9C27B0'; // Purple
      case ShipmentStatus.inTransit:
        return '#FF9800'; // Deep Orange
      case ShipmentStatus.delivered:
        return '#4CAF50'; // Green
      case ShipmentStatus.failed:
        return '#F44336'; // Red
      case ShipmentStatus.cancelled:
        return '#9E9E9E'; // Grey
    }
  }
}
