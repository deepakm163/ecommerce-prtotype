import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../domain/models/cart.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/models/order.dart';
import '../../domain/repositories/cart_repository.dart';

class FirestoreCartRepository implements CartRepository {
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  FirestoreCartRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _functions = functions ?? FirebaseFunctions.instance;

  // Cart operations
  @override
  Future<Cart?> getCart(String userId, String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('carts')
          .where('userId', isEqualTo: userId)
          .where('tenantId', isEqualTo: tenantId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return Cart.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get cart: $e');
    }
  }

  @override
  Future<Cart> createCart(String userId, String tenantId) async {
    try {
      final cart = Cart(
        id: '',
        userId: userId,
        tenantId: tenantId,
        items: [],
        subtotal: 0.0,
        tax: 0.0,
        discount: 0.0,
        total: 0.0,
        currency: 'USD',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docRef = await _firestore
          .collection('carts')
          .add(cart.toFirestore());

      return cart.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to create cart: $e');
    }
  }

  @override
  Future<void> updateCart(Cart cart) async {
    try {
      await _firestore
          .collection('carts')
          .doc(cart.id)
          .update(cart.toFirestore());
    } catch (e) {
      throw Exception('Failed to update cart: $e');
    }
  }

  @override
  Future<void> deleteCart(String cartId) async {
    try {
      await _firestore
          .collection('carts')
          .doc(cartId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete cart: $e');
    }
  }

  @override
  Future<void> clearCart(String userId, String tenantId) async {
    try {
      final cart = await getCart(userId, tenantId);
      if (cart != null) {
        final emptyCart = cart.copyWith(
          items: [],
          subtotal: 0.0,
          tax: 0.0,
          discount: 0.0,
          total: 0.0,
          updatedAt: DateTime.now(),
        );
        await updateCart(emptyCart);
      }
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  // Cart item operations
  @override
  Future<void> addItemToCart(String userId, String tenantId, CartItem item) async {
    try {
      Cart cart = await getCart(userId, tenantId) ?? await createCart(userId, tenantId);
      
      // Check if item already exists
      final existingItem = cart.getItem(item.productId, item.variantId);
      
      if (existingItem != null) {
        // Update quantity
        final updatedItems = cart.items.map((cartItem) {
          if (cartItem.id == existingItem.id) {
            return cartItem.copyWith(
              quantity: cartItem.quantity + item.quantity,
              updatedAt: DateTime.now(),
            );
          }
          return cartItem;
        }).toList();
        
        cart = cart.copyWith(items: updatedItems);
      } else {
        // Add new item
        final newItem = item.copyWith(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          addedAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        cart = cart.copyWith(
          items: [...cart.items, newItem],
        );
      }
      
      // Recalculate totals
      cart = await calculateCartTotals(cart);
      await updateCart(cart);
    } catch (e) {
      throw Exception('Failed to add item to cart: $e');
    }
  }

  @override
  Future<void> updateCartItem(String userId, String tenantId, String itemId, int quantity) async {
    try {
      final cart = await getCart(userId, tenantId);
      if (cart == null) return;

      if (quantity <= 0) {
        await removeItemFromCart(userId, tenantId, itemId);
        return;
      }

      final updatedItems = cart.items.map((item) {
        if (item.id == itemId) {
          return item.copyWith(
            quantity: quantity,
            updatedAt: DateTime.now(),
          );
        }
        return item;
      }).toList();

      final updatedCart = cart.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );

      final recalculatedCart = await calculateCartTotals(updatedCart);
      await updateCart(recalculatedCart);
    } catch (e) {
      throw Exception('Failed to update cart item: $e');
    }
  }

  @override
  Future<void> removeItemFromCart(String userId, String tenantId, String itemId) async {
    try {
      final cart = await getCart(userId, tenantId);
      if (cart == null) return;

      final updatedItems = cart.items.where((item) => item.id != itemId).toList();
      final updatedCart = cart.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );

      final recalculatedCart = await calculateCartTotals(updatedCart);
      await updateCart(recalculatedCart);
    } catch (e) {
      throw Exception('Failed to remove item from cart: $e');
    }
  }

  @override
  Future<void> removeProductFromCart(String userId, String tenantId, String productId, [String? variantId]) async {
    try {
      final cart = await getCart(userId, tenantId);
      if (cart == null) return;

      final updatedItems = cart.items.where((item) {
        if (variantId != null) {
          return !(item.productId == productId && item.variantId == variantId);
        }
        return !(item.productId == productId && item.variantId == null);
      }).toList();

      final updatedCart = cart.copyWith(
        items: updatedItems,
        updatedAt: DateTime.now(),
      );

      final recalculatedCart = await calculateCartTotals(updatedCart);
      await updateCart(recalculatedCart);
    } catch (e) {
      throw Exception('Failed to remove product from cart: $e');
    }
  }

  // Cart calculations
  @override
  Future<Cart> calculateCartTotals(Cart cart, {double taxRate = 0.0, double discountAmount = 0.0}) async {
    try {
      return cart.calculateTotals(taxRate: taxRate, discountAmount: discountAmount);
    } catch (e) {
      throw Exception('Failed to calculate cart totals: $e');
    }
  }

  // Order operations
  @override
  Future<String> createOrder(Order order) async {
    try {
      final docRef = await _firestore
          .collection('orders')
          .add(order.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  @override
  Future<Order?> getOrder(String orderId) async {
    try {
      final doc = await _firestore
          .collection('orders')
          .doc(orderId)
          .get();

      if (doc.exists) {
        return Order.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get order: $e');
    }
  }

  @override
  Future<List<Order>> getUserOrders(String userId, String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where('tenantId', isEqualTo: tenantId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user orders: $e');
    }
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({
        'status': status.toString().split('.').last,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  @override
  Future<void> updatePaymentStatus(String orderId, PaymentStatus status) async {
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({
        'paymentStatus': status.toString().split('.').last,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }

  @override
  Future<void> updateOrderTracking(String orderId, String trackingNumber) async {
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({
        'trackingNumber': trackingNumber,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update order tracking: $e');
    }
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    try {
      await updateOrderStatus(orderId, OrderStatus.cancelled);
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  // Payment operations
  @override
  Future<String> createPaymentIntent(String orderId, double amount, String currency) async {
    try {
      final callable = _functions.httpsCallable('createPaymentIntent');
      final result = await callable.call({
        'orderId': orderId,
        'amount': (amount * 100).round(), // Convert to cents
        'currency': currency.toLowerCase(),
      });

      final paymentIntentId = result.data['paymentIntentId'] as String;
      
      // Update order with payment intent ID
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({
        'paymentIntentId': paymentIntentId,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return paymentIntentId;
    } catch (e) {
      throw Exception('Failed to create payment intent: $e');
    }
  }

  @override
  Future<void> confirmPayment(String orderId, String paymentIntentId) async {
    try {
      final callable = _functions.httpsCallable('confirmPayment');
      await callable.call({
        'orderId': orderId,
        'paymentIntentId': paymentIntentId,
      });

      // Update order status
      await updatePaymentStatus(orderId, PaymentStatus.paid);
      await updateOrderStatus(orderId, OrderStatus.confirmed);
    } catch (e) {
      throw Exception('Failed to confirm payment: $e');
    }
  }

  @override
  Future<void> refundOrder(String orderId, {double? amount}) async {
    try {
      final callable = _functions.httpsCallable('refundOrder');
      await callable.call({
        'orderId': orderId,
        'amount': amount != null ? (amount * 100).round() : null,
      });

      // Update order status
      await updatePaymentStatus(orderId, PaymentStatus.refunded);
      await updateOrderStatus(orderId, OrderStatus.refunded);
    } catch (e) {
      throw Exception('Failed to refund order: $e');
    }
  }

  // Analytics
  @override
  Future<int> getCartItemCount(String userId, String tenantId) async {
    try {
      final cart = await getCart(userId, tenantId);
      return cart?.itemCount ?? 0;
    } catch (e) {
      throw Exception('Failed to get cart item count: $e');
    }
  }

  @override
  Future<List<Order>> getOrdersByStatus(String tenantId, OrderStatus status) async {
    try {
      final querySnapshot = await _firestore
          .collection('orders')
          .where('tenantId', isEqualTo: tenantId)
          .where('status', isEqualTo: status.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get orders by status: $e');
    }
  }

  @override
  Future<Map<String, int>> getOrderStatusCounts(String tenantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('orders')
          .where('tenantId', isEqualTo: tenantId)
          .get();

      final counts = <String, int>{};
      for (final doc in querySnapshot.docs) {
        final status = doc.data()['status'] as String;
        counts[status] = (counts[status] ?? 0) + 1;
      }

      return counts;
    } catch (e) {
      throw Exception('Failed to get order status counts: $e');
    }
  }
}
