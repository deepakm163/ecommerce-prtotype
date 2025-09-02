# Delivery Tracking System

This document describes the delivery tracking system implementation for the e-commerce prototype.

## Overview

The delivery tracking system provides real-time tracking of shipments, driver locations, and secure tracking tokens for customers. It includes comprehensive analytics and real-time updates using Firebase Firestore.

## Architecture

The system follows clean architecture principles with clear separation of concerns:

```
lib/features/delivery/
├── domain/
│   ├── models/
│   │   ├── shipment.dart
│   │   ├── driver_location.dart
│   │   └── tracking_token.dart
│   ├── repositories/
│   │   └── delivery_repository.dart
│   └── usecases/
│       ├── track_delivery_usecase.dart
│       ├── manage_shipment_usecase.dart
│       ├── manage_driver_location_usecase.dart
│       ├── manage_tracking_token_usecase.dart
│       ├── delivery_analytics_usecase.dart
│       └── real_time_tracking_usecase.dart
├── data/
│   ├── repositories/
│   │   └── firestore_delivery_repository.dart
│   └── seeders/
│       └── delivery_seeder.dart
└── presentation/
    └── (UI components to be implemented)
```

## Data Models

### Shipment

Represents a delivery shipment with tracking information:

```dart
class Shipment {
  final String id;
  final String orderId;
  final String? driverId;
  final ShipmentStatus status;
  final Location pickupLocation;
  final Location dropoffLocation;
  final DateTime? startedAt;
  final DateTime? deliveredAt;
  final String? trackingNumber;
  final String? notes;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

**Status Flow:**
- `pending` → `assigned` → `pickedUp` → `inTransit` → `delivered`
- Can transition to `failed` or `cancelled` from most states
- `failed` shipments can be reassigned

### DriverLocation

Represents real-time driver location data:

```dart
class DriverLocation {
  final String driverId;
  final double lat;
  final double lng;
  final double? accuracy;
  final double? speed;
  final double? heading;
  final double? altitude;
  final String? address;
  final Map<String, dynamic> metadata;
  final DateTime timestamp;
}
```

### TrackingToken

Provides secure access to tracking information:

```dart
class TrackingToken {
  final String orderId;
  final String token;
  final DateTime expiresAt;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
}
```

## Firestore Collections

### shipments

```javascript
{
  id: "shipment_123",
  orderId: "order_456",
  driverId: "driver_789",
  status: "in_transit",
  pickupLocation: {
    lat: 40.7128,
    lng: -74.0060,
    address: "123 Main St, New York, NY"
  },
  dropoffLocation: {
    lat: 40.7589,
    lng: -73.9851,
    address: "456 Oak Ave, New York, NY"
  },
  startedAt: "2024-01-15T10:30:00Z",
  deliveredAt: null,
  trackingNumber: "TRK000001",
  notes: "Fragile package",
  metadata: {
    priority: "high",
    fragile: true,
    signature_required: true
  },
  createdAt: "2024-01-15T09:00:00Z",
  updatedAt: "2024-01-15T10:30:00Z"
}
```

### driver_locations

```javascript
{
  driverId: "driver_789",
  lat: 40.7500,
  lng: -73.9900,
  accuracy: 5.0,
  speed: 25.5,
  heading: 180.0,
  altitude: 15.0,
  address: "789 Broadway, New York, NY",
  metadata: {
    battery_level: 85,
    network_type: "wifi",
    gps_enabled: true
  },
  timestamp: "2024-01-15T10:30:00Z"
}
```

### tracking_tokens

```javascript
{
  orderId: "order_456",
  token: "abc123def456ghi789",
  expiresAt: "2024-01-22T09:00:00Z",
  metadata: {
    generated_by: "system",
    access_count: 0,
    last_accessed: null
  },
  createdAt: "2024-01-15T09:00:00Z"
}
```

## Use Cases

### TrackDeliveryUseCase

Provides methods for tracking deliveries:

```dart
final useCase = TrackDeliveryUseCase(repository);

// Get shipment details
final shipment = await useCase.getShipmentDetails('shipment_123');

