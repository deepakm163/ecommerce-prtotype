# Cart & Checkout System

A comprehensive cart and checkout system for multi-tenant e-commerce applications with Stripe payment integration.

## 🏗️ Architecture

The system follows Clean Architecture principles with clear separation of concerns:

```
lib/features/cart/
├── domain/           # Business logic and entities
│   ├── models/       # Data models (Cart, CartItem, Order)
│   ├── repositories/ # Repository interfaces
│   └── usecases/     # Business use cases
├── data/             # Data layer implementation
│   └── repositories/ # Firestore repository implementation
└── presentation/     # UI components (to be implemented)
```

## 📊 Data Models

### CartItem
- **id**: Unique identifier
- **productId**: Product reference
- **variantId**: Product variant reference (optional)
- **productName**: Product name for display
- **variantName**: Variant name for display
- **price**: Item price
- **quantity**: Item quantity
- **currency**: Price currency
- **imageUrl**: Product image URL
- **attributes**: Flexible variant attributes
- **addedAt/updatedAt**: Timestamps

### Cart
- **id**: Unique identifier
- **userId**: User reference
- **tenantId**: Multi-tenant support
- **items**: List of cart items
- **subtotal**: Subtotal amount
- **tax**: Tax amount
- **discount**: Discount amount
- **total**: Total amount
- **currency**: Currency code
- **createdAt/updatedAt**: Timestamps

### Order
- **id**: Unique identifier
- **userId**: User reference
- **tenantId**: Multi-tenant support
- **items**: List of order items (copied from cart)
- **status**: Order status (pending, confirmed, processing, shipped, delivered, cancelled, refunded)
- **totals**: Order totals breakdown
- **paymentStatus**: Payment status (pending, paid, failed, refunded, partiallyRefunded)
- **deliverySlot**: Delivery information
- **paymentIntentId**: Stripe payment intent ID
- **trackingNumber**: Shipping tracking number
- **metadata**: Flexible order metadata
- **createdAt/updatedAt**: Timestamps

## 🔥 Firestore Collections

