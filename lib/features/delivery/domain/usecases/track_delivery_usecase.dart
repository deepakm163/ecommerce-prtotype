import '../models/shipment.dart';
import '../models/driver_location.dart';
import '../models/tracking_token.dart';
import '../repositories/delivery_repository.dart';

class TrackDeliveryUseCase {
  final DeliveryRepository repository;

  TrackDeliveryUseCase(this.repository);

  Future<TrackingToken> createTrackingToken(String orderId, {Duration? expiryDuration}) async {
    try {
      // Check if token already exists for this order
      final existingToken = await repository.getTrackingTokenByOrderId(orderId);
      if (existingToken != null && existingToken.isValid) {
        return existingToken;
      }

      // Create new tracking token
      final token = TrackingToken.createForOrder(orderId, expiryDuration: expiryDuration);
      await repository.createTrackingToken(token);
      
      return token;
    } catch (e) {
      throw Exception('Failed to create tracking token: $e');
    }
  }

  Future<Shipment?> trackByToken(String token) async {
    try {
      final trackingToken = await repository.getTrackingToken(token);
      if (trackingToken == null || !trackingToken.isValid) {
        return null;
      }

      return await repository.getShipmentByOrderId(trackingToken.orderId);
    } catch (e) {
      throw Exception('Failed to track by token: $e');
    }
  }

  Future<Shipment?> trackByOrderId(String orderId) async {
    try {
      return await repository.getShipmentByOrderId(orderId);
    } catch (e) {
      throw Exception('Failed to track by order ID: $e');
    }
  }

  Future<DriverLocation?> getDriverLocation(String driverId) async {
    try {
      return await repository.getDriverLocation(driverId);
    } catch (e) {
      throw Exception('Failed to get driver location: $e');
    }
  }

  Future<List<DriverLocation>> getDriverLocationHistory(String driverId, {int limit = 50}) async {
    try {
      return await repository.getDriverLocationHistory(driverId, limit: limit);
    } catch (e) {
      throw Exception('Failed to get driver location history: $e');
    }
  }

  // Real-time tracking streams
  Stream<Shipment> watchShipment(String shipmentId) {
    return repository.watchShipment(shipmentId);
  }

  Stream<DriverLocation> watchDriverLocation(String driverId) {
    return repository.watchDriverLocation(driverId);
  }

  Stream<List<DriverLocation>> watchActiveDriverLocations() {
    return repository.watchActiveDriverLocations();
  }

  // Helper method to get tracking URL
  String getTrackingUrl(String token) {
    return 'https://yourapp.com/track/$token';
  }

  // Helper method to validate tracking token
  bool isValidTrackingToken(TrackingToken token) {
    return token.isValid;
  }

  // Helper method to get estimated delivery time
  Duration? getEstimatedDeliveryTime(DriverLocation driverLocation, Location destination) {
    return driverLocation.estimatedTimeTo(destination.lat, destination.lng);
  }

  // Helper method to get distance to destination
  double getDistanceToDestination(DriverLocation driverLocation, Location destination) {
    return driverLocation.distanceTo(destination.lat, destination.lng);
  }
}
