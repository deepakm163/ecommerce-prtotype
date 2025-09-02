import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

class Cart {
  final String id;
  final String userId;
  final String tenantId;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final String currency;
  final DateTime createdAt;
  final DateTime updatedAt;

  Cart({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    required this.currency,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Cart.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Cart(
      id: doc.id,
      userId: data['userId'] ?? '',
      tenantId: data['tenantId'] ?? '',
      items: (data['items'] as List<dynamic>?)
          ?.map((item) => CartItem.fromFirestore(item as Map<String, dynamic>))
          .toList() ?? [],
      subtotal: (data['subtotal'] ?? 0.0).toDouble(),
      tax: (data['tax'] ?? 0.0).toDouble(),
      discount: (data['discount'] ?? 0.0).toDouble(),
      total: (data['total'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'USD',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'tenantId': tenantId,
      'items': items.map((item) => item.toFirestore()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'total': total,
      'currency': currency,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Cart copyWith({
    String? id,
    String? userId,
    String? tenantId,
    List<CartItem>? items,
    double? subtotal,
    double? tax,
    double? discount,
    double? total,
    String? currency,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Cart(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  
  bool get isEmpty => items.isEmpty;
  
  bool get isNotEmpty => items.isNotEmpty;

  // Get item by product and variant ID
  CartItem? getItem(String productId, [String? variantId]) {
    try {
      return items.firstWhere((item) {
        if (variantId != null) {
          return item.productId == productId && item.variantId == variantId;
        }
        return item.productId == productId && item.variantId == null;
      });
    } catch (e) {
      return null;
    }
  }

  // Calculate totals
  Cart calculateTotals({double taxRate = 0.0, double discountAmount = 0.0}) {
    final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    final tax = subtotal * taxRate;
    final discount = discountAmount;
    final total = subtotal + tax - discount;

    return copyWith(
      subtotal: subtotal,
      tax: tax,
      discount: discount,
      total: total,
      updatedAt: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'Cart(id: $id, userId: $userId, itemCount: $itemCount, total: $total $currency)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Cart &&
        other.id == id &&
        other.userId == userId &&
        other.tenantId == tenantId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ userId.hashCode ^ tenantId.hashCode;
  }
}
