import 'package:cloud_firestore/cloud_firestore.dart';

enum ProductType {
  simple,
  configurable,
  bundle,
  digital,
  service,
}

class Product {
  final String id;
  final String tenantId;
  final String name;
  final String description;
  final double price;
  final String currency;
  final String categoryId;
  final List<String> images;
  final ProductType type;
  final Map<String, dynamic> meta;
  final bool isActive;
  final bool isFeatured;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.categoryId,
    required this.images,
    required this.type,
    required this.meta,
    this.isActive = true,
    this.isFeatured = false,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      tenantId: data['tenantId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'USD',
      categoryId: data['categoryId'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      type: ProductType.values.firstWhere(
        (e) => e.toString() == 'ProductType.${data['type'] ?? 'simple'}',
        orElse: () => ProductType.simple,
      ),
      meta: Map<String, dynamic>.from(data['meta'] ?? {}),
      isActive: data['isActive'] ?? true,
      isFeatured: data['isFeatured'] ?? false,
      sortOrder: data['sortOrder'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tenantId': tenantId,
      'name': name,
      'description': description,
      'price': price,
      'currency': currency,
      'categoryId': categoryId,
      'images': images,
      'type': type.toString().split('.').last,
      'meta': meta,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'sortOrder': sortOrder,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Product copyWith({
    String? id,
    String? tenantId,
    String? name,
    String? description,
    double? price,
    String? currency,
    String? categoryId,
    List<String>? images,
    ProductType? type,
    Map<String, dynamic>? meta,
    bool? isActive,
    bool? isFeatured,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      categoryId: categoryId ?? this.categoryId,
      images: images ?? this.images,
      type: type ?? this.type,
      meta: meta ?? this.meta,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, price: $price $currency, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.id == id &&
        other.tenantId == tenantId &&
        other.name == name &&
        other.price == price &&
        other.currency == currency;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        tenantId.hashCode ^
        name.hashCode ^
        price.hashCode ^
        currency.hashCode;
  }
}
