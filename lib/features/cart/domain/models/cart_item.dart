import 'package:cloud_firestore/cloud_firestore.dart';

class CartItem {
  final String id;
  final String productId;
  final String? variantId;
  final String productName;
  final String? variantName;
  final double price;
  final int quantity;
  final String currency;
  final String? imageUrl;
  final Map<String, dynamic> attributes;
  final DateTime addedAt;
  final DateTime updatedAt;

  CartItem({
    required this.id,
    required this.productId,
    this.variantId,
    required this.productName,
    this.variantName,
    required this.price,
    required this.quantity,
    required this.currency,
    this.imageUrl,
    this.attributes = const {},
    required this.addedAt,
    required this.updatedAt,
  });

  factory CartItem.fromFirestore(Map<String, dynamic> data) {
    return CartItem(
      id: data['id'] ?? '',
      productId: data['productId'] ?? '',
      variantId: data['variantId'],
      productName: data['productName'] ?? '',
      variantName: data['variantName'],
      price: (data['price'] ?? 0.0).toDouble(),
      quantity: data['quantity'] ?? 0,
      currency: data['currency'] ?? 'USD',
      imageUrl: data['imageUrl'],
      attributes: Map<String, dynamic>.from(data['attributes'] ?? {}),
      addedAt: (data['addedAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'productId': productId,
      'variantId': variantId,
      'productName': productName,
      'variantName': variantName,
      'price': price,
      'quantity': quantity,
      'currency': currency,
      'imageUrl': imageUrl,
      'attributes': attributes,
      'addedAt': Timestamp.fromDate(addedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  CartItem copyWith({
    String? id,
    String? productId,
    String? variantId,
    String? productName,
    String? variantName,
    double? price,
    int? quantity,
    String? currency,
    String? imageUrl,
    Map<String, dynamic>? attributes,
    DateTime? addedAt,
    DateTime? updatedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      productName: productName ?? this.productName,
      variantName: variantName ?? this.variantName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      currency: currency ?? this.currency,
      imageUrl: imageUrl ?? this.imageUrl,
      attributes: attributes ?? this.attributes,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper method to get total price for this item
  double get totalPrice => price * quantity;

  // Helper method to get display name
  String get displayName {
    if (variantName != null && variantName!.isNotEmpty) {
      return '$productName - $variantName';
    }
    return productName;
  }

  @override
  String toString() {
    return 'CartItem(id: $id, productName: $productName, quantity: $quantity, price: $price)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.id == id &&
        other.productId == productId &&
        other.variantId == variantId &&
        other.quantity == quantity;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        productId.hashCode ^
        variantId.hashCode ^
        quantity.hashCode;
  }
}
