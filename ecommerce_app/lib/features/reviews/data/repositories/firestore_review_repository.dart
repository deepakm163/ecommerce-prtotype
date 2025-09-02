import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/review.dart';
import '../../domain/repositories/review_repository.dart';

class FirestoreReviewRepository implements ReviewRepository {
  final FirebaseFirestore _firestore;

  FirestoreReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _reviews => _firestore.collection('reviews');

  @override
  Future<List<Review>> getProductReviews(String productId, {int? limit, DocumentSnapshot? lastDocument}) async {
    Query query = _reviews
        .where('productId', isEqualTo: productId)
        .where('status', isEqualTo: 'approved')
        .orderBy('createdAt', descending: true);

    if (limit != null) query = query.limit(limit);
    if (lastDocument != null) query = query.startAfterDocument(lastDocument);

    final snapshot = await query.get();
    return snapshot.docs.map((d) => Review.fromFirestore(d)).toList();
  }

  @override
  Future<double> getProductAverageRating(String productId) async {
    final snapshot = await _reviews
        .where('productId', isEqualTo: productId)
        .where('status', isEqualTo: 'approved')
        .get();
    if (snapshot.docs.isEmpty) return 0.0;
    final sum = snapshot.docs.fold<int>(0, (acc, d) => acc + ((d.data() as Map<String, dynamic>)['rating'] as int));
    return sum / snapshot.docs.length;
  }

  @override
  Future<Map<int, int>> getRatingBreakdown(String productId) async {
    final snapshot = await _reviews
        .where('productId', isEqualTo: productId)
        .where('status', isEqualTo: 'approved')
        .get();
    final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final doc in snapshot.docs) {
      final rating = ((doc.data() as Map<String, dynamic>)['rating'] as int).clamp(1, 5);
      counts[rating] = (counts[rating] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Future<Review?> getUserReviewForProduct(String productId, String userId) async {
    final snapshot = await _reviews
        .where('productId', isEqualTo: productId)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Review.fromFirestore(snapshot.docs.first);
  }

  @override
  Future<void> createReview(Review review) async {
    final doc = _reviews.doc();
    await doc.set(review.copyWith(id: doc.id).toFirestore());
  }

  @override
  Future<void> updateReview(String reviewId, Map<String, dynamic> updates) async {
    updates.remove('userId');
    updates.remove('productId');
    if (updates.containsKey('rating')) {
      final r = updates['rating'];
      if (r is int && (r < 1 || r > 5)) {
        throw ArgumentError('rating must be 1..5');
      }
    }
    await _reviews.doc(reviewId).update(updates);
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    await _reviews.doc(reviewId).delete();
  }

  @override
  Future<void> approveReview(String reviewId, {String? moderatorId}) async {
    await _reviews.doc(reviewId).update({
      'status': 'approved',
      if (moderatorId != null) 'moderatedBy': moderatorId,
      'moderatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> rejectReview(String reviewId, {String? moderatorId, String? reason}) async {
    await _reviews.doc(reviewId).update({
      'status': 'rejected',
      if (moderatorId != null) 'moderatedBy': moderatorId,
      if (reason != null) 'moderationReason': reason,
      'moderatedAt': FieldValue.serverTimestamp(),
    });
  }
}
