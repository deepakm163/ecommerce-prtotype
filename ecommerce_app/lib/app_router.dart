import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/admin/presentation/routes/admin_routes.dart';
import 'features/reviews/presentation/widgets/review_list.dart';
import 'features/reviews/presentation/screens/write_review_screen.dart';
import 'features/cms/presentation/screens/page_screen.dart';
import 'features/cms/presentation/widgets/banner_carousel.dart';
import 'features/returns/presentation/screens/return_request_form_screen.dart';
import 'features/restaurant/presentation/screens/order_menu_page.dart';

// Placeholder screens for public routes
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // TODO: tenantId from context/auth
    const tenantId = 'demo_tenant';
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 8),
          BannerCarousel(tenantId: tenantId, slot: 'home_top'),
          SizedBox(height: 16),
          Center(child: Text('Home')), 
        ],
      ),
    );
  }
}

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Search')));
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Categories')));
}

class CategorySlugScreen extends StatelessWidget {
  const CategorySlugScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Category Detail')));
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // In a real app, extract productId from state.pathParameters['id']
    final productId = 'demo_product';
    final userId = 'demo_user'; // replace with auth user
    return Scaffold(
      appBar: AppBar(title: const Text('Product Detail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Product content here'),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Reviews', style: Theme.of(context).textTheme.titleLarge),
              TextButton.icon(
                onPressed: () {
                  context.push('/p/$productId/review');
                },
                icon: const Icon(Icons.rate_review),
                label: const Text('Write a review'),
              ),
            ],
          ),
          ReviewList(productId: productId),
        ],
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Cart')));
}

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Checkout')));
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Orders')));
}

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // In a real app, derive orderId from route
    final orderId = 'demo_order';
    final userId = 'demo_user';
    return Scaffold(
      appBar: AppBar(title: const Text('Order Detail')),
      body: Center(
        child: FilledButton.icon(
          onPressed: () {
            context.push('/orders/$orderId/return');
          },
          icon: const Icon(Icons.undo),
          label: const Text('Request a return'),
        ),
      ),
    );
  }
}

class TrackScreen extends StatelessWidget {
  const TrackScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Track Shipment')));
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Profile')));
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Login')));
}

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Addresses')));
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Support')));
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      // Public routes
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
      GoRoute(path: '/categories', builder: (context, state) => const CategoriesScreen()),
      GoRoute(path: '/c/:slug', builder: (context, state) => const CategorySlugScreen()),
      GoRoute(path: '/p/:id', builder: (context, state) => const ProductDetailScreen()),
      GoRoute(
        path: '/p/:id/review',
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          // TODO: get userId from auth provider
          const userId = 'demo_user';
          return WriteReviewScreen(productId: productId, userId: userId);
        },
      ),
      GoRoute(
        path: '/pages/:slug',
        builder: (context, state) {
          final slug = state.pathParameters['slug']!;
          // TODO: tenant from provider
          const tenantId = 'demo_tenant';
          return PageScreen(tenantId: tenantId, slug: slug);
        },
      ),
      GoRoute(
        path: '/table/:code',
        builder: (context, state) {
          final code = state.pathParameters['code']!;
          // TODO: tenant from provider
          const tenantId = 'demo_tenant';
          return OrderMenuPage(tenantId: tenantId, tableCode: code);
        },
      ),
      GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
      GoRoute(path: '/checkout', builder: (context, state) => const CheckoutScreen()),
      GoRoute(path: '/orders', builder: (context, state) => const OrdersScreen()),
      GoRoute(path: '/orders/:id', builder: (context, state) => const OrderDetailScreen()),
      GoRoute(
        path: '/orders/:id/return',
        builder: (context, state) {
          final orderId = state.pathParameters['id']!;
          // TODO: auth user & tenant
          const userId = 'demo_user';
          const tenantId = 'demo_tenant';
          return ReturnRequestFormScreen(orderId: orderId, userId: userId, tenantId: tenantId);
        },
      ),
      GoRoute(path: '/track/:token', builder: (context, state) => const TrackScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/profile/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/profile/addresses', builder: (context, state) => const AddressesScreen()),
      GoRoute(path: '/support', builder: (context, state) => const SupportScreen()),
      // Admin routes
      ...AdminRoutes.getRoutes(),
    ],
    initialLocation: '/',
  );
});
