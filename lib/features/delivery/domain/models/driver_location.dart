import 'package:cloud_firestore/cloud_firestore.dart';

class DriverLocation {
  final String driverId;
  final double lat;
  final double lng;
  final double accuracy;
  final double speed;
  final DateTime timestamp;
  final String? address;
  final bool isActive;

  DriverLocation({
    required this.driverId,
    required this.lat,
    required this.lng,
    required this.accuracy,
    required this.speed,
    required this.timestamp,
    this.address,
    this.isActive = true,
  });

  factory DriverLocation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DriverLocation(
      driverId: data['driverId'] ?? '',
      lat: (data['lat'] ?? 0.0).toDouble(),
      lng: (data['lng'] ?? 0.0).toDouble(),
      accuracy: (data['accuracy'] ?? 0.0).toDouble(),
      speed: (data['speed'] ?? 0.0).toDouble(),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      address: data['address'],
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'driverId': driverId,
      'lat': lat,
      'lng': lng,
      'accuracy': accuracy,
      'speed': speed,
      'timestamp': Timestamp.fromDate(timestamp),
      'address': address,
      'isActive': isActive,
    };
  }

  DriverLocation copyWith({
    String? driverId,
    double? lat,
    double? lng,
    double? accuracy,
    double? speed,
    DateTime? timestamp,
    String? address,
    bool? isActive,
  }) {
    return DriverLocation(
      driverId: driverId ?? this.driverId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracy: accuracy ?? this.accuracy,
      speed: speed ?? this.speed,
      timestamp: timestamp ?? this.timestamp,
      address: address ?? this.address,
      isActive: isActive ?? this.isActive,
    );
  }

  // Helper methods
  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    return difference.inMinutes < 5; // Consider location recent if less than 5 minutes old
  }

  bool get isAccurate {
    return accuracy <= 50.0; // Consider accurate if within 50 meters
  }

  bool get isMoving {
    return speed > 1.0; // Consider moving if speed is greater than 1 m/s
  }

  // Calculate distance to another location using Haversine formula
  double distanceTo(double targetLat, double targetLng) {
    const double earthRadius = 6371000; // Earth's radius in meters
    
    final double lat1Rad = lat * (3.14159265359 / 180);
    final double lat2Rad = targetLat * (3.14159265359 / 180);
    final double deltaLatRad = (targetLat - lat) * (3.14159265359 / 180);
    final double deltaLngRad = (targetLng - lng) * (3.14159265359 / 180);

    final double a = (deltaLatRad / 2).sin() * (deltaLatRad / 2).sin() +
        lat1Rad.cos() * lat2Rad.cos() *
        (deltaLngRad / 2).sin() * (deltaLngRad / 2).sin();
    final double c = 2 * (a.sqrt()).asin();

    return earthRadius * c;
  }

  // Get estimated time to reach a destination (rough calculation)
  Duration? estimatedTimeTo(double targetLat, double targetLng, {double averageSpeed = 10.0}) {
    final distance = distanceTo(targetLat, targetLng);
    if (speed > 0) {
      final timeInSeconds = distance / speed;
      return Duration(seconds: timeInSeconds.round());
    } else if (averageSpeed > 0) {
      final timeInSeconds = distance / averageSpeed;
      return Duration(seconds: timeInSeconds.round());
    }
    return null;
  }

  @override
  String toString() {
    return 'DriverLocation(driverId: $driverId, lat: $lat, lng: $lng, accuracy: $accuracy, speed: $speed)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DriverLocation &&
        other.driverId == driverId &&
        other.lat == lat &&
        other.lng == lng &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return driverId.hashCode ^
        lat.hashCode ^
        lng.hashCode ^
        timestamp.hashCode;
  }
}
