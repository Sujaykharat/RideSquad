import 'dart:developer' as dev;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';

final notificationServiceProvider = Provider((ref) => NotificationService(ref));

class NotificationService {
  final Ref _ref;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  NotificationService(this._ref);

  Future<void> init() async {
    // 1. Request Permissions
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      dev.log('User granted notification permissions');
    }

    // 2. Initialize Local Notifications for Foreground
    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await _localNotifications.initialize(initializationSettings);

    // 3. Handle Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      dev.log('Foreground Message Received: ${message.notification?.title}');
      _showLocalNotification(message);
    });

    // 4. Save Token to Firestore
    _saveToken();
  }

  Future<void> _saveToken() async {
    final token = await _fcm.getToken();
    final user = _ref.read(authServiceProvider).currentUser;
    if (token != null && user != null) {
      await _ref.read(firestoreProvider).collection('users').doc(user.uid).update({
        'fcmToken': token,
      });
      dev.log('FCM Token saved to user profile');
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    const androidNotificationDetails = AndroidNotificationDetails(
      'emergency_channel',
      'Emergency Alerts',
      channelDescription: 'Used for SOS broadcasts within sessions',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      color: Color(0xFFFF0000),
    );
    const notificationDetails = NotificationDetails(android: androidNotificationDetails);

    _localNotifications.show(
      0,
      message.notification?.title,
      message.notification?.body,
      notificationDetails,
      payload: message.data['sessionId'],
    );
  }
}
