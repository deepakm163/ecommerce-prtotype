import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/return_request.dart';
import '../../data/providers/return_providers.dart';

class ReturnRequestFormScreen extends ConsumerStatefulWidget {
  final String orderId;
  final String userId;
  final String? tenantId;
  const ReturnRequestFormScreen({super.key, required this.orderId, required this.userId, this.tenantId});

  @override
  ConsumerState<ReturnRequestFormScreen> createState() => _ReturnRequestFormScreenState();
}

class _ReturnRequestFormScreenState extends ConsumerState<ReturnRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _reason;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request a return')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Order: ${widget.orderId}'),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Reason for return'),
              maxLines: 4,
              maxLength: 500,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please provide a reason' : null,
              onSaved: (v) => _reason = v?.trim(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: const Text('Submit request'),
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
      final repo = ref.read(returnRepositoryProvider);
      final req = ReturnRequest(
        id: '',
        orderId: widget.orderId,
        userId: widget.userId,
        reason: _reason!,
        status: ReturnStatus.pending,
        requestedAt: DateTime.now(),
        tenantId: widget.tenantId,
      );
      await repo.createReturn(req);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Return request submitted.')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit request: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
