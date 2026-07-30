// ========================================
// CHAT DETAIL SCREEN (FIXED WORKFLOW)
// Donor sees "Are you willing to donate?" button
// Recipient sees "Mark as Completed" after donor agrees
// ========================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../../utils/theme.dart';

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String otherPersonName;
  final String otherPersonId;

  const ChatDetailScreen({
    Key? key,
    required this.chatId,
    required this.otherPersonName,
    required this.otherPersonId,
  }) : super(key: key);

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  UserModel? _currentUser;
  bool _isDonor = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _markMessagesAsRead();
  }

  Future<void> _loadCurrentUser() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    User? user = authService.currentUser;
    
    if (user != null) {
      UserModel? userData = await authService.getUserData(user.uid);
      
      if (mounted) {
        setState(() {
          _currentUser = userData;
        });
      }
      
      // Check if current user is the donor
      DocumentSnapshot chatDoc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .get();
      
      if (chatDoc.exists && mounted) {
        Map<String, dynamic> chatData = chatDoc.data() as Map<String, dynamic>;
        setState(() {
          _isDonor = chatData['donorId'] == user.uid;
        });
        
        print('✅ Loaded - Is Donor: $_isDonor, User: ${_currentUser?.fullName}');
      }
    }
  }

  Future<void> _markMessagesAsRead() async {
    final chatService = Provider.of<ChatService>(context, listen: false);
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    await chatService.markAsRead(widget.chatId, currentUserId);
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _currentUser == null) return;

    final chatService = Provider.of<ChatService>(context, listen: false);
    
    bool sent = await chatService.sendMessage(
      chatId: widget.chatId,
      senderId: _currentUser!.uid,
      senderName: _currentUser!.fullName,
      message: _messageController.text.trim(),
    );

    if (sent) {
      _messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // ✅ DONOR AGREES TO DONATE
  Future<void> _handleDonorAgree() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .update({
        'donorAgreed': true,
        'donorAgreedAt': DateTime.now().toIso8601String(),
      });

      final chatService = Provider.of<ChatService>(context, listen: false);
      await chatService.sendMessage(
        chatId: widget.chatId,
        senderId: _currentUser!.uid,
        senderName: _currentUser!.fullName,
        message: '✅ Yes, I am willing to donate blood! Let\'s coordinate the details.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Great! The recipient will coordinate with you.'),
            backgroundColor: AppTheme.successGreen,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ✅ RECIPIENT MARKS DONATION COMPLETE
  Future<void> _handleDonationComplete() async {
    if (_isLoading) return;

    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Donation'),
        content: const Text(
          'Has the blood donation been completed successfully?\n\n'
          'This will update donation records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      DocumentSnapshot chatDoc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .get();

      if (!chatDoc.exists) throw Exception('Chat not found');

      ChatModel chat = ChatModel.fromMap(
        chatDoc.data() as Map<String, dynamic>,
        chatDoc.id,
      );

      DocumentSnapshot donorDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(chat.donorId)
          .get();

      if (!donorDoc.exists) throw Exception('Donor not found');

      UserModel donor = UserModel.fromMap(donorDoc.data() as Map<String, dynamic>);

      final donationService = Provider.of<DonationService>(context, listen: false);
      
      bool success = await donationService.recordDonation(
        donorId: chat.donorId,
        donorName: chat.donorName,
        recipientId: chat.recipientId,
        recipientName: chat.recipientName,
        bloodType: donor.bloodType,
        hospitalName: 'Direct Donation via LifeLink',
        notes: 'Coordinated via chat',
      );

      if (!success) throw Exception('Failed to record donation');

      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .update({
        'donationCompleted': true,
        'donationDate': DateTime.now().toIso8601String(),
      });

      final chatService = Provider.of<ChatService>(context, listen: false);
      await chatService.sendMessage(
        chatId: widget.chatId,
        senderId: _currentUser!.uid,
        senderName: _currentUser!.fullName,
        message: '🎉 Donation completed! Thank you for saving a life!',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Donation recorded successfully!'),
            backgroundColor: AppTheme.successGreen,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
              child: Text(
                widget.otherPersonName[0].toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryRed,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.otherPersonName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ✅ DONATION ACTION BUTTONS
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('chats')
                .doc(widget.chatId)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const SizedBox.shrink();
              }

              Map<String, dynamic> chatData = snapshot.data!.data() as Map<String, dynamic>;
              
              bool donorAgreed = chatData['donorAgreed'] ?? false;
              bool donationCompleted = chatData['donationCompleted'] ?? false;

              // ✅ Donation completed
              if (donationCompleted) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.successGreen.withOpacity(0.1),
                  child: Row(
                    children: const [
                      Icon(Icons.check_circle, color: AppTheme.successGreen, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '✅ Donation completed successfully!',
                          style: TextStyle(
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // ✅ DONOR: Show "Are you willing to donate?" button
              if (_isDonor && !donorAgreed) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed.withOpacity(0.05),
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.primaryRed.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.bloodtype,
                        color: AppTheme.primaryRed,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '🩸 Blood Donation Request',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This person needs your help. Are you willing to donate blood?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Not Now'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.textSecondary,
                                side: const BorderSide(color: AppTheme.textSecondary),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _handleDonorAgree,
                              icon: _isLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.favorite, size: 20),
                              label: Text(_isLoading ? 'Processing...' : 'Yes, I\'m Willing'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryRed,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }

              // ✅ DONOR: Waiting for recipient
              if (_isDonor && donorAgreed && !donationCompleted) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.successGreen.withOpacity(0.05),
                  child: Row(
                    children: const [
                      Icon(Icons.hourglass_empty, color: AppTheme.successGreen, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Waiting for recipient to confirm donation completion',
                          style: TextStyle(
                            color: AppTheme.successGreen,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // ✅ RECIPIENT: Donor agreed, show completion button
              if (!_isDonor && donorAgreed && !donationCompleted) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.05),
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.successGreen.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.check_circle_outline, color: AppTheme.successGreen, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Donor has agreed to donate!',
                            style: TextStyle(
                              color: AppTheme.successGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _handleDonationComplete,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check_circle, size: 20),
                          label: Text(_isLoading ? 'Recording...' : 'Mark Donation as Completed'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Click after the donation is complete',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                );
              }

              // ✅ RECIPIENT: Waiting for donor response
              if (!_isDonor && !donorAgreed) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  color: AppTheme.warningOrange.withOpacity(0.05),
                  child: Row(
                    children: const [
                      Icon(Icons.hourglass_empty, color: AppTheme.warningOrange, size: 18),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Waiting for donor\'s response...',
                          style: TextStyle(
                            color: AppTheme.warningOrange,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),

          // Messages List
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: Provider.of<ChatService>(context, listen: false)
                  .getChatMessages(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.chat_bubble_outline, size: 64, color: AppTheme.textSecondary),
                        SizedBox(height: 16),
                        Text(
                          'No messages yet\nStart the conversation!',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    MessageModel message = snapshot.data![index];
                    bool isMe = message.senderId == currentUserId;
                    return _buildMessageBubble(message, isMe);
                  },
                );
              },
            ),
          ),

          // Message Input
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primaryRed : AppTheme.whiteColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.message,
              style: TextStyle(
                fontSize: 15,
                color: isMe ? AppTheme.whiteColor : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(message.timestamp),
                  style: TextStyle(
                    fontSize: 11,
                    color: isMe
                        ? AppTheme.whiteColor.withOpacity(0.7)
                        : AppTheme.textSecondary,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: AppTheme.whiteColor.withOpacity(0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  filled: true,
                  fillColor: AppTheme.backgroundColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                maxLines: null,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: const BoxDecoration(
                color: AppTheme.primaryRed,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: AppTheme.whiteColor),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}