// Get driver location
final location = await useCase.getDriverLocation('driver_789');

// Generate tracking token
final token = await useCase.generateTrackingToken('order_456');

// Validate tracking token
final isValid = await useCase.validateTrackingToken('abc123def456');
```

### ManageShipmentUseCase

Manages shipment lifecycle:

```dart
final useCase = ManageShipmentUseCase(repository);

// Create shipment
final shipmentId = await useCase.createShipment(
  orderId: 'order_456',
  pickupLocation: Location(lat: 40.7128, lng: -74.0060),
  dropoffLocation: Location(lat: 40.7589, lng: -73.9851),
);

// Assign driver
await useCase.assignDriver(shipmentId, 'driver_789');

// Update status
await useCase.updateShipmentStatus(shipmentId, ShipmentStatus.pickedUp);
```

### ManageDriverLocationUseCase

Handles driver location updates:

```dart
final useCase = ManageDriverLocationUseCase(repository);

// Update location
await useCase.updateDriverLocation(
  driverId: 'driver_789',
  lat: 40.7500,
  lng: -73.9900,
  accuracy: 5.0,
  speed: 25.5,
);

// Get current location
final location = await useCase.getCurrentDriverLocation('driver_789');

// Get nearby drivers
final nearbyDrivers = await useCase.getNearbyDrivers(
  lat: 40.7500,
  lng: -73.9900,
  radiusKm: 5.0,
);
```

### ManageTrackingTokenUseCase

Manages tracking tokens:

```dart
final useCase = ManageTrackingTokenUseCase(repository);

// Generate token
final token = await useCase.generateTrackingToken(
  orderId: 'order_456',
  expiresAt: DateTime.now().add(Duration(days: 7)),
);

// Validate token
final isValid = await useCase.validateTrackingToken('abc123def456');

// Revoke token
await useCase.revokeTrackingToken('abc123def456');
```

### DeliveryAnalyticsUseCase

Provides delivery analytics:

```dart
final useCase = DeliveryAnalyticsUseCase(repository);

// Get delivery metrics
final metrics = await useCase.getDeliveryMetrics(
  startDate: DateTime.now().subtract(Duration(days: 30)),
  endDate: DateTime.now(),
);

// Get driver performance
final performance = await useCase.getDriverPerformance(
  driverId: 'driver_789',
  startDate: DateTime.now().subtract(Duration(days: 7)),
  endDate: DateTime.now(),
);

// Get top performing drivers
final topDrivers = await useCase.getTopPerformingDrivers(limit: 10);
```

### RealTimeTrackingUseCase

Provides real-time tracking capabilities:

```dart
final useCase = RealTimeTrackingUseCase(repository);

// Watch shipment updates
useCase.watchShipment('shipment_123').listen((shipment) {
  print('Shipment status: ${shipment.status}');
});

// Watch driver location
useCase.watchDriverLocation('driver_789').listen((location) {
  print('Driver location: ${location.lat}, ${location.lng}');
});

// Watch delivery progress
useCase.watchDeliveryProgress('shipment_123').listen((progress) {
  print('Progress: ${progress['progressPercentage']}%');
  print('ETA: ${progress['eta']}');
});
```

## Security Rules

### Firestore Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function belongsToTenant(tenantId) {
      return isAuthenticated() && 
             exists(/databases/$(database)/documents/users/$(request.auth.uid)) &&
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.tenantId == tenantId;
    }
    
    function isAdmin(tenantId) {
      return belongsToTenant(tenantId) && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Shipments collection
    match /shipments/{shipmentId} {
      allow read: if isAuthenticated();
      allow create, update, delete: if isAdmin(resource.data.tenantId);
    }
    
    // Driver locations collection
    match /driver_locations/{locationId} {
      allow read: if isAuthenticated();
      allow create, update: if isAuthenticated() && 
                            request.auth.uid == resource.data.driverId;
      allow delete: if isAdmin(resource.data.tenantId);
    }
    
    // Tracking tokens collection
    match /tracking_tokens/{tokenId} {
      allow read: if isAuthenticated();
      allow create, update, delete: if isAdmin(resource.data.tenantId);
    }
  }
}
```

