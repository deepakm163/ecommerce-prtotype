import 'package:flutter/material.dart';
import '../routes/admin_routes.dart';

class AdminHeader extends StatelessWidget {
  final String currentSection;
  final VoidCallback onToggleSidebar;

  const AdminHeader({
    super.key,
    required this.currentSection,
    required this.onToggleSidebar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Sidebar toggle button (for mobile)
          IconButton(
            onPressed: onToggleSidebar,
            icon: const Icon(Icons.menu),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey[100],
              foregroundColor: Colors.grey[700],
            ),
          ),
          const SizedBox(width: 16),
          // Section title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AdminRoutes.getSectionTitle(currentSection),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                if (currentSection != 'dashboard') ...[
                  const SizedBox(height: 2),
                  Text(
                    'Manage ${AdminRoutes.getSectionTitle(currentSection).toLowerCase()}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Action buttons
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    switch (currentSection) {
      case 'dashboard':
        return _buildDashboardActions(context);
      case 'orders':
        return _buildOrderActions(context);
      case 'products':
        return _buildProductActions(context);
      case 'drivers':
        return _buildDriverActions(context);
      case 'themes':
        return _buildThemeActions(context);
      case 'settings':
        return _buildSettingActions(context);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDashboardActions(BuildContext context) {
    return Row(
      children: [
        // Date range picker
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement date range picker
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Date range picker not implemented yet')),
            );
          },
          icon: const Icon(Icons.date_range, size: 18),
          label: const Text('Last 30 Days'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.grey[700],
            elevation: 0,
          ),
        ),
        const SizedBox(width: 12),
        // Export button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement export functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Export functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.download, size: 18),
          label: const Text('Export'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderActions(BuildContext context) {
    return Row(
      children: [
        // Filter button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement filter functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Filter functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.filter_list, size: 18),
          label: const Text('Filter'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.grey[700],
            elevation: 0,
          ),
        ),
        const SizedBox(width: 12),
        // Create order button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement create order functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Create order functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Create Order'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildProductActions(BuildContext context) {
    return Row(
      children: [
        // Search field
        Container(
          width: 300,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Create product button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement create product functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Create product functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Create Product'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildDriverActions(BuildContext context) {
    return Row(
      children: [
        // Filter button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement filter functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Filter functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.filter_list, size: 18),
          label: const Text('Filter'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.grey[700],
            elevation: 0,
          ),
        ),
        const SizedBox(width: 12),
        // Add driver button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement add driver functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Add driver functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Driver'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeActions(BuildContext context) {
    return Row(
      children: [
        // Preview button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement preview functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Preview functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.preview, size: 18),
          label: const Text('Preview'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.grey[700],
            elevation: 0,
          ),
        ),
        const SizedBox(width: 12),
        // Create theme button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement create theme functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Create theme functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Create Theme'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingActions(BuildContext context) {
    return Row(
      children: [
        // Save button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement save functionality
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Save functionality not implemented yet')),
            );
          },
          icon: const Icon(Icons.save, size: 18),
          label: const Text('Save Changes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
      ],
    );
  }
}
