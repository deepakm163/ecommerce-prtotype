import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../routes/admin_routes.dart';

class AdminSidebar extends StatelessWidget {
  final bool isCollapsed;
  final String currentSection;
  final VoidCallback onToggleCollapse;

  const AdminSidebar({
    super.key,
    required this.isCollapsed,
    required this.currentSection,
    required this.onToggleCollapse,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isCollapsed ? 70 : 250,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(context),
          const Divider(height: 1),
          // Navigation items
          Expanded(
            child: _buildNavigationItems(context),
          ),
          // Footer
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (!isCollapsed) ...[
            Icon(
              Icons.admin_panel_settings,
              color: Theme.of(context).primaryColor,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Admin Panel',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
          ],
          IconButton(
            onPressed: onToggleCollapse,
            icon: Icon(
              isCollapsed ? Icons.chevron_right : Icons.chevron_left,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationItems(BuildContext context) {
    final navigationItems = [
      {
        'section': 'dashboard',
        'title': 'Dashboard',
        'icon': Icons.dashboard,
        'route': AdminRoutes.admin,
      },
      {
        'section': 'orders',
        'title': 'Orders',
        'icon': Icons.shopping_cart,
        'route': AdminRoutes.adminOrders,
      },
      {
        'section': 'products',
        'title': 'Products',
        'icon': Icons.inventory,
        'route': AdminRoutes.adminProducts,
      },
      {
        'section': 'drivers',
        'title': 'Drivers',
        'icon': Icons.local_shipping,
        'route': AdminRoutes.adminDrivers,
      },
      {
        'section': 'themes',
        'title': 'Themes',
        'icon': Icons.palette,
        'route': AdminRoutes.adminThemes,
      },
      {
        'section': 'settings',
        'title': 'Settings',
        'icon': Icons.settings,
        'route': AdminRoutes.adminSettings,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: navigationItems.length,
      itemBuilder: (context, index) {
        final item = navigationItems[index];
        final isSelected = currentSection == item['section'];
        
        return _buildNavigationItem(
          context,
          item: item,
          isSelected: isSelected,
        );
      },
    );
  }

  Widget _buildNavigationItem(
    BuildContext context, {
    required Map<String, dynamic> item,
    required bool isSelected,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          item['icon'] as IconData,
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[600],
        ),
        title: isCollapsed
            ? null
            : Text(
                item['title'] as String,
                style: TextStyle(
                  color: isSelected ? Theme.of(context).primaryColor : Colors.grey[800],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
        onTap: () {
          context.go(item['route'] as String);
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: isCollapsed ? 8 : 16,
          vertical: 8,
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Divider(height: 1),
          const SizedBox(height: 8),
          if (!isCollapsed) ...[
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin User',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'admin@example.com',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          // Logout button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: Implement logout functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logout functionality not implemented yet')),
                );
              },
              icon: const Icon(Icons.logout, size: 18),
              label: isCollapsed ? null : const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[50],
                foregroundColor: Colors.red[700],
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
