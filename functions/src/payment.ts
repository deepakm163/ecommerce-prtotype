import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import Stripe from 'stripe';

const stripe = new Stripe(functions.config().stripe.secret_key, {
  apiVersion: '2023-10-16',
});

// Create payment intent
export const createPaymentIntent = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { orderId, amount, currency } = data;

    if (!orderId || !amount || !currency) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
    }

    // Verify order exists and belongs to user
    const orderDoc = await admin.firestore().collection('orders').doc(orderId).get();
    if (!orderDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Order not found');
    }

    const orderData = orderDoc.data();
    if (orderData?.userId !== context.auth.uid) {
      throw new functions.https.HttpsError('permission-denied', 'Order does not belong to user');
    }

    // Create payment intent with Stripe
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount, // Amount in cents
      currency: currency.toLowerCase(),
      metadata: {
        orderId: orderId,
        userId: context.auth.uid,
        tenantId: orderData.tenantId,
      },
      automatic_payment_methods: {
        enabled: true,
      },
    });

    return {
      paymentIntentId: paymentIntent.id,
      clientSecret: paymentIntent.client_secret,
    };
  } catch (error) {
    console.error('Error creating payment intent:', error);
    throw new functions.https.HttpsError('internal', 'Failed to create payment intent');
  }
});

// Confirm payment
export const confirmPayment = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { orderId, paymentIntentId } = data;

    if (!orderId || !paymentIntentId) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
    }

    // Verify order exists and belongs to user
    const orderDoc = await admin.firestore().collection('orders').doc(orderId).get();
    if (!orderDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Order not found');
    }

    const orderData = orderDoc.data();
    if (orderData?.userId !== context.auth.uid) {
      throw new functions.https.HttpsError('permission-denied', 'Order does not belong to user');
    }

    // Retrieve payment intent from Stripe
    const paymentIntent = await stripe.paymentIntents.retrieve(paymentIntentId);

    if (paymentIntent.status !== 'succeeded') {
      throw new functions.https.HttpsError('failed-precondition', 'Payment not succeeded');
    }

    // Update order status
    await admin.firestore().collection('orders').doc(orderId).update({
      paymentStatus: 'paid',
      status: 'confirmed',
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Reserve inventory (if needed)
    await reserveInventory(orderData.items);

    return { success: true };
  } catch (error) {
    console.error('Error confirming payment:', error);
    throw new functions.https.HttpsError('internal', 'Failed to confirm payment');
  }
});

// Refund order
export const refundOrder = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { orderId, amount } = data;

    if (!orderId) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing orderId');
    }

    // Verify order exists and belongs to user
    const orderDoc = await admin.firestore().collection('orders').doc(orderId).get();
    if (!orderDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Order not found');
    }

    const orderData = orderDoc.data();
    if (orderData?.userId !== context.auth.uid) {
      throw new functions.https.HttpsError('permission-denied', 'Order does not belong to user');
    }

    if (!orderData?.paymentIntentId) {
      throw new functions.https.HttpsError('failed-precondition', 'No payment intent found');
    }

    // Create refund with Stripe
    const refundData: Stripe.RefundCreateParams = {
      payment_intent: orderData.paymentIntentId,
    };

    if (amount) {
      refundData.amount = amount; // Amount in cents
    }

    const refund = await stripe.refunds.create(refundData);

    // Update order status
    await admin.firestore().collection('orders').doc(orderId).update({
      paymentStatus: refund.amount === orderData.totals.total * 100 ? 'refunded' : 'partiallyRefunded',
      status: 'refunded',
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Release inventory (if needed)
    await releaseInventory(orderData.items);

    return { 
      success: true, 
      refundId: refund.id,
      amount: refund.amount 
    };
  } catch (error) {
    console.error('Error refunding order:', error);
    throw new functions.https.HttpsError('internal', 'Failed to refund order');
  }
});

// Helper function to reserve inventory
async function reserveInventory(items: any[]) {
  const batch = admin.firestore().batch();
  
  for (const item of items) {
    if (item.variantId) {
      const variantRef = admin.firestore().collection('variants').doc(item.variantId);
      const variantDoc = await variantRef.get();
      
      if (variantDoc.exists) {
        const currentStock = variantDoc.data()?.stock || 0;
        const newStock = Math.max(0, currentStock - item.quantity);
        
        batch.update(variantRef, { stock: newStock });
      }
    }
  }
  
  await batch.commit();
}

// Helper function to release inventory
async function releaseInventory(items: any[]) {
  const batch = admin.firestore().batch();
  
  for (const item of items) {
    if (item.variantId) {
      const variantRef = admin.firestore().collection('variants').doc(item.variantId);
      const variantDoc = await variantRef.get();
      
      if (variantDoc.exists) {
        const currentStock = variantDoc.data()?.stock || 0;
        const newStock = currentStock + item.quantity;
        
        batch.update(variantRef, { stock: newStock });
      }
    }
  }
  
  await batch.commit();
}
