import 'package:cloud_firestore/cloud_firestore.dart';

class ProductVariant {
  final String id;
  final String productId;
  final String? size;
  final String? color;
  final int stock;
  final double priceDelta;
  final String? sku;
  final String? barcode;
  final double weight;
  final Map<String, dynamic> attributes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductVariant({
    required this.id,
    required this.productId,
    this.size,
    this.color,
    required this.stock,
    this.priceDelta = 0.0,
    this.sku,
    this.barcode,
    this.weight = 0.0,
    this.attributes = const {},
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductVariant.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductVariant(
      id: doc.id,
      productId: data['productId'] ?? '',
      size: data['size'],
      color: data['color'],
      stock: data['stock'] ?? 0,
      priceDelta: (data['priceDelta'] ?? 0.0).toDouble(),
      sku: data['sku'],
      barcode: data['barcode'],
      weight: (data['weight'] ?? 0.0).toDouble(),
      attributes: Map<String, dynamic>.from(data['attributes'] ?? {}),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'size': size,
      'color': color,
      'stock': stock,
      'priceDelta': priceDelta,
      'sku': sku,
      'barcode': barcode,
      'weight': weight,
      'attributes': attributes,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  ProductVariant copyWith({
    String? id,
    String? productId,
    String? size,
    String? color,
    int? stock,
    double? priceDelta,
    String? sku,
    String? barcode,
    double? weight,
    Map<String, dynamic>? attributes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      size: size ?? this.size,
      color: color ?? this.color,
      stock: stock ?? this.stock,
      priceDelta: priceDelta ?? this.priceDelta,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      weight: weight ?? this.weight,
      attributes: attributes ?? this.attributes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper method to get variant name
  String get variantName {
    final parts = <String>[];
    if (size != null) parts.add('Size: $size');
    if (color != null) parts.add('Color: $color');
    return parts.isEmpty ? 'Default' : parts.join(', ');
  }

  // Helper method to check if variant is in stock
  bool get isInStock => stock > 0;

  // Helper method to get final price (base price + delta)
  double getFinalPrice(double basePrice) => basePrice + priceDelta;

  @override
  String toString() {
    return 'ProductVariant(id: $id, productId: $productId, size: $size, color: $color, stock: $stock, priceDelta: $priceDelta)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductVariant &&
        other.id == id &&
        other.productId == productId &&
        other.size == size &&
        other.color == color &&
        other.stock == stock &&
        other.priceDelta == priceDelta;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        productId.hashCode ^
        size.hashCode ^
        color.hashCode ^
        stock.hashCode ^
        priceDelta.hashCode;
  }
}
