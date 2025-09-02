import 'package:cloud_firestore/cloud_firestore.dart';

class Menu {
  final String id;
  final String tenantId;
  final String name;
  final DateTime? activeFrom;
  final DateTime? activeTo;

  Menu({
    required this.id,
    required this.tenantId,
    required this.name,
    this.activeFrom,
    this.activeTo,
  });

  factory Menu.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Menu(
      id: doc.id,
      tenantId: d['tenantId'] ?? '',
      name: d['name'] ?? '',
      activeFrom: (d['activeFrom'] as Timestamp?)?.toDate(),
      activeTo: (d['activeTo'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tenantId': tenantId,
      'name': name,
      'activeFrom': activeFrom != null ? Timestamp.fromDate(activeFrom!) : null,
      'activeTo': activeTo != null ? Timestamp.fromDate(activeTo!) : null,
    }..removeWhere((k, v) => v == null);
  }
}