### Carts
```json
{
  "id": "cart_id",
  "userId": "user_123",
  "tenantId": "tenant_456",
  "items": [
    {
      "id": "item_1",
      "productId": "product_123",
      "variantId": "variant_456",
      "productName": "iPhone 15 Pro",
      "variantName": "Size: M, Color: White",
      "price": 999.99,
      "quantity": 1,
      "currency": "USD",
      "imageUrl": "https://example.com/image.jpg",
      "attributes": {"size": "M", "color": "White"},
      "addedAt": "2025-01-01T00:00:00Z",
      "updatedAt": "2025-01-01T00:00:00Z"
    }
  ],
  "subtotal": 999.99,
  "tax": 99.99,
  "discount": 0.0,
  "total": 1099.98,
  "currency": "USD",
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

### Orders
```json
{
  "id": "order_id",
  "userId": "user_123",
  "tenantId": "tenant_456",
  "items": [...],
  "status": "pending",
  "totals": {
    "subtotal": 999.99,
    "tax": 99.99,
    "discount": 0.0,
    "shipping": 10.0,
    "total": 1109.98,
    "currency": "USD"
  },
  "paymentStatus": "pending",
  "deliverySlot": {
    "date": "2025-01-02T00:00:00Z",
    "timeSlot": "9:00 AM - 12:00 PM",
    "address": "123 Main St, City, State",
    "instructions": "Leave at front door"
  },
  "paymentIntentId": "pi_1234567890",
  "trackingNumber": "TRK123456789",
  "metadata": {
    "source": "mobile_app",
    "promoCode": "SAVE10"
  },
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

## 🚀 Usage Examples

### Adding Items to Cart
```dart
final addToCartUseCase = AddToCartUseCase(repository);
await addToCartUseCase.call(
  userId: 'user_123',
  tenantId: 'tenant_456',
  productId: 'product_123',
  variantId: 'variant_456',
  productName: 'iPhone 15 Pro',
  variantName: 'Size: M, Color: White',
  price: 999.99,
  quantity: 1,
  currency: 'USD',
  imageUrl: 'https://example.com/image.jpg',
  attributes: {'size': 'M', 'color': 'White'},
);
```

### Managing Cart
```dart
final manageCartUseCase = ManageCartUseCase(repository);

// Get cart
final cart = await manageCartUseCase.getCart('user_123', 'tenant_456');

// Update item quantity
await manageCartUseCase.updateItemQuantity(
  userId: 'user_123',
  tenantId: 'tenant_456',
  itemId: 'item_1',
  quantity: 2,
);

// Remove item
await manageCartUseCase.removeItem(
  userId: 'user_123',
  tenantId: 'tenant_456',
  itemId: 'item_1',
);

// Clear cart
await manageCartUseCase.clearCart('user_123', 'tenant_456');
```

### Checkout Process
```dart
final checkoutUseCase = CheckoutUseCase(repository);

// Create order from cart
final order = await checkoutUseCase.call(
  userId: 'user_123',
  tenantId: 'tenant_456',
  taxRate: 0.1, // 10% tax
  discountAmount: 50.0,
  shippingCost: 10.0,
  deliverySlot: DeliverySlot(
    date: DateTime.now().add(Duration(days: 1)),
    timeSlot: '9:00 AM - 12:00 PM',
    address: '123 Main St, City, State',
    instructions: 'Leave at front door',
  ),
  metadata: {
    'source': 'mobile_app',
    'promoCode': 'SAVE10',
  },
);
```

### Payment Processing
```dart
final paymentUseCase = ProcessPaymentUseCase(repository);

// Create payment intent
final paymentIntentId = await paymentUseCase.createPaymentIntent(
  orderId: 'order_123',
  amount: 1109.98,
  currency: 'USD',
);

// Confirm payment (after Stripe payment succeeds)
await paymentUseCase.confirmPayment(
  orderId: 'order_123',
  paymentIntentId: paymentIntentId,
);

// Refund order
await paymentUseCase.refundOrder(
  orderId: 'order_123',
  amount: 500.0, // Partial refund
);
```

### Order Management
```dart
final orderUseCase = ManageOrdersUseCase(repository);

// Get user orders
final orders = await orderUseCase.getUserOrders('user_123', 'tenant_456');

// Update order status
await orderUseCase.updateOrderStatus('order_123', OrderStatus.shipped);

// Add tracking number
await orderUseCase.updateOrderTracking('order_123', 'TRK123456789');

// Cancel order
await orderUseCase.cancelOrder('order_123');
```

## 💳 Stripe Integration

The system integrates with Stripe through Firebase Functions:

### Firebase Functions
- **createPaymentIntent**: Creates a Stripe payment intent
- **confirmPayment**: Confirms payment and updates order status
- **refundOrder**: Processes refunds through Stripe

### Payment Flow
1. User initiates checkout
2. Order is created in Firestore
3. Payment intent is created via Firebase Function
4. User completes payment on frontend
5. Payment confirmation updates order status
6. Inventory is automatically reserved/released

## 🔐 Security Rules

### Cart Security
- Users can only access their own carts
- Cart operations require authentication
- Automatic cleanup of abandoned carts

### Order Security
- Users can read their own orders
- Admins can read all orders in their tenant
- Order updates require proper permissions
- Payment operations are secured through Firebase Functions

## 📱 Features

- **Multi-tenant Support**: Complete tenant isolation
- **Real-time Updates**: Cart and order updates in real-time
- **Inventory Management**: Automatic stock reservation and release
- **Payment Processing**: Secure Stripe integration
- **Order Tracking**: Full order lifecycle management
- **Delivery Management**: Flexible delivery slot system
- **Tax Calculation**: Configurable tax rates
- **Discount System**: Support for various discount types
- **Analytics**: Order status tracking and reporting

## 🔮 Future Enhancements

- **Abandoned Cart Recovery**: Email reminders for abandoned carts
- **Wishlist Integration**: Save items for later
- **Bulk Operations**: Bulk order processing
- **Advanced Analytics**: Sales reporting and insights
- **Multi-currency Support**: Dynamic currency conversion
- **Subscription Orders**: Recurring order support
- **Gift Cards**: Gift card integration
- **Loyalty Points**: Points-based rewards system

## 🧪 Testing

The system is designed for easy testing with:
- Mock repository implementations
- Comprehensive error handling
- Unit test coverage for all use cases
- Integration tests for payment flows

## 📚 Dependencies

- `cloud_firestore`: Firestore database operations
- `cloud_functions`: Firebase Functions integration
- `flutter_stripe`: Stripe payment processing
- `flutter_riverpod`: State management (to be implemented)
- `go_router`: Navigation (to be implemented)

## 🚀 Getting Started

1. Ensure Firebase is properly configured
2. Deploy Firebase Functions with Stripe integration
3. Deploy Firestore security rules
4. Configure Stripe webhook endpoints
5. Implement UI components using the use cases

## 📞 Support

For questions or issues, refer to the main project documentation or create an issue in the project repository.
