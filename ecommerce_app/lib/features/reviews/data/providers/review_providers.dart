import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/firestore_review_repository.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/models/review.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return FirestoreReviewRepository(firestore: FirebaseFirestore.instance);
});

final productReviewsProvider = FutureProvider.family<List<Review>, Map<String, dynamic>>((ref, params) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getProductReviews(
    params['productId'] as String,
    limit: params['limit'] as int?,
    lastDocument: params['lastDocument'] as DocumentSnapshot?,
  );
});

final productAverageRatingProvider = FutureProvider.family<double, String>((ref, productId) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getProductAverageRating(productId);
});

final ratingBreakdownProvider = FutureProvider.family<Map<int, int>, String>((ref, productId) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getRatingBreakdown(productId);
});
