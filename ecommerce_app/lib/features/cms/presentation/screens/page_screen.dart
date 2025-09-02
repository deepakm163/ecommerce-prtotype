import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/cms_providers.dart';

class PageScreen extends ConsumerWidget {
  final String tenantId;
  final String slug;
  const PageScreen({super.key, required this.tenantId, required this.slug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageAsync = ref.watch(pageBySlugProvider({'tenantId': tenantId, 'slug': slug}));
    return Scaffold(
      appBar: AppBar(title: Text(slug)),
      body: pageAsync.when(
        data: (page) {
          if (page == null) {
            return const Center(child: Text('Page not found'));
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(page.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  // For now, show markdown as plain text. Integrate a markdown renderer later.
                  Text(page.bodyMarkdown),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading page: $e')),
      ),
    );
  }
}
