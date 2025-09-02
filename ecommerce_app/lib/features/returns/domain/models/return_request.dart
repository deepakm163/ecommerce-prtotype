import 'package:cloud_firestore/cloud_firestore.dart';

enum ReturnStatus { pending, approved, rejected, refunded }

class ReturnRequest {
  final String id;
  final String orderId;
  final String userId;
  final String reason;
  final ReturnStatus status;
  final DateTime requestedAt;
  final DateTime? resolvedAt;
  final double? refundAmount;
  final String? tenantId;

  ReturnRequest({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.reason,
    this.status = ReturnStatus.pending,
    required this.requestedAt,
    this.resolvedAt,
    this.refundAmount,
    this.tenantId,
  });

  factory ReturnRequest.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ReturnRequest(
      id: doc.id,
      orderId: d['orderId'] ?? '',
      userId: d['userId'] ?? '',
      reason: d['reason'] ?? '',
      status: _parseStatus(d['status'] as String?),
      requestedAt: (d['requestedAt'] as Timestamp).toDate(),
      resolvedAt: (d['resolvedAt'] as Timestamp?)?.toDate(),
      refundAmount: (d['refundAmount'] as num?)?.toDouble(),
      tenantId: d['tenantId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'orderId': orderId,
      'userId': userId,
      'reason': reason,
      'status': status.name,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
      'refundAmount': refundAmount,
      'tenantId': tenantId,
    }..removeWhere((k, v) => v == null);
  }

  static ReturnStatus _parseStatus(String? value) {
    switch (value) {
      case 'approved':
        return ReturnStatus.approved;
      case 'rejected':
        return ReturnStatus.rejected;
      case 'refunded':
        return ReturnStatus.refunded;
      case 'pending':
      default:
        return ReturnStatus.pending;
    }
  }
}
