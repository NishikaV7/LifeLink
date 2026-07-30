// ========================================
// LIFELINK - MAIN APPLICATION (FIXED)
// ========================================

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Services
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/donation_service.dart';
import 'services/chat_service.dart';
import 'services/smart_matching_service.dart';

// Screens
import 'screens/splash_screen.dart';

// Utils
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Notifications
  NotificationService notificationService = NotificationService();
  await notificationService.initialize();
  
  runApp(LifeLinkApp(notificationService: notificationService));
}

class LifeLinkApp extends StatelessWidget {
  final NotificationService notificationService;
  
  const LifeLinkApp({Key? key, required this.notificationService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<DatabaseService>(create: (_) => DatabaseService()),
        Provider<LocationService>(create: (_) => LocationService()),
        Provider<NotificationService>.value(value: notificationService),
        Provider<DonationService>(create: (_) => DonationService()),
        Provider<ChatService>(create: (_) => ChatService()),
        Provider<SmartMatchingService>(create: (_) => SmartMatchingService()),
      ],
      child: MaterialApp(
        title: 'LifeLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}