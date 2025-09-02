import '../models/driver_location.dart';
import '../repositories/delivery_repository.dart';

class ManageDriverLocationUseCase {
  final DeliveryRepository repository;

  ManageDriverLocationUseCase(this.repository);

  Future<void> updateDriverLocation({
    required String driverId,
    required double lat,
    required double lng,
    double? accuracy,
    double? speed,
    double? heading,
    double? altitude,
    String? address,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      final location = DriverLocation(
        driverId: driverId,
        lat: lat,
        lng: lng,
        accuracy: accuracy,
        speed: speed,
        heading: heading,
        altitude: altitude,
        address: address,
        metadata: metadata,
        timestamp: DateTime.now(),
      );

      await repository.updateDriverLocation(location);
    } catch (e) {
      throw Exception('Failed to update driver location: $e');
    }
  }

  Future<DriverLocation?> getCurrentDriverLocation(String driverId) async {
    try {
      return await repository.getCurrentDriverLocation(driverId);
    } catch (e) {
      throw Exception('Failed to get current driver location: $e');
    }
  }

  Future<List<DriverLocation>> getDriverLocationHistory({
    required String driverId,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
  }) async {
    try {
      return await repository.getDriverLocationHistory(
        driverId: driverId,
        startTime: startTime,
        endTime: endTime,
        limit: limit,
      );
    } catch (e) {
      throw Exception('Failed to get driver location history: $e');
    }
  }

  Future<List<DriverLocation>> getNearbyDrivers({
    required double lat,
    required double lng,
    required double radiusKm,
    int? limit,
  }) async {
    try {
      return await repository.getNearbyDrivers(
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        limit: limit,
      );
    } catch (e) {
      throw Exception('Failed to get nearby drivers: $e');
    }
  }

  Future<void> startLocationTracking(String driverId) async {
    try {
      // This would typically start a background service
      // For now, we'll just mark the driver as active
      await repository.startLocationTracking(driverId);
    } catch (e) {
      throw Exception('Failed to start location tracking: $e');
    }
  }

  Future<void> stopLocationTracking(String driverId) async {
    try {
      // This would typically stop the background service
      await repository.stopLocationTracking(driverId);
    } catch (e) {
      throw Exception('Failed to stop location tracking: $e');
    }
  }

  Future<bool> isLocationTrackingActive(String driverId) async {
    try {
      return await repository.isLocationTrackingActive(driverId);
    } catch (e) {
      throw Exception('Failed to check location tracking status: $e');
    }
  }

  // Helper method to calculate distance between two points
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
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
  String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()}m';
    } else if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)}km';
    } else {
      return '${distanceKm.round()}km';
    }
  }

  // Helper method to get location accuracy description
  String getAccuracyDescription(double? accuracy) {
    if (accuracy == null) return 'Unknown';
    
    if (accuracy < 5) return 'Excellent';
    if (accuracy < 10) return 'Good';
    if (accuracy < 20) return 'Fair';
    if (accuracy < 50) return 'Poor';
    return 'Very Poor';
  }

  // Helper method to get speed description
  String getSpeedDescription(double? speed) {
    if (speed == null) return 'Unknown';
    
    if (speed < 1) return 'Stationary';
    if (speed < 5) return 'Walking';
    if (speed < 15) return 'Cycling';
    if (speed < 50) return 'Driving';
    return 'Fast';
  }
}
