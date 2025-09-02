import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import * as nodemailer from 'nodemailer';
import * as twilio from 'twilio';

// Initialize Firebase Admin
admin.initializeApp();

// Email configuration (SendGrid/Postmark)
const emailTransporter = nodemailer.createTransporter({
  service: 'gmail', // Change to your email service
  auth: {
    user: functions.config().email?.user,
    pass: functions.config().email?.password,
  },
});

// Twilio configuration for WhatsApp
const twilioClient = twilio(
  functions.config().twilio?.account_sid,
  functions.config().twilio?.auth_token
);

// Send push notification via FCM
export const sendPushNotification = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { userId, tenantId, title, body, data: notificationData, imageUrl } = data;

    if (!userId || !title || !body) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
    }

    // Get user's FCM tokens
    const tokensDoc = await admin.firestore()
      .collection('fcm_tokens')
      .doc(`${userId}_${tenantId}`)
      .get();

    if (!tokensDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'User FCM tokens not found');
    }

    const tokens = tokensDoc.data()?.tokens || [];
    if (tokens.length === 0) {
      throw new functions.https.HttpsError('failed-precondition', 'No FCM tokens found for user');
    }

    // Prepare notification message
    const message: admin.messaging.MulticastMessage = {
      tokens: tokens,
      notification: {
        title: title,
        body: body,
        imageUrl: imageUrl,
      },
      data: notificationData || {},
      android: {
        notification: {
          icon: 'ic_launcher',
          color: '#4CAF50',
          clickAction: 'FLUTTER_NOTIFICATION_CLICK',
        },
      },
      apns: {
        payload: {
          aps: {
            badge: 1,
            sound: 'default',
          },
        },
      },
    };

    // Send notification
    const response = await admin.messaging().sendMulticast(message);
    
    // Log results
    console.log('Successfully sent messages:', response.successCount);
    console.log('Failed to send messages:', response.failureCount);

    // Update notification status in Firestore
    await admin.firestore()
      .collection('notifications')
      .add({
        userId: userId,
        tenantId: tenantId,
        title: title,
        body: body,
        type: 'push',
        status: 'sent',
        data: notificationData,
        imageUrl: imageUrl,
        channels: ['push'],
        scheduledAt: admin.firestore.FieldValue.serverTimestamp(),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    return {
      success: true,
      successCount: response.successCount,
      failureCount: response.failureCount,
    };

  } catch (error) {
    console.error('Error sending push notification:', error);
    throw new functions.https.HttpsError('internal', 'Failed to send push notification');
  }
});

// Send email notification
export const sendEmailNotification = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { userId, tenantId, to, subject, body, htmlBody, from } = data;

    if (!to || !subject || !body) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
    }

    // Get user's email preferences
    const preferencesDoc = await admin.firestore()
      .collection('notification_preferences')
      .where('userId', '==', userId)
      .where('tenantId', '==', tenantId)
      .limit(1)
      .get();

    if (!preferencesDoc.empty) {
      const preferences = preferencesDoc.docs[0].data();
      if (!preferences.emailEnabled) {
        throw new functions.https.HttpsError('failed-precondition', 'Email notifications disabled for user');
      }
    }

    // Prepare email options
    const mailOptions = {
      from: from || functions.config().email?.from || 'noreply@yourapp.com',
      to: to,
      subject: subject,
      text: body,
      html: htmlBody || body,
    };

    // Send email
    const info = await emailTransporter.sendMail(mailOptions);

    // Update notification status in Firestore
    await admin.firestore()
      .collection('notifications')
      .add({
        userId: userId,
        tenantId: tenantId,
        title: subject,
        body: body,
        type: 'email',
        status: 'sent',
        data: { messageId: info.messageId },
        channels: ['email'],
        scheduledAt: admin.firestore.FieldValue.serverTimestamp(),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    return {
      success: true,
      messageId: info.messageId,
    };

  } catch (error) {
    console.error('Error sending email notification:', error);
    throw new functions.https.HttpsError('internal', 'Failed to send email notification');
  }
});

// Send WhatsApp notification
export const sendWhatsAppNotification = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    const { userId, tenantId, to, body, from } = data;

    if (!to || !body) {
      throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
    }

    // Get user's WhatsApp preferences
    const preferencesDoc = await admin.firestore()
      .collection('notification_preferences')
      .where('userId', '==', userId)
      .where('tenantId', '==', tenantId)
      .limit(1)
      .get();

    if (!preferencesDoc.empty) {
      const preferences = preferencesDoc.docs[0].data();
      if (!preferences.whatsappEnabled) {
        throw new functions.https.HttpsError('failed-precondition', 'WhatsApp notifications disabled for user');
      }
    }

    // Send WhatsApp message via Twilio
    const message = await twilioClient.messages.create({
      body: body,
      from: `whatsapp:${from || functions.config().twilio?.whatsapp_number}`,
      to: `whatsapp:${to}`,
    });

    // Update notification status in Firestore
    await admin.firestore()
      .collection('notifications')
      .add({
        userId: userId,
        tenantId: tenantId,
        title: 'WhatsApp Message',
        body: body,
        type: 'whatsapp',
        status: 'sent',
        data: { messageSid: message.sid },
        channels: ['whatsapp'],
        scheduledAt: admin.firestore.FieldValue.serverTimestamp(),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    return {
      success: true,
      messageSid: message.sid,
    };

  } catch (error) {
    console.error('Error sending WhatsApp notification:', error);
    throw new functions.https.HttpsError('internal', 'Failed to send WhatsApp notification');
  }
});

