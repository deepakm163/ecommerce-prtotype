import 'dart:async';
import '../models/shipment.dart';
import '../models/driver_location.dart';
import '../models/tracking_token.dart';
import '../repositories/delivery_repository.dart';

class RealTimeTrackingUseCase {
  final DeliveryRepository repository;
  final Map<String, StreamSubscription> _subscriptions = {};

  RealTimeTrackingUseCase(this.repository);

  // Stream for real-time shipment updates
  Stream<Shipment> watchShipment(String shipmentId) {
    return repository.watchShipment(shipmentId);
  }

  // Stream for real-time driver location updates
  Stream<DriverLocation> watchDriverLocation(String driverId) {
    return repository.watchDriverLocation(driverId);
  }

  // Stream for real-time tracking token updates
  Stream<TrackingToken> watchTrackingToken(String token) {
    return repository.watchTrackingToken(token);
  }

  // Stream for real-time shipment status updates
  Stream<ShipmentStatus> watchShipmentStatus(String shipmentId) {
    return repository.watchShipment(shipmentId)
        .map((shipment) => shipment.status);
  }

  // Stream for real-time driver location with distance calculation
  Stream<Map<String, dynamic>> watchDriverLocationWithDistance({
    required String driverId,
    required double targetLat,
    required double targetLng,
  }) {
    return repository.watchDriverLocation(driverId)
        .map((location) {
      final distance = _calculateDistance(
        location.lat,
        location.lng,
        targetLat,
        targetLng,
      );
      
      return {
        'location': location,
        'distance': distance,
        'distanceFormatted': _formatDistance(distance),
        'eta': _calculateETA(location, targetLat, targetLng),
      };
    });
  }

  // Stream for real-time delivery progress
  Stream<Map<String, dynamic>> watchDeliveryProgress(String shipmentId) {
    return repository.watchShipment(shipmentId)
        .asyncMap((shipment) async {
      if (shipment.driverId == null) {
        return {
          'shipment': shipment,
          'driverLocation': null,
          'distance': null,
          'eta': null,
          'progress': 0.0,
        };
      }

      final driverLocation = await repository.getCurrentDriverLocation(shipment.driverId!);
      if (driverLocation == null) {
        return {
          'shipment': shipment,
          'driverLocation': null,
          'distance': null,
          'eta': null,
          'progress': 0.0,
        };
      }

      final distance = _calculateDistance(
        driverLocation.lat,
        driverLocation.lng,
        shipment.dropoffLocation.lat,
        shipment.dropoffLocation.lng,
      );

      final totalDistance = _calculateDistance(
        shipment.pickupLocation.lat,
        shipment.pickupLocation.lng,
        shipment.dropoffLocation.lat,
        shipment.dropoffLocation.lng,
      );

      final progress = totalDistance > 0 ? (1 - (distance / totalDistance)).clamp(0.0, 1.0) : 0.0;
      final eta = _calculateETA(driverLocation, shipment.dropoffLocation.lat, shipment.dropoffLocation.lng);

      return {
        'shipment': shipment,
        'driverLocation': driverLocation,
        'distance': distance,
        'distanceFormatted': _formatDistance(distance),
        'eta': eta,
        'progress': progress,
        'progressPercentage': (progress * 100).round(),
      };
    });
  }

  // Stream for real-time nearby drivers
  Stream<List<DriverLocation>> watchNearbyDrivers({
    required double lat,
    required double lng,
    required double radiusKm,
    int? limit,
  }) {
    return repository.watchNearbyDrivers(
      lat: lat,
      lng: lng,
      radiusKm: radiusKm,
      limit: limit,
    );
  }

