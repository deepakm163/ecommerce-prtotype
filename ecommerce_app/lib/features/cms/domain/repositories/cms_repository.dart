import '../models/page.dart';
import '../models/banner.dart';

abstract class CmsRepository {
  // Pages
  Future<CmsPage?> getPageBySlug(String tenantId, String slug);
  Future<List<CmsPage>> searchPages(String tenantId, {String? query, int? limit});
  Future<void> createPage(CmsPage page);
  Future<void> updatePage(String pageId, Map<String, dynamic> updates);
  Future<void> deletePage(String pageId);

  // Banners
  Future<List<CmsBanner>> getActiveBanners(String tenantId, {String? slot});
  Future<void> createBanner(CmsBanner banner);
  Future<void> updateBanner(String bannerId, Map<String, dynamic> updates);
  Future<void> deleteBanner(String bannerId);
}
