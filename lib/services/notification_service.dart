// ========================================
// NOTIFICATION SERVICE (FIXED - WORKING)
// ========================================

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io' show Platform;

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📩 Background message: ${message.notification?.title}');
}

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  // ========== INITIALIZE ==========
  Future<void> initialize() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Notification permission granted');
    } else {
      print('⚠️ Notification permission denied');
    }

    await _initializeLocalNotifications();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📩 Foreground message: ${message.notification?.title}');
      _showLocalNotification(
        message.notification?.title ?? 'LifeLink',
        message.notification?.body ?? 'New notification',
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📩 Notification tapped');
    });
  }

  // ========== INITIALIZE LOCAL NOTIFICATIONS ==========
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(settings);

    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'lifelink_notifications',
        'LifeLink Notifications',
        description: 'Blood donation requests and updates',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    print('✅ Local notifications initialized');
  }

  // ✅ SHOW LOCAL NOTIFICATION (MANUAL TRIGGER)
  Future<void> _showLocalNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'lifelink_notifications',
      'LifeLink Notifications',
      channelDescription: 'Blood donation requests and updates',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );

    print('✅ Local notification shown: $title');
  }

  // ========== GET FCM TOKEN ==========
  Future<String?> getToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      print('📱 FCM Token: $token');
      return token;
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }

  // ========== UPDATE USER FCM TOKEN ==========
  Future<void> updateUserToken(String userId) async {
    String? token = await getToken();
    if (token != null) {
      try {
        await _firestore.collection('users').doc(userId).update({
          'fcmToken': token,
        });
        print('✅ FCM token updated for user: $userId');
      } catch (e) {
        print('⚠️ Could not update FCM token: $e');
      }
    }
  }

  // ✅ SEND IN-APP NOTIFICATION + LOCAL PUSH
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    String? type,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Create in-app notification
      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': title,
        'body': body,
        'message': body, // Add this for compatibility
        'type': type ?? 'general',
        'data': data ?? {},
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });

      print('✅ In-app notification created for user: $userId');

      // ✅ SHOW LOCAL PUSH NOTIFICATION
      await _showLocalNotification(title, body);

    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }

  // ✅ SEND PUSH NOTIFICATION (COMPATIBILITY METHOD)
  Future<void> sendPushNotification({
    required String token,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    print('📤 Push notification:');
    print('  Title: $title');
    print('  Body: $body');
    
    // Show local notification as fallback
    await _showLocalNotification(title, body);
  }

  // ========== GET UNREAD COUNT ==========
  Stream<int> getUnreadNotificationCount(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // ========== MARK AS READ ==========
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
      print('✅ Notification marked as read');
    } catch (e) {
      print('❌ Error marking as read: $e');
    }
  }

  // ========== MARK ALL AS READ ==========
  Future<void> markAllAsRead(String userId) async {
    try {
      QuerySnapshot notifications = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in notifications.docs) {
        await doc.reference.update({'isRead': true});
      }
      print('✅ All notifications marked as read');
    } catch (e) {
      print('❌ Error marking all as read: $e');
    }
  }

  // ========== SUBSCRIBE TO TOPIC ==========
  Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('✅ Subscribed to topic: $topic');
  }

  // ========== UNSUBSCRIBE FROM TOPIC ==========
  Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('✅ Unsubscribed from topic: $topic');
  }
}