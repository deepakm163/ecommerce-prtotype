import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemModel {
  final String id;
  final String menuId;
  final String productId;
  final String? section;
  final int position;
  final String? tenantId;

  MenuItemModel({
    required this.id,
    required this.menuId,
    required this.productId,
    this.section,
    this.position = 0,
    this.tenantId,
  });

  factory MenuItemModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MenuItemModel(
      id: doc.id,
      menuId: d['menuId'] ?? '',
      productId: d['productId'] ?? '',
      section: d['section'] as String?,
      position: (d['position'] ?? 0) as int,
      tenantId: d['tenantId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'menuId': menuId,
      'productId': productId,
      'section': section,
      'position': position,
      'tenantId': tenantId,
    }..removeWhere((k, v) => v == null);
  }
}
