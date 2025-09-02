import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../../domain/models/menu.dart';
import '../../domain/models/menu_item.dart';
import '../../domain/models/table_order.dart';

class FirestoreRestaurantRepository implements RestaurantRepository {
  final FirebaseFirestore _firestore;
  FirestoreRestaurantRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<Menu>> getActiveMenus(String tenantId) async {
    final now = Timestamp.fromDate(DateTime.now());
    final snap = await _firestore
        .collection('menus')
        .where('tenantId', isEqualTo: tenantId)
        .where('activeFrom', isLessThanOrEqualTo: now)
        .where('activeTo', isGreaterThanOrEqualTo: now)
        .get();
    return snap.docs.map((d) => Menu.fromFirestore(d)).toList();
  }

  @override
  Future<void> createMenu(Menu menu) async {
    final doc = _firestore.collection('menus').doc();
    await doc.set(menu.toFirestore());
  }

  @override
  Future<void> updateMenu(String menuId, Map<String, dynamic> updates) async {
    await _firestore.collection('menus').doc(menuId).update(updates);
  }

  @override
  Future<void> deleteMenu(String menuId) async {
    await _firestore.collection('menus').doc(menuId).delete();
  }

  @override
  Future<List<MenuItemModel>> getMenuItems(String menuId) async {
    final snap = await _firestore
        .collection('menu_items')
        .where('menuId', isEqualTo: menuId)
        .orderBy('section')
        .orderBy('position')
        .get();
    return snap.docs.map((d) => MenuItemModel.fromFirestore(d)).toList();
  }

  @override
  Future<void> createMenuItem(MenuItemModel item) async {
    final doc = _firestore.collection('menu_items').doc();
    await doc.set(item.toFirestore());
  }

  @override
  Future<void> updateMenuItem(String itemId, Map<String, dynamic> updates) async {
    await _firestore.collection('menu_items').doc(itemId).update(updates);
  }

  @override
  Future<void> deleteMenuItem(String itemId) async {
    await _firestore.collection('menu_items').doc(itemId).delete();
  }

  @override
  Future<TableOrder?> getTableOrderByCode(String tableCode) async {
    final q = await _firestore
        .collection('table_orders')
        .where('tableCode', isEqualTo: tableCode)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return TableOrder.fromFirestore(q.docs.first);
  }

  @override
  Future<void> createTableOrder(TableOrder order) async {
    final doc = _firestore.collection('table_orders').doc();
    await doc.set(order.toFirestore());
  }

  @override
  Future<void> updateTableOrderStatus(String tableOrderId, String status) async {
    await _firestore.collection('table_orders').doc(tableOrderId).update({'status': status});
  }
}
