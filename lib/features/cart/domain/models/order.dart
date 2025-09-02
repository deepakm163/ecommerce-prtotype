import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled,
  refunded,
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded,
  partiallyRefunded,
}

class OrderTotals {
  final double subtotal;
  final double tax;
  final double discount;
  final double shipping;
  final double total;
  final String currency;

  OrderTotals({
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.currency,
  });

  factory OrderTotals.fromFirestore(Map<String, dynamic> data) {
    return OrderTotals(
      subtotal: (data['subtotal'] ?? 0.0).toDouble(),
      tax: (data['tax'] ?? 0.0).toDouble(),
      discount: (data['discount'] ?? 0.0).toDouble(),
      shipping: (data['shipping'] ?? 0.0).toDouble(),
      total: (data['total'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'USD',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'shipping': shipping,
      'total': total,
      'currency': currency,
    };
  }

  OrderTotals copyWith({
    double? subtotal,
    double? tax,
    double? discount,
    double? shipping,
    double? total,
    String? currency,
  }) {
    return OrderTotals(
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      shipping: shipping ?? this.shipping,
      total: total ?? this.total,
      currency: currency ?? this.currency,
    );
  }
}

class DeliverySlot {
  final DateTime date;
  final String timeSlot;
  final String? address;
  final String? instructions;

  DeliverySlot({
    required this.date,
    required this.timeSlot,
    this.address,
    this.instructions,
  });

  factory DeliverySlot.fromFirestore(Map<String, dynamic> data) {
    return DeliverySlot(
      date: (data['date'] as Timestamp).toDate(),
      timeSlot: data['timeSlot'] ?? '',
      address: data['address'],
      instructions: data['instructions'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'timeSlot': timeSlot,
      'address': address,
      'instructions': instructions,
    };
  }

  DeliverySlot copyWith({
    DateTime? date,
    String? timeSlot,
    String? address,
    String? instructions,
  }) {
    return DeliverySlot(
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      address: address ?? this.address,
      instructions: instructions ?? this.instructions,
    );
  }
}

class Order {
  final String id;
  final String userId;
  final String tenantId;
  final List<CartItem> items;
  final OrderStatus status;
  final OrderTotals totals;
  final PaymentStatus paymentStatus;
  final DeliverySlot? deliverySlot;
  final String? paymentIntentId;
  final String? trackingNumber;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.items,
    required this.status,
    required this.totals,
    required this.paymentStatus,
    this.deliverySlot,
    this.paymentIntentId,
    this.trackingNumber,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      tenantId: data['tenantId'] ?? '',
      items: (data['items'] as List<dynamic>?)
          ?.map((item) => CartItem.fromFirestore(item as Map<String, dynamic>))
          .toList() ?? [],
      status: OrderStatus.values.firstWhere(
        (e) => e.toString() == 'OrderStatus.${data['status'] ?? 'pending'}',
        orElse: () => OrderStatus.pending,
      ),
      totals: OrderTotals.fromFirestore(data['totals'] ?? {}),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.toString() == 'PaymentStatus.${data['paymentStatus'] ?? 'pending'}',
        orElse: () => PaymentStatus.pending,
      ),
      deliverySlot: data['deliverySlot'] != null 
          ? DeliverySlot.fromFirestore(data['deliverySlot'])
          : null,
      paymentIntentId: data['paymentIntentId'],
      trackingNumber: data['trackingNumber'],
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'tenantId': tenantId,
      'items': items.map((item) => item.toFirestore()).toList(),
      'status': status.toString().split('.').last,
      'totals': totals.toFirestore(),
      'paymentStatus': paymentStatus.toString().split('.').last,
      'deliverySlot': deliverySlot?.toFirestore(),
      'paymentIntentId': paymentIntentId,
      'trackingNumber': trackingNumber,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Order copyWith({
    String? id,
    String? userId,
    String? tenantId,
    List<CartItem>? items,
    OrderStatus? status,
    OrderTotals? totals,
    PaymentStatus? paymentStatus,
    DeliverySlot? deliverySlot,
    String? paymentIntentId,
    String? trackingNumber,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      items: items ?? this.items,
      status: status ?? this.status,
      totals: totals ?? this.totals,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      deliverySlot: deliverySlot ?? this.deliverySlot,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  
  bool get isPaid => paymentStatus == PaymentStatus.paid;
  
  bool get isDelivered => status == OrderStatus.delivered;
  
  bool get isCancelled => status == OrderStatus.cancelled;
  
  bool get canBeCancelled => status == OrderStatus.pending || status == OrderStatus.confirmed;

  @override
  String toString() {
    return 'Order(id: $id, userId: $userId, status: $status, total: ${totals.total} ${totals.currency})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order &&
        other.id == id &&
        other.userId == userId &&
        other.tenantId == tenantId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ userId.hashCode ^ tenantId.hashCode;
  }
}
