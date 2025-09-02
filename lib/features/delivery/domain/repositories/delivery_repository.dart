import '../models/shipment.dart';
import '../models/driver_location.dart';
import '../models/tracking_token.dart';

abstract class DeliveryRepository {
  // Shipment operations
  Future<String> createShipment(Shipment shipment);
  Future<Shipment?> getShipment(String shipmentId);
  Future<Shipment?> getShipmentByOrderId(String orderId);
  Future<List<Shipment>> getShipmentsByDriver(String driverId);
  Future<List<Shipment>> getShipmentsByStatus(ShipmentStatus status);
  Future<void> updateShipmentStatus(String shipmentId, ShipmentStatus status);
  Future<void> assignDriver(String shipmentId, String driverId);
  Future<void> updateShipment(Shipment shipment);

  // Driver location operations
  Future<void> updateDriverLocation(DriverLocation location);
  Future<DriverLocation?> getDriverLocation(String driverId);
  Future<List<DriverLocation>> getDriverLocationHistory(String driverId, {int limit = 50});
  Future<List<DriverLocation>> getActiveDriverLocations();
  Future<void> setDriverActive(String driverId, bool isActive);

  // Tracking token operations
  Future<String> createTrackingToken(TrackingToken token);
  Future<TrackingToken?> getTrackingToken(String token);
  Future<TrackingToken?> getTrackingTokenByOrderId(String orderId);
  Future<void> updateTrackingToken(TrackingToken token);
  Future<void> deactivateTrackingToken(String token);
  Future<List<TrackingToken>> getExpiredTokens();

  // Real-time tracking
  Stream<Shipment> watchShipment(String shipmentId);
  Stream<DriverLocation> watchDriverLocation(String driverId);
  Stream<List<DriverLocation>> watchActiveDriverLocations();

  // Analytics and reporting
  Future<Map<String, int>> getShipmentStatusCounts();
  Future<List<Shipment>> getDeliveriesByDateRange(DateTime startDate, DateTime endDate);
  Future<double> getAverageDeliveryTime();
  Future<List<Shipment>> getDelayedShipments();
}
