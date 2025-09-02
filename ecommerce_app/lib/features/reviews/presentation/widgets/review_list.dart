import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/review_providers.dart';
import '../../domain/models/review.dart';

class ReviewList extends ConsumerWidget {
  final String productId;
  const ReviewList({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(productReviewsProvider({'productId': productId, 'limit': 20}));
    final avgAsync = ref.watch(productAverageRatingProvider(productId));
    final breakdownAsync = ref.watch(ratingBreakdownProvider(productId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Header(avgAsync: avgAsync, breakdownAsync: breakdownAsync),
        const SizedBox(height: 12),
        reviewsAsync.when(
          data: (reviews) => reviews.isEmpty
              ? _Empty()
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) => _ReviewTile(review: reviews[i]),
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) => Text('Failed to load reviews: $e'),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final AsyncValue<double> avgAsync;
  final AsyncValue<Map<int, int>> breakdownAsync;
  const _Header({required this.avgAsync, required this.breakdownAsync});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            avgAsync.when(
              data: (avg) => Row(
                children: [
                  Icon(Icons.star, color: Colors.amber[600]),
                  const SizedBox(width: 6),
                  Text(avg.toStringAsFixed(1), style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
              loading: () => const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2)),
              error: (e, s) => const Text('-'),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: breakdownAsync.when(
                data: (b) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(5, (i) {
                    final star = 5 - i;
                    final count = b[star] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(width: 36, child: Text('$star★')),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: (count > 0) ? (count / (b.values.fold<int>(0, (a, c) => a + c)).clamp(1, 1<<30)) : 0,
                              backgroundColor: Colors.grey[200],
                              color: Colors.amber[600],
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('$count'),
                        ],
                      ),
                    );
                  }),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text(review.rating.toString())),
      title: Text(review.title ?? 'No title'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (review.body != null) Text(review.body!),
          Text(
            _formatDate(review.createdAt),
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('No reviews yet'),
          const SizedBox(height: 4),
          Text(
            'Be the first to write a review.',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
