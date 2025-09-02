import 'package:cloud_firestore/cloud_firestore.dart';

class CmsPage {
  final String id;
  final String tenantId;
  final String slug;
  final String title;
  final String bodyMarkdown;
  final Map<String, dynamic>? seo;
  final bool published;
  final DateTime createdAt;
  final DateTime? updatedAt;

  CmsPage({
    required this.id,
    required this.tenantId,
    required this.slug,
    required this.title,
    required this.bodyMarkdown,
    this.seo,
    this.published = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory CmsPage.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CmsPage(
      id: doc.id,
      tenantId: d['tenantId'] ?? '',
      slug: d['slug'] ?? '',
      title: d['title'] ?? '',
      bodyMarkdown: d['bodyMarkdown'] ?? '',
      seo: d['seo'] as Map<String, dynamic>?,
      published: d['published'] == true,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tenantId': tenantId,
      'slug': slug,
      'title': title,
      'bodyMarkdown': bodyMarkdown,
      'seo': seo,
      'published': published,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    }..removeWhere((k, v) => v == null);
  }
}
