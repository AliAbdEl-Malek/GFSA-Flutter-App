//
//
// import 'dart:async';
// import 'dart:io';
// import 'dart:ui';
//
//
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter/material.dart';
// //import 'package:flutter_background_service/flutter_background_service.dart';
// //import 'package:flutter_background_service_android/flutter_background_service_android.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:intl/intl.dart';
// import 'package:logix_app/Constants.dart';
// import 'package:logix_app/controller/attendance_data_controller.dart';
// import 'package:logix_app/controller/background_notification_local/notification.dart';
// import 'package:logix_app/model/attendance_data_model.dart';
// import 'package:workmanager/workmanager.dart';
//
// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
// FlutterLocalNotificationsPlugin();
// GetStorage _storage =GetStorage();
//
//
// notification() async {
//   if(_storage.read(token)!=null){
//
//     await Get.put(AttendanceDataController()).apiGetAttendanceData();
//     if(_storage.read(attendanceDataStore)!=null) {
//       AttendanceDataModel attendanceModel=AttendanceDataModel.fromJson(_storage.read(attendanceDataStore));
//       //print("mofh"+attendanceModel.shifts![0].beginIn.toString());
//       DateTime now=     DateTime.now();
//       String nowString= DateFormat.Hms().format( now);
//       //  print('ff'+nowString);
//       DateTime date=DateFormat.Hms().parse(nowString);
//
//       attendanceModel.shifts?.forEach((element) {
//         if( element.timeIn==''&&(date.isAfter( DateFormat.Hms( ).parse(  element.beginIn!) )
//             && date.isBefore( DateFormat.Hms( ).parse(
//                 element.endIn! ) ))){
//           Noti.showBigTextNotification(title: " تنبية !",
//               body: "لقد دخل وقت التحضير، فلماذا لم تبدأ بالتحضير حتى الآن؟",
//               fln: flutterLocalNotificationsPlugin);
//         }
//       });
//     }}
// }
// void callbackDispatcher() {
//   Workmanager().executeTask((task, inputData) async {
//     print("announcementStg fawaz");
//     await GetStorage().remove(announcementStg);
//     notification();
//     return Future.value(true);
//   });}
// Future<void> initializeService() async {
//   //final service = FlutterBackgroundService();
//
//
//   Workmanager().initialize(
//     callbackDispatcher,
//     //isInDebugMode: true,
//
//   );
//   Workmanager().registerPeriodicTask(
//     '1',
//     'simpleTask',
//     frequency: Duration(seconds: 15),
//       initialDelay: Duration(seconds: 10),
//
//   );
//   Noti.initialize(flutterLocalNotificationsPlugin);
//   /// OPTIONAL, using custom notification channel id
//   const AndroidNotificationChannel channel = AndroidNotificationChannel(
//     'my_foreground', // id
//     'MY FOREGROUND SERVICE', // title
//     description:
//     'This channel is used for important notifications.', // description
//     importance: Importance.low, // importance must be at low or higher level
//   );
//
//   if (Platform.isIOS) {
//     await flutterLocalNotificationsPlugin.initialize(
//       const InitializationSettings(iOS: DarwinInitializationSettings(
//         requestSoundPermission: true,
//         requestBadgePermission: true,
//         requestAlertPermission: true,
//       )
//         //iOS: IOSInitializationSettings(),
//       ),
//     );
//   }
//   await flutterLocalNotificationsPlugin
//       .resolvePlatformSpecificImplementation<
//       AndroidFlutterLocalNotificationsPlugin>()
//       ?.createNotificationChannel(channel);
//
//   // await service.configure(
//   //
//   //   androidConfiguration: AndroidConfiguration(
//   //     // this will be executed when app is in foreground or background in separated isolate
//   //     onStart: onStart,
//   //
//   //     // auto start service
//   //     autoStart: true,
//   //     isForegroundMode: false,
//   //
//   //     notificationChannelId: 'my_foreground',
//   //     initialNotificationTitle: 'AWESOME SERVICE',
//   //     initialNotificationContent: 'Initializing',
//   //     foregroundServiceNotificationId: 888,
//   //
//   //
//   //   ),
//   //   iosConfiguration: IosConfiguration(
//   //
//   //     // auto start service
//   //     autoStart: true,
//   //
//   //     // this will be executed when app is in foreground in separated isolate
//   //     onForeground: onStart,
//   //
//   //     // you have to enable background fetch capability on xcode project
//   //     onBackground: onIosBackground,
//   //   ),
//   // );
//   //
//   // service.startService();
//
// }
//
// // to ensure this is executed
// // run app from xcode, then from xcode menu, select Simulate Background Fetch
//
// // @pragma('vm:entry-point')
// // Future<bool> onIosBackground(ServiceInstance service) async {
// //   WidgetsFlutterBinding.ensureInitialized();
// //   DartPluginRegistrant.ensureInitialized();
// //   //
// //
// //   return true;
// // }
//
// // @pragma('vm:entry-point')
// // void onStart(ServiceInstance service) async {
// //   // Only available for flutter 3.0.0 and later
// //   DartPluginRegistrant.ensureInitialized();
// //
// //   if (service is AndroidServiceInstance) {
// //     service.on('setAsForeground').listen((event) {
// //       service.setAsForegroundService();
// //
// //       print("fawaz "+'setAsForeground');
// //     });
// //
// //     service.on('setAsBackground').listen((event) {
// //       service.setAsBackgroundService();
// //       print("fawaz "+'setAsForeground');
// //     });
// //   }
// //
// //   service.on('stopService').listen((event) {
// //     service.stopSelf();
// //   });
// //
// //   // bring to foreground
// //   // Get.lazyPut<AttendanceDataModel>(
// //   //         () => AttendanceDataModel()
// //   // );
// //   print('FLUTTER BACKGROUND SERVICE: ${DateTime.now()}');
// //   Timer.periodic(const Duration(minutes: 30), (timer) async {
// //     // if (service is AndroidServiceInstance) {
// //     //   if (await service.isForegroundService()) {
// //     //
// //     //   }
// //     // }
// //     /// you can see this log in logcat
// //     print('FLUTTER BACKGROUND SERVICE: ${DateTime.now()}');
// //       //Noti.showBigTextNotification(title: "تحذير", body: "لقد دخل وقت التحضير لماذا لم تحضر بعد", fln: flutterLocalNotificationsPlugin);
// // if(_storage.read(token)!=null){
// //
// //    await Get.put(AttendanceDataController()).apiGetAttendanceData();
// //    if(_storage.read(attendanceDataStore)!=null) {
// //      AttendanceDataModel attendanceModel=AttendanceDataModel.fromJson(_storage.read(attendanceDataStore));
// //      //print("mofh"+attendanceModel.shifts![0].beginIn.toString());
// //      DateTime now=     DateTime.now();
// //      String nowString= DateFormat.Hms().format( now);
// //      //  print('ff'+nowString);
// //      DateTime date=DateFormat.Hms().parse(nowString);
// //      if(_storage.read(announcement)!=null) {
// //        _storage.remove(announcement);
// //      }
// //      attendanceModel.shifts?.forEach((element) {
// //        if( element.timeIn==''&&(date.isAfter( DateFormat.Hms( ).parse(  element.beginIn!) )
// //            && date.isBefore( DateFormat.Hms( ).parse(
// //                element.endIn! ) ))){
// //          Noti.showBigTextNotification(title: " تنبية !",
// //              body: "لقد دخل وقت التحضير، فلماذا لم تبدأ بالتحضير حتى الآن؟",
// //              fln: flutterLocalNotificationsPlugin);
// //        }
// //      });
// //    }}
// //     // test using external plugin
// //     final deviceInfo = DeviceInfoPlugin();
// //     String? device;
// //     if (Platform.isAndroid) {
// //       final androidInfo = await deviceInfo.androidInfo;
// //       device = androidInfo.model;
// //     }
// //
// //     if (Platform.isIOS) {
// //       final iosInfo = await deviceInfo.iosInfo;
// //       device = iosInfo.model;
// //     }
// //
// //
// //
// //     // service.invoke(
// //     //   'update',
// //     //   {
// //     //     "current_date": DateTime.now().toIso8601String(),
// //     //     "device": device,
// //     //   },
// //     //
// //     // );
// //   });
// //
// //
// // }
