import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationRepository {
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static AndroidNotificationChannel channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
    playSound: true,
  );
  // Creating notification channel
  static Future<void> notificationPlugin() async {
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    // requesting permission for sending notification
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    // Android Initialization

    AndroidInitializationSettings initializationSettingsAndroid =
        const AndroidInitializationSettings('@mipmap/launcher_icon');
    // iOS initialization
    DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true, // Request permission to show alerts
      requestBadgePermission: true, // Request permission to show badges
      requestSoundPermission: true, // Request permission to play sounds
    );
    InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: iosInitializationSettings,
    );

    // Initializing flutter local notification
    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  static Future<void> showLocalNotification(
      RemoteNotification? notification) async {
    if (notification != null) {
      var androidDetails = AndroidNotificationDetails(
          'channel_id', 'Local Notifications',
          importance: Importance.max, priority: Priority.high);

      //var iosDetails = IOSNotificationDetails();
      var generalNotificationDetails = NotificationDetails(
        android: androidDetails,
      );

      await _flutterLocalNotificationsPlugin.show(
        id: 0,
        title: notification.title ?? 'GFSA-APP',
        body: notification.body,
        notificationDetails: generalNotificationDetails,
        payload: 'notification',
      );
    }
  }
}
