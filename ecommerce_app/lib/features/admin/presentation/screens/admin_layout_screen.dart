import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../routes/admin_routes.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_header.dart';

class AdminLayoutScreen extends ConsumerStatefulWidget {
  final Widget child;

  const AdminLayoutScreen({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AdminLayoutScreen> createState() => _AdminLayoutScreenState();
}

class _AdminLayoutScreenState extends ConsumerState<AdminLayoutScreen> {
  bool _isSidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).uri.toString();
    final currentSection = AdminRoutes.getCurrentSection(currentLocation);

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AdminSidebar(
            isCollapsed: _isSidebarCollapsed,
            currentSection: currentSection,
            onToggleCollapse: () {
              setState(() {
                _isSidebarCollapsed = !_isSidebarCollapsed;
              });
            },
          ),
          // Main content area
          Expanded(
            child: Column(
              children: [
                // Header
                AdminHeader(
                  currentSection: currentSection,
                  onToggleSidebar: () {
                    setState(() {
                      _isSidebarCollapsed = !_isSidebarCollapsed;
                    });
                  },
                ),
                // Content
                Expanded(
                  child: Container(
                    color: Colors.grey[50],
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
