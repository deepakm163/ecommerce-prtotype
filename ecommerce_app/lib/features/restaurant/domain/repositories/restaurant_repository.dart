import '../models/menu.dart';
import '../models/menu_item.dart';
import '../models/table_order.dart';

abstract class RestaurantRepository {
  // Menus
  Future<List<Menu>> getActiveMenus(String tenantId);
  Future<void> createMenu(Menu menu);
  Future<void> updateMenu(String menuId, Map<String, dynamic> updates);
  Future<void> deleteMenu(String menuId);

  // Menu items
  Future<List<MenuItemModel>> getMenuItems(String menuId);
  Future<void> createMenuItem(MenuItemModel item);
  Future<void> updateMenuItem(String itemId, Map<String, dynamic> updates);
  Future<void> deleteMenuItem(String itemId);

  // Table orders
  Future<TableOrder?> getTableOrderByCode(String tableCode);
  Future<void> createTableOrder(TableOrder order);
  Future<void> updateTableOrderStatus(String tableOrderId, String status);
}
