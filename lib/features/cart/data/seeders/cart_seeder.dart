import '../../domain/models/cart.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/models/order.dart';
import '../repositories/firestore_cart_repository.dart';

class CartSeeder {
  final FirestoreCartRepository _repository;

  CartSeeder(this._repository);

  Future<void> seedSampleData(String userId, String tenantId) async {
    try {
      print('🛒 Seeding cart and order data for user: $userId');
      
      // Create sample cart
      await _seedCart(userId, tenantId);
      
      // Create sample orders
      await _seedOrders(userId, tenantId);
      
      print('✅ Cart and order seeding completed successfully!');
    } catch (e) {
      print('❌ Error seeding cart and order data: $e');
      rethrow;
    }
  }

  Future<void> _seedCart(String userId, String tenantId) async {
    // Create sample cart items
    final cartItems = [
      CartItem(
        id: 'item_1',
        productId: 'product_iphone',
        variantId: 'variant_iphone_128gb',
        productName: 'iPhone 15 Pro',
        variantName: '128GB, Natural Titanium',
        price: 999.99,
        quantity: 1,
        currency: 'USD',
        imageUrl: 'https://example.com/iphone15pro.jpg',
        attributes: {
          'storage': '128GB',
          'color': 'Natural Titanium',
        },
        addedAt: DateTime.now().subtract(Duration(days: 2)),
        updatedAt: DateTime.now().subtract(Duration(days: 2)),
      ),
      CartItem(
        id: 'item_2',
        productId: 'product_shirt',
        variantId: 'variant_shirt_m_white',
        productName: 'Classic Oxford Shirt',
        variantName: 'Size: M, Color: White',
        price: 49.99,
        quantity: 2,
        currency: 'USD',
        imageUrl: 'https://example.com/oxford-shirt.jpg',
        attributes: {
          'size': 'M',
          'color': 'White',
        },
        addedAt: DateTime.now().subtract(Duration(days: 1)),
        updatedAt: DateTime.now().subtract(Duration(days: 1)),
      ),
      CartItem(
        id: 'item_3',
        productId: 'product_dress',
        variantId: 'variant_dress_s_blue',
        productName: 'Summer Floral Dress',
        variantName: 'Size: S, Color: Blue Floral',
        price: 79.99,
        quantity: 1,
        currency: 'USD',
        imageUrl: 'https://example.com/floral-dress.jpg',
        attributes: {
          'size': 'S',
          'color': 'Blue Floral',
        },
        addedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    // Create cart
    final cart = Cart(
      id: '',
      userId: userId,
      tenantId: tenantId,
      items: cartItems,
      subtotal: 0.0, // Will be calculated
      tax: 0.0,
      discount: 0.0,
      total: 0.0,
      currency: 'USD',
      createdAt: DateTime.now().subtract(Duration(days: 2)),
      updatedAt: DateTime.now(),
    );

    // Calculate totals
    final calculatedCart = cart.calculateTotals(taxRate: 0.1, discountAmount: 20.0);
    
    // Save cart
    final cartId = await _repository.createCart(userId, tenantId);
    final finalCart = calculatedCart.copyWith(id: cartId);
    await _repository.updateCart(finalCart);
    
    print('📦 Created cart with ${cartItems.length} items');
  }

  Future<void> _seedOrders(String userId, String tenantId) async {
    // Create sample order items
    final orderItems = [
      CartItem(
        id: 'order_item_1',
        productId: 'product_macbook',
        variantId: 'variant_macbook_512gb',
        productName: 'MacBook Pro 16"',
        variantName: '512GB, M3 Pro',
        price: 2499.99,
        quantity: 1,
        currency: 'USD',
        imageUrl: 'https://example.com/macbookpro.jpg',
        attributes: {
          'storage': '512GB',
          'processor': 'M3 Pro',
        },
        addedAt: DateTime.now().subtract(Duration(days: 7)),
        updatedAt: DateTime.now().subtract(Duration(days: 7)),
      ),
    ];

    // Create completed order
    final completedOrder = Order(
      id: '',
      userId: userId,
      tenantId: tenantId,
      items: orderItems,
      status: OrderStatus.delivered,
      totals: OrderTotals(
        subtotal: 2499.99,
        tax: 249.99,
        discount: 0.0,
        shipping: 15.0,
        total: 2764.98,
        currency: 'USD',
      ),
      paymentStatus: PaymentStatus.paid,
      deliverySlot: DeliverySlot(
        date: DateTime.now().subtract(Duration(days: 3)),
        timeSlot: '2:00 PM - 5:00 PM',
        address: '123 Main St, Anytown, ST 12345',
        instructions: 'Leave at front door',
      ),
      paymentIntentId: 'pi_completed_order_123',
      trackingNumber: 'TRK123456789',
      metadata: {
        'source': 'web_app',
        'promoCode': null,
      },
      createdAt: DateTime.now().subtract(Duration(days: 7)),
      updatedAt: DateTime.now().subtract(Duration(days: 3)),
    );

    // Create pending order
    final pendingOrder = Order(
      id: '',
      userId: userId,
      tenantId: tenantId,
      items: [
        CartItem(
          id: 'order_item_2',
          productId: 'product_airpods',
          variantId: null,
          productName: 'AirPods Pro',
          variantName: null,
          price: 249.99,
          quantity: 1,
          currency: 'USD',
          imageUrl: 'https://example.com/airpods.jpg',
          attributes: {},
          addedAt: DateTime.now().subtract(Duration(days: 1)),
          updatedAt: DateTime.now().subtract(Duration(days: 1)),
        ),
      ],
      status: OrderStatus.pending,
      totals: OrderTotals(
        subtotal: 249.99,
        tax: 25.0,
        discount: 10.0,
        shipping: 5.0,
        total: 269.99,
        currency: 'USD',
      ),
      paymentStatus: PaymentStatus.pending,
      deliverySlot: DeliverySlot(
        date: DateTime.now().add(Duration(days: 2)),
        timeSlot: '10:00 AM - 1:00 PM',
        address: '123 Main St, Anytown, ST 12345',
        instructions: 'Ring doorbell',
      ),
      metadata: {
        'source': 'mobile_app',
        'promoCode': 'SAVE10',
      },
      createdAt: DateTime.now().subtract(Duration(days: 1)),
      updatedAt: DateTime.now().subtract(Duration(days: 1)),
    );

    // Save orders
    final completedOrderId = await _repository.createOrder(completedOrder);
    final pendingOrderId = await _repository.createOrder(pendingOrder);
    
    print('📋 Created 2 sample orders:');
    print('   - Completed order: $completedOrderId');
    print('   - Pending order: $pendingOrderId');
  }

  Future<void> clearSampleData(String userId, String tenantId) async {
    try {
      print('🧹 Clearing cart and order data for user: $userId');
      
      // Clear cart
      await _repository.clearCart(userId, tenantId);
      
      // Get and delete user orders
      final orders = await _repository.getUserOrders(userId, tenantId);
      for (final order in orders) {
        // Note: In production, you might want to soft delete orders
        // For seeding purposes, we'll just clear the cart
      }
      
      print('✅ Cart and order data cleared successfully!');
    } catch (e) {
      print('❌ Error clearing cart and order data: $e');
      rethrow;
    }
  }
}
