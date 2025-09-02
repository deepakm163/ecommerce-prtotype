import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/shipment.dart';
import '../../domain/models/driver_location.dart';
import '../../domain/models/tracking_token.dart';

class DeliverySeeder {
  final FirebaseFirestore firestore;

  DeliverySeeder(this.firestore);

  Future<void> seedDeliveryData({
    required String tenantId,
    int shipmentCount = 20,
    int driverCount = 5,
    int trackingTokenCount = 15,
  }) async {
    try {
      // Seed shipments
      await _seedShipments(tenantId, shipmentCount);
      
      // Seed driver locations
      await _seedDriverLocations(driverCount);
      
      // Seed tracking tokens
      await _seedTrackingTokens(trackingTokenCount);
      
      print('Delivery data seeded successfully');
    } catch (e) {
      print('Error seeding delivery data: $e');
      rethrow;
    }
  }

  Future<void> _seedShipments(String tenantId, int count) async {
    final shipments = <Map<String, dynamic>>[];
    
    for (int i = 0; i < count; i++) {
      final status = _getRandomStatus();
      final createdAt = DateTime.now().subtract(Duration(hours: i * 2));
      final startedAt = status != ShipmentStatus.pending ? createdAt.add(Duration(minutes: 30)) : null;
      final deliveredAt = status == ShipmentStatus.delivered ? createdAt.add(Duration(hours: 2)) : null;
      
      final shipment = {
        'orderId': 'order_${i + 1}',
        'driverId': status != ShipmentStatus.pending ? 'driver_${(i % 5) + 1}' : null,
        'status': status.toString().split('.').last,
        'pickupLocation': {
          'lat': 40.7128 + (i * 0.01),
          'lng': -74.0060 + (i * 0.01),
          'address': 'Pickup Address ${i + 1}',
        },
        'dropoffLocation': {
          'lat': 40.7589 + (i * 0.01),
          'lng': -73.9851 + (i * 0.01),
          'address': 'Dropoff Address ${i + 1}',
        },
        'startedAt': startedAt?.toIso8601String(),
        'deliveredAt': deliveredAt?.toIso8601String(),
        'trackingNumber': 'TRK${(i + 1).toString().padLeft(6, '0')}',
        'notes': 'Delivery notes for shipment ${i + 1}',
        'metadata': {
          'priority': i % 3 == 0 ? 'high' : 'normal',
          'fragile': i % 4 == 0,
          'signature_required': i % 2 == 0,
        },
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
      
      shipments.add(shipment);
    }
    
    // Batch write shipments
    final batch = firestore.batch();
    for (int i = 0; i < shipments.length; i++) {
      final docRef = firestore.collection('shipments').doc('shipment_${i + 1}');
      batch.set(docRef, shipments[i]);
    }
    await batch.commit();
  }

  Future<void> _seedDriverLocations(int count) async {
    final locations = <Map<String, dynamic>>[];
    
    for (int i = 0; i < count; i++) {
      final driverId = 'driver_${i + 1}';
      final baseLat = 40.7128 + (i * 0.1);
      final baseLng = -74.0060 + (i * 0.1);
      
      // Create multiple location updates for each driver
      for (int j = 0; j < 10; j++) {
        final timestamp = DateTime.now().subtract(Duration(minutes: j * 5));
        final lat = baseLat + (j * 0.001);
        final lng = baseLng + (j * 0.001);
        
        final location = {
          'driverId': driverId,
          'lat': lat,
          'lng': lng,
          'accuracy': 5.0 + (j * 0.5),
          'speed': 15.0 + (j * 2.0),
          'heading': j * 36.0,
          'altitude': 10.0 + (j * 0.5),
          'address': 'Driver ${i + 1} Location ${j + 1}',
          'metadata': {
            'battery_level': 100 - (j * 5),
            'network_type': j % 2 == 0 ? 'wifi' : 'cellular',
            'gps_enabled': true,
          },
          'timestamp': timestamp.toIso8601String(),
        };
        
        locations.add(location);
      }
    }
    
    // Batch write driver locations
    final batch = firestore.batch();
    for (int i = 0; i < locations.length; i++) {
      final docRef = firestore.collection('driver_locations').doc('location_${i + 1}');
      batch.set(docRef, locations[i]);
    }
    await batch.commit();
  }

  Future<void> _seedTrackingTokens(int count) async {
    final tokens = <Map<String, dynamic>>[];
    
    for (int i = 0; i < count; i++) {
      final orderId = 'order_${i + 1}';
      final token = _generateToken();
      final expiresAt = DateTime.now().add(Duration(days: 7 - (i % 3)));
      
      final trackingToken = {
        'orderId': orderId,
        'token': token,
        'expiresAt': expiresAt.toIso8601String(),
        'metadata': {
          'generated_by': 'system',
          'access_count': 0,
          'last_accessed': null,
        },
        'createdAt': DateTime.now().subtract(Duration(hours: i)).toIso8601String(),
      };
      
      tokens.add(trackingToken);
    }
    
    // Batch write tracking tokens
    final batch = firestore.batch();
    for (int i = 0; i < tokens.length; i++) {
      final docRef = firestore.collection('tracking_tokens').doc('token_${i + 1}');
      batch.set(docRef, tokens[i]);
    }
    await batch.commit();
  }

  ShipmentStatus _getRandomStatus() {
    final statuses = [
      ShipmentStatus.pending,
      ShipmentStatus.assigned,
      ShipmentStatus.pickedUp,
      ShipmentStatus.inTransit,
      ShipmentStatus.delivered,
      ShipmentStatus.failed,
      ShipmentStatus.cancelled,
    ];
    
    // Weight the statuses to have more realistic distribution
    final weights = [0.1, 0.15, 0.1, 0.2, 0.3, 0.1, 0.05];
    final random = DateTime.now().millisecondsSinceEpoch % 100;
    
    int cumulativeWeight = 0;
    for (int i = 0; i < weights.length; i++) {
      cumulativeWeight += (weights[i] * 100).round();
      if (random < cumulativeWeight) {
        return statuses[i];
      }
    }
    
    return ShipmentStatus.pending;
  }

  String _generateToken() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    final buffer = StringBuffer();
    
    for (int i = 0; i < 32; i++) {
      buffer.write(chars[(random + i) % chars.length]);
    }
    
    return buffer.toString();
  }

