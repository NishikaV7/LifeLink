// ========================================
// CHAT MODELS (UPDATED WITH DONATION TRACKING)
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';

// ========== CHAT MODEL ==========
class ChatModel {
  final String id;
  final String donorId;
  final String donorName;
  final String recipientId;
  final String recipientName;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final DateTime createdAt;
  
  // ✅ NEW: Donation tracking
  final bool donorAgreed;
  final bool donationCompleted;
  final DateTime? donationDate;

  ChatModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.recipientId,
    required this.recipientName,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    DateTime? createdAt,
    this.donorAgreed = false,
    this.donationCompleted = false,
    this.donationDate,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'donorId': donorId,
      'donorName': donorName,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'unreadCount': unreadCount,
      'createdAt': createdAt.toIso8601String(),
      'donorAgreed': donorAgreed,
      'donationCompleted': donationCompleted,
      'donationDate': donationDate?.toIso8601String(),
    };
  }

  factory ChatModel.fromMap(Map<String, dynamic> map, String docId) {
    return ChatModel(
      id: docId,
      donorId: map['donorId'] ?? '',
      donorName: map['donorName'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.parse(map['lastMessageTime'])
          : null,
      unreadCount: map['unreadCount'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      donorAgreed: map['donorAgreed'] ?? false,
      donationCompleted: map['donationCompleted'] ?? false,
      donationDate: map['donationDate'] != null
          ? DateTime.parse(map['donationDate'])
          : null,
    );
  }
}

// ========== MESSAGE MODEL (UNCHANGED) ==========
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.message,
    DateTime? timestamp,
    this.isRead = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map, String docId) {
    return MessageModel(
      id: docId,
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      message: map['message'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      isRead: map['isRead'] ?? false,
    );
  }
}