## Real-time Features

### Live Tracking

The system provides real-time updates for:

- Shipment status changes
- Driver location updates
- Delivery progress
- ETA calculations
- Distance calculations

### Stream Subscriptions

```dart
// Watch shipment status
final statusStream = useCase.watchShipmentStatus('shipment_123');

// Watch driver location with distance
final locationStream = useCase.watchDriverLocationWithDistance(
  driverId: 'driver_789',
  targetLat: 40.7589,
  targetLng: -73.9851,
);

// Watch delivery progress
final progressStream = useCase.watchDeliveryProgress('shipment_123');
```

## Google Maps Integration

The system is designed to work with `google_maps_flutter` for map visualization:

```dart
// Example map integration
GoogleMap(
  initialCameraPosition: CameraPosition(
    target: LatLng(40.7128, -74.0060),
    zoom: 14.0,
  ),
  markers: {
    Marker(
      markerId: MarkerId('driver'),
      position: LatLng(driverLocation.lat, driverLocation.lng),
      infoWindow: InfoWindow(title: 'Driver Location'),
    ),
    Marker(
      markerId: MarkerId('destination'),
      position: LatLng(shipment.dropoffLocation.lat, shipment.dropoffLocation.lng),
      infoWindow: InfoWindow(title: 'Delivery Destination'),
    ),
  },
  polylines: {
    Polyline(
      polylineId: PolylineId('route'),
      points: routePoints,
      color: Colors.blue,
      width: 3,
    ),
  },
)
```

## Data Seeding

The system includes a comprehensive seeder for testing:

```dart
final seeder = DeliverySeeder(firestore);

// Seed basic data
await seeder.seedDeliveryData(
  tenantId: 'tenant_123',
  shipmentCount: 20,
  driverCount: 5,
  trackingTokenCount: 15,
);

// Seed test scenarios
await seeder.seedTestScenarios();

// Clear data
await seeder.clearDeliveryData();
```

## Features

### Core Features

- **Shipment Management**: Create, update, and track shipments
- **Driver Location Tracking**: Real-time location updates
- **Tracking Tokens**: Secure access to tracking information
- **Status Management**: Comprehensive status flow control
- **Real-time Updates**: Live tracking and notifications

### Advanced Features

- **Analytics**: Delivery metrics and performance tracking
- **Driver Performance**: Individual driver statistics
- **Trend Analysis**: Delivery trends over time
- **Token Management**: Secure token generation and validation
- **Distance Calculations**: Accurate distance and ETA calculations

### Security Features

- **Token-based Access**: Secure tracking without authentication
- **Expiration Management**: Automatic token expiration
- **Access Control**: Role-based permissions
- **Data Validation**: Comprehensive input validation

## Future Enhancements

- **Route Optimization**: AI-powered route planning
- **Predictive Analytics**: ML-based delivery predictions
- **Multi-modal Tracking**: Support for different delivery methods
- **Customer Notifications**: Push notifications for status updates
- **Driver App Integration**: Dedicated driver mobile app
- **Geofencing**: Location-based triggers and alerts
- **Delivery Windows**: Time-based delivery scheduling
- **Proof of Delivery**: Photo and signature capture

## Testing

The system includes comprehensive test scenarios:

- High priority deliveries
- Failed delivery handling
- Expired token management
- Real-time tracking simulation
- Performance analytics

## Dependencies

- `cloud_firestore`: Firestore database
- `google_maps_flutter`: Map visualization
- `firebase_core`: Firebase core functionality
- `firebase_auth`: Authentication (for security rules)

## Next Steps

1. **UI Implementation**: Create Flutter widgets for tracking interface
2. **Driver App**: Develop driver mobile application
3. **Customer App**: Implement customer tracking interface
4. **Admin Dashboard**: Build admin management interface
5. **Testing**: Comprehensive unit and integration tests
6. **Performance**: Optimize for large-scale deployments
