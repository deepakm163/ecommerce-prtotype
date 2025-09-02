import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/cms_repository.dart';
import '../../domain/models/page.dart';
import '../../domain/models/banner.dart';

class FirestoreCmsRepository implements CmsRepository {
  final FirebaseFirestore _firestore;
  FirestoreCmsRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<CmsPage?> getPageBySlug(String tenantId, String slug) async {
    final q = await _firestore
        .collection('pages')
        .where('tenantId', isEqualTo: tenantId)
        .where('slug', isEqualTo: slug)
        .where('published', isEqualTo: true)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return CmsPage.fromFirestore(q.docs.first);
  }

  @override
  Future<List<CmsPage>> searchPages(String tenantId, {String? query, int? limit}) async {
    Query col = _firestore
        .collection('pages')
        .where('tenantId', isEqualTo: tenantId)
        .where('published', isEqualTo: true)
        .orderBy('createdAt', descending: true);
    if (limit != null) col = col.limit(limit);
    // For simplicity; for full-text use an index or Algolia
    final snap = await col.get();
    final pages = snap.docs.map((d) => CmsPage.fromFirestore(d)).toList();
    if (query == null || query.trim().isEmpty) return pages;
    final ql = query.toLowerCase();
    return pages.where((p) => p.title.toLowerCase().contains(ql) || p.slug.toLowerCase().contains(ql)).toList();
  }

  @override
  Future<void> createPage(CmsPage page) async {
    final doc = _firestore.collection('pages').doc();
    await doc.set(page.copyWith(id: doc.id).toFirestore());
  }

  @override
  Future<void> updatePage(String pageId, Map<String, dynamic> updates) async {
    await _firestore.collection('pages').doc(pageId).update(updates);
  }

  @override
  Future<void> deletePage(String pageId) async {
    await _firestore.collection('pages').doc(pageId).delete();
  }

  @override
  Future<List<CmsBanner>> getActiveBanners(String tenantId, {String? slot}) async {
    Query col = _firestore
        .collection('banners')
        .where('tenantId', isEqualTo: tenantId);
    if (slot != null) col = col.where('slot', isEqualTo: slot);
    // schedule filtering will also be applied by security rules, but filter here as well
    final now = Timestamp.fromDate(DateTime.now());
    col = col.where('startAt', isLessThanOrEqualTo: now).where('endAt', isGreaterThanOrEqualTo: now);
    final snap = await col.get();
    return snap.docs.map((d) => CmsBanner.fromFirestore(d)).toList();
  }

  @override
  Future<void> createBanner(CmsBanner banner) async {
    final doc = _firestore.collection('banners').doc();
    await doc.set(banner.copyWith(id: doc.id).toFirestore());
  }

  @override
  Future<void> updateBanner(String bannerId, Map<String, dynamic> updates) async {
    await _firestore.collection('banners').doc(bannerId).update(updates);
  }

  @override
  Future<void> deleteBanner(String bannerId) async {
    await _firestore.collection('banners').doc(bannerId).delete();
  }
}
