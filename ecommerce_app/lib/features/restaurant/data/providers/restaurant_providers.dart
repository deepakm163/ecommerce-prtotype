import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/firestore_restaurant_repository.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../../domain/models/menu.dart';
import '../../domain/models/menu_item.dart';
import '../../domain/models/table_order.dart';

final restaurantRepositoryProvider = Provider<RestaurantRepository>((ref) {
  return FirestoreRestaurantRepository(firestore: FirebaseFirestore.instance);
});

final activeMenusProvider = FutureProvider.family<List<Menu>, String>((ref, tenantId) async {
  final repo = ref.watch(restaurantRepositoryProvider);
  return repo.getActiveMenus(tenantId);
});

final menuItemsProvider = FutureProvider.family<List<MenuItemModel>, String>((ref, menuId) async {
  final repo = ref.watch(restaurantRepositoryProvider);
  return repo.getMenuItems(menuId);
});

final tableOrderByCodeProvider = FutureProvider.family<TableOrder?, String>((ref, code) async {
  final repo = ref.watch(restaurantRepositoryProvider);
  return repo.getTableOrderByCode(code);
});
