import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/return_request.dart';

abstract class ReturnRepository {
  Future<List<ReturnRequest>> getUserReturns(String userId, {int? limit, DocumentSnapshot? last});
  Future<List<ReturnRequest>> getOrderReturns(String orderId);
  Future<void> createReturn(ReturnRequest request);
  Future<void> updateReturn(String returnId, Map<String, dynamic> updates);
  Future<void> approveReturn(String returnId, {double? refundAmount});
  Future<void> rejectReturn(String returnId, {String? reason});
  Future<void> markRefunded(String returnId, {double? refundAmount});
}
