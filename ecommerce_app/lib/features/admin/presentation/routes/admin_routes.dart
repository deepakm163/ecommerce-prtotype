import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/admin_orders_screen.dart';
import '../screens/admin_products_screen.dart';
import '../screens/admin_drivers_screen.dart';
import '../screens/admin_themes_screen.dart';
import '../screens/admin_settings_screen.dart';
import '../screens/admin_layout_screen.dart';

class AdminRoutes {
  static const String admin = '/admin';
  static const String adminOrders = '/admin/orders';
  static const String adminProducts = '/admin/products';
  static const String adminDrivers = '/admin/drivers';
  static const String adminThemes = '/admin/themes';
  static const String adminSettings = '/admin/settings';

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: admin,
        builder: (context, state) => const AdminLayoutScreen(
          child: AdminDashboardScreen(),
        ),
        routes: [
          GoRoute(
            path: 'orders',
            builder: (context, state) => const AdminLayoutScreen(
              child: AdminOrdersScreen(),
            ),
          ),
          GoRoute(
            path: 'products',
            builder: (context, state) => const AdminLayoutScreen(
              child: AdminProductsScreen(),
            ),
          ),
          GoRoute(
            path: 'drivers',
            builder: (context, state) => const AdminLayoutScreen(
              child: AdminDriversScreen(),
            ),
          ),
          GoRoute(
            path: 'themes',
            builder: (context, state) => const AdminLayoutScreen(
              child: AdminThemesScreen(),
            ),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const AdminLayoutScreen(
              child: AdminSettingsScreen(),
            ),
          ),
        ],
      ),
    ];
  }

  static void navigateToAdmin(BuildContext context) {
    context.go(admin);
  }

  static void navigateToOrders(BuildContext context) {
    context.go(adminOrders);
  }

  static void navigateToProducts(BuildContext context) {
    context.go(adminProducts);
  }

  static void navigateToDrivers(BuildContext context) {
    context.go(adminDrivers);
  }

  static void navigateToThemes(BuildContext context) {
    context.go(adminThemes);
  }

  static void navigateToSettings(BuildContext context) {
    context.go(adminSettings);
  }

  static bool isAdminRoute(String location) {
    return location.startsWith(admin);
  }

  static String getCurrentSection(String location) {
    if (location == admin) return 'dashboard';
    if (location == adminOrders) return 'orders';
    if (location == adminProducts) return 'products';
    if (location == adminDrivers) return 'drivers';
    if (location == adminThemes) return 'themes';
    if (location == adminSettings) return 'settings';
    return 'dashboard';
  }

  static String getSectionTitle(String section) {
    switch (section) {
      case 'dashboard':
        return 'Dashboard';
      case 'orders':
        return 'Orders';
      case 'products':
        return 'Products';
      case 'drivers':
        return 'Drivers';
      case 'themes':
        return 'Themes';
      case 'settings':
        return 'Settings';
      default:
        return 'Dashboard';
    }
  }

  static IconData getSectionIcon(String section) {
    switch (section) {
      case 'dashboard':
        return Icons.dashboard;
      case 'orders':
        return Icons.shopping_cart;
      case 'products':
        return Icons.inventory;
      case 'drivers':
        return Icons.local_shipping;
      case 'themes':
        return Icons.palette;
      case 'settings':
        return Icons.settings;
      default:
        return Icons.dashboard;
    }
  }
}
