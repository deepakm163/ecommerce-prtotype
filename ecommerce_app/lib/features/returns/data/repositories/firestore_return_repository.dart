import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/return_repository.dart';
import '../../domain/models/return_request.dart';

class FirestoreReturnRepository implements ReturnRepository {
  final FirebaseFirestore _firestore;
  FirestoreReturnRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _returns => _firestore.collection('returns');

  @override
  Future<List<ReturnRequest>> getUserReturns(String userId, {int? limit, DocumentSnapshot? last}) async {
    Query q = _returns.where('userId', isEqualTo: userId).orderBy('requestedAt', descending: true);
    if (limit != null) q = q.limit(limit);
    if (last != null) q = q.startAfterDocument(last);
    final snap = await q.get();
    return snap.docs.map((d) => ReturnRequest.fromFirestore(d)).toList();
  }

  @override
  Future<List<ReturnRequest>> getOrderReturns(String orderId) async {
    final snap = await _returns.where('orderId', isEqualTo: orderId).get();
    return snap.docs.map((d) => ReturnRequest.fromFirestore(d)).toList();
  }

  @override
  Future<void> createReturn(ReturnRequest request) async {
    final doc = _returns.doc();
    await doc.set(request.copyWith(id: doc.id).toFirestore());
  }

  @override
  Future<void> updateReturn(String returnId, Map<String, dynamic> updates) async {
    await _returns.doc(returnId).update(updates);
  }

  @override
  Future<void> approveReturn(String returnId, {double? refundAmount}) async {
    await _returns.doc(returnId).update({
      'status': 'approved',
      if (refundAmount != null) 'refundAmount': refundAmount,
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> rejectReturn(String returnId, {String? reason}) async {
    await _returns.doc(returnId).update({
      'status': 'rejected',
      if (reason != null) 'rejectionReason': reason,
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markRefunded(String returnId, {double? refundAmount}) async {
    await _returns.doc(returnId).update({
      'status': 'refunded',
      if (refundAmount != null) 'refundAmount': refundAmount,
      'resolvedAt': FieldValue.serverTimestamp(),
    });
  }
}