  // Stream for real-time delivery notifications
  Stream<Map<String, dynamic>> watchDeliveryNotifications(String userId) {
    return repository.watchUserDeliveries(userId)
        .map((shipments) {
      final notifications = <Map<String, dynamic>>[];
      
      for (final shipment in shipments) {
        if (shipment.status == ShipmentStatus.assigned) {
          notifications.add({
            'type': 'assigned',
            'message': 'Your delivery has been assigned to a driver',
            'shipment': shipment,
            'timestamp': DateTime.now(),
          });
        } else if (shipment.status == ShipmentStatus.pickedUp) {
          notifications.add({
            'type': 'picked_up',
            'message': 'Your order has been picked up',
            'shipment': shipment,
            'timestamp': DateTime.now(),
          });
        } else if (shipment.status == ShipmentStatus.inTransit) {
          notifications.add({
            'type': 'in_transit',
            'message': 'Your order is on the way',
            'shipment': shipment,
            'timestamp': DateTime.now(),
          });
        } else if (shipment.status == ShipmentStatus.delivered) {
          notifications.add({
            'type': 'delivered',
            'message': 'Your order has been delivered',
            'shipment': shipment,
            'timestamp': DateTime.now(),
          });
        }
      }
      
      return {
        'notifications': notifications,
        'count': notifications.length,
      };
    });
  }

  // Stream for real-time delivery statistics
  Stream<Map<String, dynamic>> watchDeliveryStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return repository.watchShipmentsByDateRange(startDate: startDate, endDate: endDate)
        .map((shipments) {
      final total = shipments.length;
      final delivered = shipments.where((s) => s.status == ShipmentStatus.delivered).length;
      final inTransit = shipments.where((s) => s.status == ShipmentStatus.inTransit).length;
      final failed = shipments.where((s) => s.status == ShipmentStatus.failed).length;
      final pending = shipments.where((s) => s.status == ShipmentStatus.pending).length;

      return {
        'total': total,
        'delivered': delivered,
        'inTransit': inTransit,
        'failed': failed,
        'pending': pending,
        'successRate': total > 0 ? (delivered / total) * 100 : 0,
        'failureRate': total > 0 ? (failed / total) * 100 : 0,
      };
    });
  }

  // Method to start tracking a shipment
  void startTrackingShipment(String shipmentId, Function(Shipment) onUpdate) {
    if (_subscriptions.containsKey(shipmentId)) {
      return; // Already tracking
    }

    final subscription = watchShipment(shipmentId).listen(onUpdate);
    _subscriptions[shipmentId] = subscription;
  }

  // Method to start tracking driver location
  void startTrackingDriver(String driverId, Function(DriverLocation) onUpdate) {
    final key = 'driver_$driverId';
    if (_subscriptions.containsKey(key)) {
      return; // Already tracking
    }

    final subscription = watchDriverLocation(driverId).listen(onUpdate);
    _subscriptions[key] = subscription;
  }

  // Method to start tracking delivery progress
  void startTrackingDeliveryProgress(String shipmentId, Function(Map<String, dynamic>) onUpdate) {
    final key = 'progress_$shipmentId';
    if (_subscriptions.containsKey(key)) {
      return; // Already tracking
    }

    final subscription = watchDeliveryProgress(shipmentId).listen(onUpdate);
    _subscriptions[key] = subscription;
  }

  // Method to stop tracking
  void stopTracking(String key) {
    final subscription = _subscriptions.remove(key);
    subscription?.cancel();
  }

  // Method to stop all tracking
  void stopAllTracking() {
    for (final subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  // Method to get tracking status
  bool isTracking(String key) {
    return _subscriptions.containsKey(key);
  }

  // Method to get all active tracking keys
  List<String> getActiveTrackingKeys() {
    return _subscriptions.keys.toList();
  }

  // Helper method to calculate distance between two points
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);
    
    final double a = (dLat / 2).sin() * (dLat / 2).sin() +
        (lat1 * _degreesToRadians(lat1)).cos() *
        (lat2 * _degreesToRadians(lat2)).cos() *
        (dLng / 2).sin() * (dLng / 2).sin();
    
    final double c = 2 * (a.sqrt()).asin();
    
    return earthRadius * c;
  }

  // Helper method to convert degrees to radians
  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }

  // Helper method to format distance
  String _formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()}m';
    } else if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)}km';
    } else {
      return '${distanceKm.round()}km';
    }
  }

  // Helper method to calculate ETA
  Duration? _calculateETA(DriverLocation location, double targetLat, double targetLng) {
    if (location.speed == null || location.speed! <= 0) {
      return null;
    }

    final distance = _calculateDistance(location.lat, location.lng, targetLat, targetLng);
    final timeInHours = distance / location.speed!;
    final timeInMinutes = (timeInHours * 60).round();
    
    return Duration(minutes: timeInMinutes);
  }

  // Dispose method to clean up resources
  void dispose() {
    stopAllTracking();
  }
}
