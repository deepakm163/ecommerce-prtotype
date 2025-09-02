import '../models/review.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class ReviewRepository {
  Future<List<Review>> getProductReviews(String productId, {int? limit, DocumentSnapshot? lastDocument});
  Future<double> getProductAverageRating(String productId);
  Future<Map<int, int>> getRatingBreakdown(String productId);
  Future<Review?> getUserReviewForProduct(String productId, String userId);
  Future<void> createReview(Review review);
  Future<void> updateReview(String reviewId, Map<String, dynamic> updates);
  Future<void> deleteReview(String reviewId);
  Future<void> approveReview(String reviewId, {String? moderatorId});
  Future<void> rejectReview(String reviewId, {String? moderatorId, String? reason});
}
