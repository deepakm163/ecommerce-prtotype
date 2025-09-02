import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../reviews/data/providers/review_providers.dart';
import '../../../returns/data/providers/return_providers.dart';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Orders Management',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Coming soon...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
            ),
            const SizedBox(height: 32),
            Text('Quick review moderation (demo)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    const reviewId = 'demo_review';
                    await ref.read(reviewRepositoryProvider).approveReview(reviewId);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Review approved')));
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Approve'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    const reviewId = 'demo_review';
                    await ref.read(reviewRepositoryProvider).rejectReview(reviewId, reason: 'Inappropriate content');
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Review rejected')));
                  },
                  icon: const Icon(Icons.close),
                  label: const Text('Reject'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text('Quick RMA actions (demo)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    const returnId = 'demo_return';
                    await ref.read(returnRepositoryProvider).approveReturn(returnId, refundAmount: 0);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Return approved')));
                  },
                  icon: const Icon(Icons.done_all),
                  label: const Text('Approve RMA'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    const returnId = 'demo_return';
                    await ref.read(returnRepositoryProvider).rejectReturn(returnId, reason: 'Not eligible');
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Return rejected')));
                  },
                  icon: const Icon(Icons.block),
                  label: const Text('Reject RMA'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    const returnId = 'demo_return';
                    await ref.read(returnRepositoryProvider).markRefunded(returnId, refundAmount: 42.0);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Refund marked')));
                  },
                  icon: const Icon(Icons.attach_money),
                  label: const Text('Mark Refunded'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
