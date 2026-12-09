//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:get/get.dart';
// import 'package:logix_app/controller/dashboard.dart';
// import 'package:logix_app/controller/notification_controller.dart';
//
// import 'package:logix_app/language/controller/app_language.dart';
// import 'package:logix_app/screen/homescreen/Home_screen.dart';
// import 'package:logix_app/screen/homescreen/drawer.dart';
// import 'package:logix_app/screen/notification/notification.dart';
// import 'package:logix_app/screen/profile/profile_Screen.dart';
//
//
// import '../Constants.dart';
//
//
// class DashboardScreen extends StatelessWidget {
//   List<IconData> iconList=[
//     Icons.notifications,
//     Icons.home,
//     Icons.person,
//   ];
//   List labelList=[
//     'Notification'.tr,'Home'.tr,'Profile'.tr
//   ];
//   DateTime? currentBackPressTime;
//
//   final NotificationController _notificationController = Get.put(NotificationController());
//   @override
//   Widget build(BuildContext context) {
//
//     return GetBuilder<DashboardController>(
//         init: DashboardController(),
//         builder: (controller)=>
//             WillPopScope(
//               onWillPop: onWillPop,
//               child: Scaffold(
//                 drawer: Container(
//                   width: .7.sw,
//                   child: Drawer(
//                     child: MainDrawer(),
//                   ),
//                 ),
//                 appBar: AppBar(
//
//                 toolbarHeight: 80.h,
//                 leadingWidth: 70.w,
//                 backgroundColor: kColorsPrimary,
//                 title: Text( controller.tabIndex==0?'Notification'.tr:controller.tabIndex==1?'Home'.tr:'Profile'.tr,
//                   style: Theme
//                       .of( context )
//                       .textTheme
//                       .displayLarge!.copyWith(color: kColorsBackground), )
//                 ,
//                 centerTitle: true,
//                 // leading:
//                 // IconButton(icon: Icon( Icons.arrow_back_sharp, size: 40.r, color: kColorsBackground,),onPressed: (){
//                 //
//                 //   Get.back();
//                 // },),
//                 elevation: 0,),
//
//                 body: IndexedStack(
//                   index: controller.tabIndex,
//                   children: [
//                     NotificationScreen(),
//                     HomeScreen(),
//                     ProfileScreen(),
//
//
//                   ],
//                 ),
//
//                 bottomNavigationBar:
//                 BottomNavigationBar(
//                   type: BottomNavigationBarType.fixed,
//                   selectedLabelStyle: TextStyle(fontSize: 15.sp,fontWeight: FontWeight.w600),
//                   unselectedLabelStyle: TextStyle(fontSize: 10.sp,fontWeight: FontWeight.w600),
//                   currentIndex: controller.tabIndex,
//                   selectedItemColor: kColorsPrimary,
//                   onTap: controller.changeTabIndex,
//                   items: [
//                     BottomNavigationBarItem(icon: Stack(
//                       clipBehavior:Clip.none ,
//                       //alignment: AlignmentDirectional.topStart,
//                       children: [
//                         Icon(Icons.notifications,size: 40.r,),
//                         _notificationController.indexNotRead==0?SizedBox(): Positioned(
//                           // top: -8,
//                           //  left: 2,
//                           child: Container(
//                             alignment: Alignment.topCenter,
//                             decoration: BoxDecoration(
//                                 color: kColorsDanger,
//                                 shape: BoxShape.circle
//                             ),
//                             width: 22.r,
//                             height:22.r ,
//                             child: Text('${_notificationController.indexNotRead}',textAlign: TextAlign.center,style: Theme.of(context).textTheme.bodySmall,),
//                           ),
//                         )
//                       ],
//                     ),label: "Notification".tr),
//                     BottomNavigationBarItem(icon: Icon(Icons.home,size: 40.r),label: "Home".tr),
//                     BottomNavigationBarItem(icon: Icon(Icons.person,size: 40.r),label:"Profile".tr),
//                   ],
//
//                 ),
//
//
//               ),
//             ));
//   }
//
//   Future<bool> onWillPop() {
//     DateTime now = DateTime.now();
//     if (currentBackPressTime == null ||
//         now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
//       currentBackPressTime = now;
//       Fluttertoast.showToast(msg: 'اضغط مره اخرى للخروج من التطبيق');
//       return Future.value(false);
//     }
//     return Future.value(true);
//   }
// }