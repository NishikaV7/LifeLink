// ========================================
// CHAT SERVICE (WITH NOTIFICATIONS)
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../utils/constants.dart';
import 'notification_service.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // ========== CREATE OR GET EXISTING CHAT ==========
  Future<String?> createChat({
    required String donorId,
    required String donorName,
    required String recipientId,
    required String recipientName,
  }) async {
    try {
      // Check if chat already exists
      QuerySnapshot existingChats = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('donorId', isEqualTo: donorId)
          .where('recipientId', isEqualTo: recipientId)
          .get();

      if (existingChats.docs.isNotEmpty) {
        return existingChats.docs.first.id;
      }

      // Check reverse
      QuerySnapshot reverseChats = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('donorId', isEqualTo: recipientId)
          .where('recipientId', isEqualTo: donorId)
          .get();

      if (reverseChats.docs.isNotEmpty) {
        return reverseChats.docs.first.id;
      }

      // Create new chat
      ChatModel chat = ChatModel(
        id: '',
        donorId: donorId,
        donorName: donorName,
        recipientId: recipientId,
        recipientName: recipientName,
      );

      DocumentReference docRef = await _firestore
          .collection(AppConstants.chatsCollection)
          .add(chat.toMap());
      
      print('✅ Chat created: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating chat: $e');
      return null;
    }
  }

  // ========== SEND MESSAGE (WITH NOTIFICATION) ==========
  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String message,
  }) async {
    try {
      MessageModel msg = MessageModel(
        id: '',
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        message: message,
      );

      // Add message to subcollection
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection('messages')
          .add(msg.toMap());

      // Update chat's last message
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({
        'lastMessage': message,
        'lastMessageTime': DateTime.now().toIso8601String(),
      });

      // ✅ SEND NOTIFICATION TO OTHER USER
      await _sendMessageNotification(chatId, senderId, senderName, message);

      print('✅ Message sent successfully');
      return true;
    } catch (e) {
      print('❌ Error sending message: $e');
      return false;
    }
  }

  // ✅ SEND MESSAGE NOTIFICATION
  Future<void> _sendMessageNotification(
    String chatId,
    String senderId,
    String senderName,
    String message,
  ) async {
    try {
      // Get chat data to find recipient
      DocumentSnapshot chatDoc = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .get();

      if (!chatDoc.exists) return;

      Map<String, dynamic> chatData = chatDoc.data() as Map<String, dynamic>;
      
      // Determine recipient (opposite of sender)
      String recipientId = senderId == chatData['donorId'] 
          ? chatData['recipientId'] 
          : chatData['donorId'];

      // Don't send notification for system messages
      if (message.contains('✅') || message.contains('🎉')) {
        print('⏭️ Skipping notification for system message');
        return;
      }

      // Send notification
      await _notificationService.sendNotificationToUser(
        userId: recipientId,
        title: '💬 New Message from $senderName',
        body: message,
        type: 'chat_message',
        data: {
          'chatId': chatId,
          'senderId': senderId,
          'senderName': senderName,
        },
      );

      print('✅ Message notification sent to recipient');
    } catch (e) {
      print('❌ Error sending message notification: $e');
    }
  }

  // ========== GET USER'S CHATS ==========
  Stream<List<ChatModel>> getUserChats(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('donorId', isEqualTo: userId)
        .snapshots()
        .asyncMap((donorChats) async {
      // Also get chats where user is recipient
      QuerySnapshot recipientChats = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('recipientId', isEqualTo: userId)
          .get();

      List<ChatModel> allChats = [];

      // Add donor chats
      for (var doc in donorChats.docs) {
        allChats.add(ChatModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
      }

      // Add recipient chats
      for (var doc in recipientChats.docs) {
        allChats.add(ChatModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
      }

      // Sort by last message time
      allChats.sort((a, b) {
        if (a.lastMessageTime == null) return 1;
        if (b.lastMessageTime == null) return -1;
        return b.lastMessageTime!.compareTo(a.lastMessageTime!);
      });

      return allChats;
    });
  }

  // ========== GET MESSAGES FOR A CHAT ==========
  Stream<List<MessageModel>> getChatMessages(String chatId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // ========== MARK MESSAGES AS READ ==========
  Future<void> markAsRead(String chatId, String userId) async {
    try {
      QuerySnapshot unreadMessages = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection('messages')
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in unreadMessages.docs) {
        await doc.reference.update({'isRead': true});
      }
      
      print('✅ Messages marked as read');
    } catch (e) {
      print('❌ Error marking as read: $e');
    }
  }

  // ========== DELETE CHAT ==========
  Future<void> deleteChat(String chatId) async {
    try {
      // Delete all messages first
      QuerySnapshot messages = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection('messages')
          .get();

      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      // Delete chat document
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .delete();
      
      print('✅ Chat deleted');
    } catch (e) {
      print('❌ Error deleting chat: $e');
    }
  }
}