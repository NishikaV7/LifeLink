const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// ✅ Send notification when blood request is created
exports.sendBloodRequestNotification = functions.firestore
  .document('blood_requests/{requestId}')
  .onCreate(async (snap, context) => {
    const request = snap.data();
    
    // Find matching donors
    const donorsSnapshot = await admin.firestore()
      .collection('users')
      .where('bloodType', '==', request.bloodType)
      .where('role', 'in', ['donor', 'both'])
      .where('isAvailable', '==', true)
      .get();
    
    const tokens = [];
    donorsSnapshot.forEach(doc => {
      const donor = doc.data();
      if (donor.fcmToken) {
        tokens.push(donor.fcmToken);
      }
    });
    
    if (tokens.length === 0) {
      console.log('No donors with FCM tokens found');
      return null;
    }
    
    const message = {
      notification: {
        title: `🩸 ${request.urgencyLevel.toUpperCase()} Blood Request`,
        body: `${request.requesterName} needs ${request.bloodType} at ${request.hospitalName}`,
      },
      data: {
        type: 'blood_request',
        requestId: context.params.requestId,
        urgency: request.urgencyLevel,
      },
    };
    
    // Send to multiple devices
    const response = await admin.messaging().sendToDevice(tokens, message);
    console.log(`✅ Sent ${response.successCount} notifications`);
    
    return response;
  });

// ✅ Send notification when donor agrees
exports.sendDonorAgreedNotification = functions.firestore
  .document('chats/{chatId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    
    // Check if donorAgreed changed from false to true
    if (!before.donorAgreed && after.donorAgreed) {
      // Get recipient's FCM token
      const recipientDoc = await admin.firestore()
        .collection('users')
        .doc(after.recipientId)
        .get();
      
      if (!recipientDoc.exists) return null;
      
      const recipient = recipientDoc.data();
      if (!recipient.fcmToken) return null;
      
      const message = {
        notification: {
          title: '✅ Donor Agreed!',
          body: `${after.donorName} has agreed to donate blood!`,
        },
        data: {
          type: 'donor_agreed',
          chatId: context.params.chatId,
        },
        token: recipient.fcmToken,
      };
      
      const response = await admin.messaging().send(message);
      console.log('✅ Donor agreed notification sent');
      
      return response;
    }
    
    return null;
  });

// ✅ Send notification on new chat message
exports.sendChatMessageNotification = functions.firestore
  .document('chats/{chatId}/messages/{messageId}')
  .onCreate(async (snap, context) => {
    const message = snap.data();
    
    // Get chat data
    const chatDoc = await admin.firestore()
      .collection('chats')
      .doc(context.params.chatId)
      .get();
    
    if (!chatDoc.exists) return null;
    
    const chat = chatDoc.data();
    
    // Determine recipient
    const recipientId = message.senderId === chat.donorId 
      ? chat.recipientId 
      : chat.donorId;
    
    // Get recipient's FCM token
    const recipientDoc = await admin.firestore()
      .collection('users')
      .doc(recipientId)
      .get();
    
    if (!recipientDoc.exists) return null;
    
    const recipient = recipientDoc.data();
    if (!recipient.fcmToken) return null;
    
    const notification = {
      notification: {
        title: `💬 ${message.senderName}`,
        body: message.message,
      },
      data: {
        type: 'chat_message',
        chatId: context.params.chatId,
      },
      token: recipient.fcmToken,
    };
    
    const response = await admin.messaging().send(notification);
    console.log('✅ Chat message notification sent');
    
    return response;
  });