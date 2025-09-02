import 'package:cloud_firestore/cloud_firestore.dart';

class CmsBanner {
  final String id;
  final String tenantId;
  final String slot; // e.g., home_top, home_middle
  final String imageUrl;
  final String? linkUrl;
  final DateTime? startAt;
  final DateTime? endAt;

  CmsBanner({
    required this.id,
    required this.tenantId,
    required this.slot,
    required this.imageUrl,
    this.linkUrl,
    this.startAt,
    this.endAt,
  });

  factory CmsBanner.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CmsBanner(
      id: doc.id,
      tenantId: d['tenantId'] ?? '',
      slot: d['slot'] ?? '',
      imageUrl: d['imageUrl'] ?? '',
      linkUrl: d['linkUrl'] as String?,
      startAt: (d['startAt'] as Timestamp?)?.toDate(),
      endAt: (d['endAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tenantId': tenantId,
      'slot': slot,
      'imageUrl': imageUrl,
      'linkUrl': linkUrl,
      'startAt': startAt != null ? Timestamp.fromDate(startAt!) : null,
      'endAt': endAt != null ? Timestamp.fromDate(endAt!) : null,
    }..removeWhere((k, v) => v == null);
  }
}
