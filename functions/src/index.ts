import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

// Initialize Firebase Admin
admin.initializeApp();

// Export payment functions
export { createPaymentIntent, confirmPayment, refundOrder } from './payment';

// Export notification functions
export { 
  sendPushNotification, 
  sendEmailNotification, 
  sendWhatsAppNotification, 
  sendBulkNotifications,
  processScheduledNotifications 
} from './notifications';
export { logServerEvent, checkApiLatency, checkPaymentFailures, onFirebaseAlerts } from './observability';

// Export other functions as needed
export const helloWorld = functions.https.onRequest((request, response) => {
  functions.logger.info("Hello logs!", {structuredData: true});
  response.send("Hello from Firebase!");
});
