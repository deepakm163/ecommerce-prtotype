import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers/restaurant_providers.dart';

class OrderMenuPage extends ConsumerWidget {
  final String tenantId;
  final String tableCode;
  const OrderMenuPage({super.key, required this.tenantId, required this.tableCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menusAsync = ref.watch(activeMenusProvider(tenantId));
    return Scaffold(
      appBar: AppBar(title: Text('Table $tableCode')),
      body: menusAsync.when(
        data: (menus) {
          if (menus.isEmpty) return const Center(child: Text('No active menus'));
          return ListView.builder(
            itemCount: menus.length,
            itemBuilder: (context, i) {
              final menu = menus[i];
              final itemsAsync = ref.watch(menuItemsProvider(menu.id));
              return ExpansionTile(
                title: Text(menu.name),
                children: [
                  itemsAsync.when(
                    data: (items) => Column(
                      children: items.map((it) => ListTile(
                        title: Text(it.productId),
                        subtitle: it.section != null ? Text(it.section!) : null,
                        trailing: const Icon(Icons.add),
                        onTap: () {
                          // TODO: add to current order/cart for this table
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to order (demo)')),
                          );
                        },
                      )).toList(),
                    ),
                    loading: () => const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    ),
                    error: (e, s) => Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text('Failed to load items: $e'),
                    ),
                  ),
                ],
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Failed to load menus: $e')),
      ),
    );
  }
}
