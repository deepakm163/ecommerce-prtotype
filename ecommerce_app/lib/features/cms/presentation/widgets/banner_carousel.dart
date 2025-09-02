import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/cms_providers.dart';

class BannerCarousel extends ConsumerWidget {
  final String tenantId;
  final String slot; // e.g., home_top
  const BannerCarousel({super.key, required this.tenantId, required this.slot});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(activeBannersProvider({'tenantId': tenantId, 'slot': slot}));
    return bannersAsync.when(
      data: (banners) {
        if (banners.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 160,
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.9),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final b = banners[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(b.imageUrl, fit: BoxFit.cover),
                      if (b.linkUrl != null)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: FilledButton.icon(
                            onPressed: () {
                              // TODO: open link with url_launcher
                            },
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Learn more'),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
      error: (e, s) => const SizedBox.shrink(),
    );
  }
}
