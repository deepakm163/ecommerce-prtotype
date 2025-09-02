import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/firestore_return_repository.dart';
import '../../domain/repositories/return_repository.dart';
import '../../domain/models/return_request.dart';

final returnRepositoryProvider = Provider<ReturnRepository>((ref) {
  return FirestoreReturnRepository(firestore: FirebaseFirestore.instance);
});

final userReturnsProvider = FutureProvider.family<List<ReturnRequest>, String>((ref, userId) async {
  final repo = ref.watch(returnRepositoryProvider);
  return repo.getUserReturns(userId);
});
