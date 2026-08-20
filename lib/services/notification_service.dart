import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static Future<void> initialize() async {
    debugPrint('====================================');
    debugPrint('GOLPO NOTIFICATION SERVICE STARTED');
    debugPrint('====================================');

    try {
      // Request notification permission
      final NotificationSettings settings =
          await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint(
        'Notification permission: ${settings.authorizationStatus}',
      );

      // Get FCM token
      final String? token = await _messaging.getToken();

      debugPrint('====================================');
      debugPrint('FCM TOKEN:');
      debugPrint('$token');
      debugPrint('====================================');

      // Listen for token changes
      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('FCM TOKEN UPDATED:');
        debugPrint(newToken);
      });

      // Foreground notification
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('====================================');
        debugPrint('NEW FCM MESSAGE RECEIVED');
        debugPrint('Title: ${message.notification?.title}');
        debugPrint('Body: ${message.notification?.body}');
        debugPrint('Data: ${message.data}');
        debugPrint('====================================');
      });

      debugPrint('FCM INITIALIZATION COMPLETE');
    } catch (e, stackTrace) {
      debugPrint('====================================');
      debugPrint('FCM INITIALIZATION ERROR');
      debugPrint('$e');
      debugPrint('$stackTrace');
      debugPrint('====================================');
    }
  }
}