// Send bulk notifications
export const sendBulkNotifications = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication and admin role
    if (!context.auth) {
      throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
    }

    // Check if user is admin
    const userDoc = await admin.firestore()
      .collection('users')
      .doc(context.auth.uid)
      .get();

    if (!userDoc.exists || userDoc.data()?.role !== 'admin') {
      throw new functions.https.HttpsError('permission-denied', 'Admin access required');
    }

    const { notifications, tenantId } = data;

    if (!notifications || !Array.isArray(notifications) || !tenantId) {
      throw new functions.https.HttpsError('invalid-argument', 'Invalid parameters');
    }

    const results = [];

    for (const notification of notifications) {
      try {
        const { userId, title, body, channels, data: notificationData, imageUrl } = notification;

        // Get user preferences
        const preferencesDoc = await admin.firestore()
          .collection('notification_preferences')
          .where('userId', '==', userId)
          .where('tenantId', '==', tenantId)
          .limit(1)
          .get();

        if (preferencesDoc.empty) continue;

        const preferences = preferencesDoc.docs[0].data();
        const enabledChannels = [];

        if (preferences.pushEnabled && channels.includes('push')) {
          enabledChannels.push('push');
        }
        if (preferences.emailEnabled && channels.includes('email')) {
          enabledChannels.push('email');
        }
        if (preferences.whatsappEnabled && channels.includes('whatsapp')) {
          enabledChannels.push('whatsapp');
        }

        if (enabledChannels.length === 0) continue;

        // Send through enabled channels
        for (const channel of enabledChannels) {
          try {
            switch (channel) {
              case 'push':
                await sendPushNotification({
                  userId,
                  tenantId,
                  title,
                  body,
                  data: notificationData,
                  imageUrl,
                });
                break;
              case 'email':
                // Get user email from user document
                const userEmailDoc = await admin.firestore()
                  .collection('users')
                  .doc(userId)
                  .get();
                
                if (userEmailDoc.exists && userEmailDoc.data()?.email) {
                  await sendEmailNotification({
                    userId,
                    tenantId,
                    to: userEmailDoc.data()?.email,
                    subject: title,
                    body,
                  });
                }
                break;
              case 'whatsapp':
                // Get user phone from user document
                const userPhoneDoc = await admin.firestore()
                  .collection('users')
                  .doc(userId)
                  .get();
                
                if (userPhoneDoc.exists && userPhoneDoc.data()?.phone) {
                  await sendWhatsAppNotification({
                    userId,
                    tenantId,
                    to: userPhoneDoc.data()?.phone,
                    body,
                  });
                }
                break;
            }
          } catch (channelError) {
            console.error(`Error sending ${channel} notification:`, channelError);
          }
        }

        results.push({ userId, success: true });

      } catch (notificationError) {
        console.error('Error processing notification:', notificationError);
        results.push({ userId: notification.userId, success: false, error: notificationError.message });
      }
    }

    return {
      success: true,
      results,
    };

  } catch (error) {
    console.error('Error sending bulk notifications:', error);
    throw new functions.https.HttpsError('internal', 'Failed to send bulk notifications');
  }
});

// Scheduled notification handler
export const processScheduledNotifications = functions.pubsub.schedule('every 1 minutes').onRun(async (context) => {
  try {
    const now = admin.firestore.Timestamp.now();
    
    // Get scheduled notifications that are due
    const scheduledNotifications = await admin.firestore()
      .collection('scheduled_notifications')
      .where('scheduledAt', '<=', now)
      .where('status', '==', 'pending')
      .limit(100)
      .get();

    if (scheduledNotifications.empty) {
      console.log('No scheduled notifications to process');
      return null;
    }

    console.log(`Processing ${scheduledNotifications.size} scheduled notifications`);

    for (const doc of scheduledNotifications.docs) {
      try {
        const notification = doc.data();
        
        // Send notification based on channels
        for (const channel of notification.channels) {
          try {
            switch (channel) {
              case 'push':
                await sendPushNotification({
                  userId: notification.userId,
                  tenantId: notification.tenantId,
                  title: notification.title,
                  body: notification.body,
                  data: notification.data,
                  imageUrl: notification.imageUrl,
                });
                break;
              case 'email':
                // Implementation similar to bulk notifications
                break;
              case 'whatsapp':
                // Implementation similar to bulk notifications
                break;
            }
          } catch (channelError) {
            console.error(`Error sending ${channel} notification:`, channelError);
          }
        }

        // Update status to sent
        await doc.ref.update({
          status: 'sent',
          sentAt: now,
          updatedAt: now,
        });

        // Move to notifications collection
        await admin.firestore()
          .collection('notifications')
          .add({
            ...notification,
            status: 'sent',
            sentAt: now,
            updatedAt: now,
          });

        // Delete from scheduled notifications
        await doc.ref.delete();

      } catch (error) {
        console.error('Error processing scheduled notification:', error);
        
        // Update status to failed
        await doc.ref.update({
          status: 'failed',
          updatedAt: now,
        });
      }
    }

    return null;

  } catch (error) {
    console.error('Error in scheduled notification handler:', error);
    return null;
  }
});
