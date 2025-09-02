import 'package:cloud_firestore/cloud_firestore.dart';

enum TableOrderStatus { pending, open, closed, cancelled }

class TableOrder {
  final String id;
  final String tableCode;
  final String? orderId;
  final TableOrderStatus status;
  final DateTime createdAt;
  final String? userId;
  final String? tenantId;

  TableOrder({
    required this.id,
    required this.tableCode,
    this.orderId,
    this.status = TableOrderStatus.pending,
    required this.createdAt,
    this.userId,
    this.tenantId,
  });

  factory TableOrder.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return TableOrder(
      id: doc.id,
      tableCode: d['tableCode'] ?? '',
      orderId: d['orderId'] as String?,
      status: _parseStatus(d['status'] as String?),
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      userId: d['userId'] as String?,
      tenantId: d['tenantId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tableCode': tableCode,
      'orderId': orderId,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
      'tenantId': tenantId,
    }..removeWhere((k, v) => v == null);
  }

  static TableOrderStatus _parseStatus(String? s) {
    switch (s) {
      case 'open':
        return TableOrderStatus.open;
      case 'closed':
        return TableOrderStatus.closed;
      case 'cancelled':
        return TableOrderStatus.cancelled;
      case 'pending':
      default:
        return TableOrderStatus.pending;
    }
  }
}
