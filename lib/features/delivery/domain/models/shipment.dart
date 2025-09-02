import 'package:cloud_firestore/cloud_firestore.dart';

enum ShipmentStatus {
  pending,
  assigned,
  pickedUp,
  inTransit,
  delivered,
  failed,
  cancelled,
}

class Location {
  final double lat;
  final double lng;
  final String? address;
  final String? instructions;

  Location({
    required this.lat,
    required this.lng,
    this.address,
    this.instructions,
  });

  factory Location.fromFirestore(Map<String, dynamic> data) {
    return Location(
      lat: (data['lat'] ?? 0.0).toDouble(),
      lng: (data['lng'] ?? 0.0).toDouble(),
      address: data['address'],
      instructions: data['instructions'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'lat': lat,
      'lng': lng,
      'address': address,
      'instructions': instructions,
    };
  }

  Location copyWith({
    double? lat,
    double? lng,
    String? address,
    String? instructions,
  }) {
    return Location(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      instructions: instructions ?? this.instructions,
    );
  }

  @override
  String toString() {
    return 'Location(lat: $lat, lng: $lng, address: $address)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Location &&
        other.lat == lat &&
        other.lng == lng;
  }

  @override
  int get hashCode {
    return lat.hashCode ^ lng.hashCode;
  }
}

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

  Shipment({
    required this.id,
    required this.orderId,
    this.driverId,
    required this.status,
    required this.pickupLocation,
    required this.dropoffLocation,
    this.startedAt,
    this.deliveredAt,
    this.trackingNumber,
    this.notes,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory Shipment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Shipment(
      id: doc.id,
      orderId: data['orderId'] ?? '',
      driverId: data['driverId'],
      status: ShipmentStatus.values.firstWhere(
        (e) => e.toString() == 'ShipmentStatus.${data['status'] ?? 'pending'}',
        orElse: () => ShipmentStatus.pending,
      ),
      pickupLocation: Location.fromFirestore(data['pickupLocation'] ?? {}),
      dropoffLocation: Location.fromFirestore(data['dropoffLocation'] ?? {}),
      startedAt: data['startedAt'] != null 
          ? (data['startedAt'] as Timestamp).toDate() 
          : null,
      deliveredAt: data['deliveredAt'] != null 
          ? (data['deliveredAt'] as Timestamp).toDate() 
          : null,
      trackingNumber: data['trackingNumber'],
      notes: data['notes'],
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'orderId': orderId,
      'driverId': driverId,
      'status': status.toString().split('.').last,
      'pickupLocation': pickupLocation.toFirestore(),
      'dropoffLocation': dropoffLocation.toFirestore(),
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
      'trackingNumber': trackingNumber,
      'notes': notes,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Shipment copyWith({
    String? id,
    String? orderId,
    String? driverId,
    ShipmentStatus? status,
    Location? pickupLocation,
    Location? dropoffLocation,
    DateTime? startedAt,
    DateTime? deliveredAt,
    String? trackingNumber,
    String? notes,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shipment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      startedAt: startedAt ?? this.startedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      notes: notes ?? this.notes,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isPending => status == ShipmentStatus.pending;
  bool get isAssigned => status == ShipmentStatus.assigned;
  bool get isPickedUp => status == ShipmentStatus.pickedUp;
  bool get isInTransit => status == ShipmentStatus.inTransit;
  bool get isDelivered => status == ShipmentStatus.delivered;
  bool get isFailed => status == ShipmentStatus.failed;
  bool get isCancelled => status == ShipmentStatus.cancelled;

  bool get canBeAssigned => status == ShipmentStatus.pending;
  bool get canBePickedUp => status == ShipmentStatus.assigned;
  bool get canBeInTransit => status == ShipmentStatus.pickedUp;
  bool get canBeDelivered => status == ShipmentStatus.inTransit;
  bool get canBeCancelled => status != ShipmentStatus.delivered && status != ShipmentStatus.cancelled;

  Duration? get deliveryDuration {
    if (startedAt != null && deliveredAt != null) {
      return deliveredAt!.difference(startedAt!);
    }
    return null;
  }

  @override
  String toString() {
    return 'Shipment(id: $id, orderId: $orderId, status: $status, driverId: $driverId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Shipment &&
        other.id == id &&
        other.orderId == orderId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ orderId.hashCode;
  }
}
