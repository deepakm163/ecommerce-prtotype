import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/shipment.dart';
import '../../domain/models/driver_location.dart';
import '../../domain/models/tracking_token.dart';
import '../../domain/repositories/delivery_repository.dart';

class FirestoreDeliveryRepository implements DeliveryRepository {
  final FirebaseFirestore _firestore;

  FirestoreDeliveryRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  // Shipment operations
  @override
  Future<String> createShipment(Shipment shipment) async {
    try {
      final docRef = await _firestore
          .collection('shipments')
          .add(shipment.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create shipment: $e');
    }
  }

  @override
  Future<Shipment?> getShipment(String shipmentId) async {
    try {
      final doc = await _firestore
          .collection('shipments')
          .doc(shipmentId)
          .get();

      if (doc.exists) {
        return Shipment.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get shipment: $e');
    }
  }

  @override
  Future<Shipment?> getShipmentByOrderId(String orderId) async {
    try {
      final querySnapshot = await _firestore
          .collection('shipments')
          .where('orderId', isEqualTo: orderId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return Shipment.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get shipment by order ID: $e');
    }
  }

  @override
  Future<List<Shipment>> getShipmentsByDriver(String driverId) async {
    try {
      final querySnapshot = await _firestore
          .collection('shipments')
          .where('driverId', isEqualTo: driverId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Shipment.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get shipments by driver: $e');
    }
  }

  @override
  Future<List<Shipment>> getShipmentsByStatus(ShipmentStatus status) async {
    try {
      final querySnapshot = await _firestore
          .collection('shipments')
          .where('status', isEqualTo: status.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Shipment.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get shipments by status: $e');
    }
  }

  @override
  Future<void> updateShipmentStatus(String shipmentId, ShipmentStatus status) async {
    try {
      final updateData = <String, dynamic>{
        'status': status.toString().split('.').last,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Update specific timestamps based on status
      switch (status) {
        case ShipmentStatus.assigned:
        case ShipmentStatus.pickedUp:
          if (status == ShipmentStatus.pickedUp) {
            updateData['startedAt'] = FieldValue.serverTimestamp();
          }
          break;
        case ShipmentStatus.delivered:
          updateData['deliveredAt'] = FieldValue.serverTimestamp();
          break;
        default:
          break;
      }

      await _firestore
          .collection('shipments')
          .doc(shipmentId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update shipment status: $e');
    }
  }

  @override
  Future<void> assignDriver(String shipmentId, String driverId) async {
    try {
      await _firestore
          .collection('shipments')
          .doc(shipmentId)
          .update({
        'driverId': driverId,
        'status': ShipmentStatus.assigned.toString().split('.').last,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to assign driver: $e');
    }
  }

  @override
  Future<void> updateShipment(Shipment shipment) async {
    try {
      await _firestore
          .collection('shipments')
          .doc(shipment.id)
          .update(shipment.toFirestore());
    } catch (e) {
      throw Exception('Failed to update shipment: $e');
    }
  }

  // Driver location operations
  @override
  Future<void> updateDriverLocation(DriverLocation location) async {
    try {
      // Use driverId as document ID for easy updates
      await _firestore
          .collection('driver_locations')
          .doc(location.driverId)
          .set(location.toFirestore());

      // Also store in history collection for tracking
      await _firestore
          .collection('driver_location_history')
          .add(location.toFirestore());
    } catch (e) {
      throw Exception('Failed to update driver location: $e');
    }
  }

  @override
  Future<DriverLocation?> getDriverLocation(String driverId) async {
    try {
      final doc = await _firestore
          .collection('driver_locations')
          .doc(driverId)
          .get();

      if (doc.exists) {
        return DriverLocation.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get driver location: $e');
    }
  }

  @override
  Future<List<DriverLocation>> getDriverLocationHistory(String driverId, {int limit = 50}) async {
    try {
      final querySnapshot = await _firestore
          .collection('driver_location_history')
          .where('driverId', isEqualTo: driverId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => DriverLocation.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get driver location history: $e');
    }
  }

  @override
  Future<List<DriverLocation>> getActiveDriverLocations() async {
    try {
      final querySnapshot = await _firestore
          .collection('driver_locations')
          .where('isActive', isEqualTo: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DriverLocation.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get active driver locations: $e');
    }
  }

  @override
  Future<void> setDriverActive(String driverId, bool isActive) async {
    try {
      await _firestore
          .collection('driver_locations')
          .doc(driverId)
          .update({
        'isActive': isActive,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to set driver active status: $e');
    }
  }

  // Tracking token operations
  @override
  Future<String> createTrackingToken(TrackingToken token) async {
    try {
      final docRef = await _firestore
          .collection('tracking_tokens')
          .add(token.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create tracking token: $e');
    }
  }

  @override
  Future<TrackingToken?> getTrackingToken(String token) async {
    try {
      final querySnapshot = await _firestore
          .collection('tracking_tokens')
          .where('token', isEqualTo: token)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return TrackingToken.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get tracking token: $e');
    }
  }

  @override
  Future<TrackingToken?> getTrackingTokenByOrderId(String orderId) async {
    try {
      final querySnapshot = await _firestore
          .collection('tracking_tokens')
          .where('orderId', isEqualTo: orderId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return TrackingToken.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get tracking token by order ID: $e');
    }
  }

  @override
  Future<void> updateTrackingToken(TrackingToken token) async {
    try {
      final querySnapshot = await _firestore
          .collection('tracking_tokens')
          .where('token', isEqualTo: token.token)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        await _firestore
            .collection('tracking_tokens')
            .doc(querySnapshot.docs.first.id)
            .update(token.toFirestore());
      }
    } catch (e) {
      throw Exception('Failed to update tracking token: $e');
    }
  }

  @override
  Future<void> deactivateTrackingToken(String token) async {
    try {
      final querySnapshot = await _firestore
          .collection('tracking_tokens')
          .where('token', isEqualTo: token)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        await _firestore
            .collection('tracking_tokens')
            .doc(querySnapshot.docs.first.id)
            .update({
          'isActive': false,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Failed to deactivate tracking token: $e');
    }
  }

  @override
  Future<List<TrackingToken>> getExpiredTokens() async {
    try {
      final now = Timestamp.fromDate(DateTime.now());
      final querySnapshot = await _firestore
          .collection('tracking_tokens')
          .where('expiresAt', isLessThan: now)
          .get();

      return querySnapshot.docs
          .map((doc) => TrackingToken.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get expired tokens: $e');
    }
  }

  // Real-time tracking
  @override
  Stream<Shipment> watchShipment(String shipmentId) {
    return _firestore
        .collection('shipments')
        .doc(shipmentId)
        .snapshots()
        .map((doc) => Shipment.fromFirestore(doc));
  }

  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) {
    return _firestore
        .collection('driver_locations')
        .doc(driverId)
        .snapshots()
        .map((doc) => DriverLocation.fromFirestore(doc));
  }

  @override
  Stream<List<DriverLocation>> watchActiveDriverLocations() {
    return _firestore
        .collection('driver_locations')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DriverLocation.fromFirestore(doc))
            .toList());
  }

  // Analytics and reporting
  @override
  Future<Map<String, int>> getShipmentStatusCounts() async {
    try {
      final querySnapshot = await _firestore
          .collection('shipments')
          .get();

      final counts = <String, int>{};
      for (final doc in querySnapshot.docs) {
        final status = doc.data()['status'] as String;
        counts[status] = (counts[status] ?? 0) + 1;
      }

      return counts;
    } catch (e) {
      throw Exception('Failed to get shipment status counts: $e');
    }
  }

  @override
  Future<List<Shipment>> getDeliveriesByDateRange(DateTime startDate, DateTime endDate) async {
    try {
      final startTimestamp = Timestamp.fromDate(startDate);
      final endTimestamp = Timestamp.fromDate(endDate);

      final querySnapshot = await _firestore
          .collection('shipments')
          .where('createdAt', isGreaterThanOrEqualTo: startTimestamp)
          .where('createdAt', isLessThanOrEqualTo: endTimestamp)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Shipment.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get deliveries by date range: $e');
    }
  }

  @override
  Future<double> getAverageDeliveryTime() async {
    try {
      final querySnapshot = await _firestore
          .collection('shipments')
          .where('status', isEqualTo: ShipmentStatus.delivered.toString().split('.').last)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return 0.0;
      }

      double totalMinutes = 0;
      int count = 0;

      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        final startedAt = data['startedAt'] as Timestamp?;
        final deliveredAt = data['deliveredAt'] as Timestamp?;

        if (startedAt != null && deliveredAt != null) {
          final duration = deliveredAt.toDate().difference(startedAt.toDate());
          totalMinutes += duration.inMinutes;
          count++;
        }
      }

      return count > 0 ? totalMinutes / count : 0.0;
    } catch (e) {
      throw Exception('Failed to get average delivery time: $e');
    }
  }

  @override
  Future<List<Shipment>> getDelayedShipments() async {
    try {
      final querySnapshot = await _firestore
          .collection('shipments')
          .where('status', whereIn: [
            ShipmentStatus.assigned.toString().split('.').last,
            ShipmentStatus.pickedUp.toString().split('.').last,
            ShipmentStatus.inTransit.toString().split('.').last,
          ])
          .get();

      final delayedShipments = <Shipment>[];
      final now = DateTime.now();

      for (final doc in querySnapshot.docs) {
        final shipment = Shipment.fromFirestore(doc);
        final createdAt = shipment.createdAt;
        final hoursSinceCreation = now.difference(createdAt).inHours;

        // Consider delayed if more than 24 hours since creation
        if (hoursSinceCreation > 24) {
          delayedShipments.add(shipment);
        }
      }

      return delayedShipments;
    } catch (e) {
      throw Exception('Failed to get delayed shipments: $e');
    }
  }
}