  // Method to clear all delivery data
  Future<void> clearDeliveryData() async {
    try {
      // Delete all shipments
      final shipmentsSnapshot = await firestore.collection('shipments').get();
      final batch1 = firestore.batch();
      for (final doc in shipmentsSnapshot.docs) {
        batch1.delete(doc.reference);
      }
      await batch1.commit();
      
      // Delete all driver locations
      final locationsSnapshot = await firestore.collection('driver_locations').get();
      final batch2 = firestore.batch();
      for (final doc in locationsSnapshot.docs) {
        batch2.delete(doc.reference);
      }
      await batch2.commit();
      
      // Delete all tracking tokens
      final tokensSnapshot = await firestore.collection('tracking_tokens').get();
      final batch3 = firestore.batch();
      for (final doc in tokensSnapshot.docs) {
        batch3.delete(doc.reference);
      }
      await batch3.commit();
      
      print('Delivery data cleared successfully');
    } catch (e) {
      print('Error clearing delivery data: $e');
      rethrow;
    }
  }

  // Method to seed specific test scenarios
  Future<void> seedTestScenarios() async {
    try {
      // Scenario 1: High priority delivery
      await firestore.collection('shipments').doc('test_high_priority').set({
        'orderId': 'test_order_1',
        'driverId': 'driver_1',
        'status': 'in_transit',
        'pickupLocation': {
          'lat': 40.7128,
          'lng': -74.0060,
          'address': 'Test Pickup Location',
        },
        'dropoffLocation': {
          'lat': 40.7589,
          'lng': -73.9851,
          'address': 'Test Dropoff Location',
        },
        'startedAt': DateTime.now().subtract(Duration(hours: 1)).toIso8601String(),
        'deliveredAt': null,
        'trackingNumber': 'TRK000001',
        'notes': 'High priority medical delivery',
        'metadata': {
          'priority': 'high',
          'fragile': true,
          'signature_required': true,
          'temperature_controlled': true,
        },
        'createdAt': DateTime.now().subtract(Duration(hours: 2)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Scenario 2: Failed delivery
      await firestore.collection('shipments').doc('test_failed').set({
        'orderId': 'test_order_2',
        'driverId': 'driver_2',
        'status': 'failed',
        'pickupLocation': {
          'lat': 40.7128,
          'lng': -74.0060,
          'address': 'Test Pickup Location 2',
        },
        'dropoffLocation': {
          'lat': 40.7589,
          'lng': -73.9851,
          'address': 'Test Dropoff Location 2',
        },
        'startedAt': DateTime.now().subtract(Duration(hours: 3)).toIso8601String(),
        'deliveredAt': null,
        'trackingNumber': 'TRK000002',
        'notes': 'Delivery failed - recipient not available',
        'metadata': {
          'priority': 'normal',
          'fragile': false,
          'signature_required': true,
          'failure_reason': 'recipient_not_available',
        },
        'createdAt': DateTime.now().subtract(Duration(hours: 4)).toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Scenario 3: Expired tracking token
      await firestore.collection('tracking_tokens').doc('test_expired').set({
        'orderId': 'test_order_3',
        'token': 'expired_token_123456789',
        'expiresAt': DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
        'metadata': {
          'generated_by': 'system',
          'access_count': 5,
          'last_accessed': DateTime.now().subtract(Duration(days: 2)).toIso8601String(),
        },
        'createdAt': DateTime.now().subtract(Duration(days: 8)).toIso8601String(),
      });

      print('Test scenarios seeded successfully');
    } catch (e) {
      print('Error seeding test scenarios: $e');
      rethrow;
    }
  }
}
