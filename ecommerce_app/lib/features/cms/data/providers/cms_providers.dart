import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/firestore_cms_repository.dart';
import '../../domain/repositories/cms_repository.dart';
import '../../domain/models/page.dart';
import '../../domain/models/banner.dart';

final cmsRepositoryProvider = Provider<CmsRepository>((ref) {
  return FirestoreCmsRepository(firestore: FirebaseFirestore.instance);
});

final pageBySlugProvider = FutureProvider.family<CmsPage?, Map<String, String>>((ref, params) async {
  final repo = ref.watch(cmsRepositoryProvider);
  return repo.getPageBySlug(params['tenantId']!, params['slug']!);
});

final activeBannersProvider = FutureProvider.family<List<CmsBanner>, Map<String, String?>>((ref, params) async {
  final repo = ref.watch(cmsRepositoryProvider);
  return repo.getActiveBanners(params['tenantId']!, slot: params['slot']);
});
