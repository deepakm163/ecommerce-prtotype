import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/review.dart';
import '../../data/providers/review_providers.dart';

class WriteReviewScreen extends ConsumerStatefulWidget {
  final String productId;
  final String userId;
  const WriteReviewScreen({super.key, required this.productId, required this.userId});

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  int _rating = 5;
  String? _title;
  String? _body;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Write a review')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Rate this product', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (i) {
                final starValue = i + 1;
                return IconButton(
                  icon: Icon(
                    Icons.star,
                    color: starValue <= _rating ? Colors.amber[600] : Colors.grey[300],
                  ),
                  onPressed: () {
                    setState(() => _rating = starValue);
                  },
                );
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Title'),
              onSaved: (v) => _title = v?.trim(),
              maxLength: 80,
            ),
            const SizedBox(height: 8),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Your review'),
              onSaved: (v) => _body = v?.trim(),
              maxLines: 6,
              maxLength: 1000,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Please write something about the product';
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: const Text('Submit review'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _submitting = true);
    try {
      final repo = ref.read(reviewRepositoryProvider);
      final review = Review(
        id: '',
        productId: widget.productId,
        userId: widget.userId,
        rating: _rating,
        title: _title,
        body: _body,
        status: ReviewStatus.pending,
        createdAt: DateTime.now(),
      );
      await repo.createReview(review);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted. Pending approval.')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit review: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
