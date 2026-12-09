//
//
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
//
// class Noti{
//
//
//   static Future initialize(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
//
//
//     flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestPermission();
//
//     var androidInitialize = new AndroidInitializationSettings('mipmap/launcher_icon');
//  //   var iOSInitialize = new IOSInitializationSettings();
//     var initializationsSettings = new InitializationSettings(android: androidInitialize,
//        iOS: DarwinInitializationSettings(
//          requestSoundPermission: true,
//          requestBadgePermission: true,
//          requestAlertPermission: true,
//
//        )
//
//     );
//     await flutterLocalNotificationsPlugin.initialize(initializationsSettings );
//   }
//
//   static Future showBigTextNotification({var id =0,required String title, required String body,
//     var payload, required FlutterLocalNotificationsPlugin fln
//   } ) async {
//     var androidPlatformChannelSpecifics = new AndroidNotificationDetails(
//       'you_can_name_it_whatever',
//       'flutterfcm',
//       playSound: true,
//
//       //sound: RawResourceAndroidNotificationSound('yourmp3files.mp3'),
//       importance: Importance.max,
//       priority: Priority.high,
//     );
//
//
//     var not= NotificationDetails(android: androidPlatformChannelSpecifics,
//         //iOS: IOSNotificationDetails()
//     );
//     await fln.show(0, title, body,not,payload: '0', );
//   }
//
//
//
//
//
//
//
// }