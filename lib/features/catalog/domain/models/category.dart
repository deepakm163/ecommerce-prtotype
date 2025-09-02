import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String tenantId;
  final String name;
  final String? parentId;
  final int position;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.tenantId,
    required this.name,
    this.parentId,
    required this.position,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category(
      id: doc.id,
      tenantId: data['tenantId'] ?? '',
      name: data['name'] ?? '',
      parentId: data['parentId'],
      position: data['position'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tenantId': tenantId,
      'name': name,
      'parentId': parentId,
      'position': position,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Category copyWith({
    String? id,
    String? tenantId,
    String? name,
    String? parentId,
    int? position,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, tenantId: $tenantId, name: $name, parentId: $parentId, position: $position)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category &&
        other.id == id &&
        other.tenantId == tenantId &&
        other.name == name &&
        other.parentId == parentId &&
        other.position == position;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        tenantId.hashCode ^
        name.hashCode ^
        parentId.hashCode ^
        position.hashCode;
  }
}
