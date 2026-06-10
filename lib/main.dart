import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'navigation/app_navigator.dart';
import 'services/chef_push_notification_service.dart';
import 'services/push_messaging_service.dart';
import 'services/order_notification_sound_service.dart';
import 'services/store_status_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Status buka/tutup ada di Firestore — dicek setelah Firebase siap.
  await StoreStatusService.prefetch();
  await OrderNotificationSoundService.initialize();
  await ChefPushNotificationService.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PushMessagingService.instance.flushPendingNavigation();
    });

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      home: const AuthGate(), // Halaman awal (masuk / beranda)
    );
  }
}
