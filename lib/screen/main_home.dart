// import 'package:flutter/material.dart';
// import 'package:logix_app/Constants.dart';
// import 'package:logix_app/router/route_constants.dart';
// import 'package:logix_app/screen/dues/deus_screen.dart';
// import 'package:logix_app/screen/homescreen/Home_screen.dart';
// import 'package:logix_app/screen/notification/notification.dart';
// import 'package:logix_app/screen/profile/profile_Screen.dart';
// import 'package:logix_app/screen/request/new_request_screen.dart';
// import 'package:logix_app/screen/request/reqeusts_screen.dart';
// import 'package:get/get.dart';
// import 'package:persistent_bottom_nav_bar/persistent-tab-view.dart';
//
// class MainHome extends StatefulWidget {
//   final BuildContext menuScreenContext;
//   MainHome({Key key, this.menuScreenContext}) : super(key: key);
//
//   @override
//   _MainHomeState createState() => _MainHomeState();
// }
//
// class _MainHomeState extends State<MainHome> {
//   PersistentTabController _controller;
//   bool _hideNavBar;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = PersistentTabController(initialIndex: 1);
//     _hideNavBar = false;
//   }
//
//   List<Widget> _buildScreens() {
//     return [
//       NotificationScreen(),
//       HomeScreen(),
//       ProfileScreen(),
//     ];
//   }
//
//   List<PersistentBottomNavBarItem> _navBarsItems() {
//     return [
//       PersistentBottomNavBarItem(
//         icon: Icon(Icons.notifications),
//         title: 'Notification'.tr,
//         activeColorPrimary: Colors.blue,
//         inactiveColorPrimary: Colors.grey,
//         inactiveColorSecondary: Colors.purple,
//
//       ),
//       PersistentBottomNavBarItem(
//
//
//         icon: Icon(Icons.home),
//         title: ('Home'.tr),
//         activeColorPrimary: Colors.blue,
//         inactiveColorPrimary: Colors.grey,
//         routeAndNavigatorSettings: RouteAndNavigatorSettings(
//           initialRoute:dashboardRoute,
//           routes: {
//             requestRoute: (context) => RequestScreen(),
//             duesRoute: (context) => DuesScreen(),
//             NewRequestRoute: (context) => NewRequestScreen(),
//           },
//         ),
//       ),
//       PersistentBottomNavBarItem(
//           icon: Icon(Icons.person),
//           title: ('Profile'.tr),
//         activeColorPrimary: Colors.blue,
//         inactiveColorPrimary: Colors.grey,
//           routeAndNavigatorSettings: RouteAndNavigatorSettings(
//             initialRoute: dashboardRoute,
//             routes: {
//               requestRoute: (context) => RequestScreen(),
//               duesRoute: (context) => DuesScreen(),
//                },
//           ),
//           ),
//
//     ];
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//      // appBar: AppBar(title: Text('home'),),
//
//       body: PersistentTabView(
//
//
//
//         context,
//         controller: _controller,
//         screens: _buildScreens(),
//         items: _navBarsItems(),
//     //   confineInSafeArea: true,
//
//         confineInSafeArea: true,
//         backgroundColor: Colors.white,
//         handleAndroidBackButtonPress: true,
//        // resizeToAvoidBottomInset: true,
//         stateManagement: true,
//
//
//         hideNavigationBarWhenKeyboardShows: true,
//                  // margin: EdgeInsets.only(top: 10),
//         popActionScreens: PopActionScreensType.all,
//        // bottomScreenMargin: 55,
//         onWillPop: (context) async {
//           await showDialog(
//             context: context,
//             // useSafeArea: true,
//             builder: (context) => Container(
//               height: 50.0,
//               width: 50.0,
//               color: Colors.white,
//               child: ElevatedButton(
//                 child: Text("Close"),
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//               ),
//             ),
//           );
//           return false;
//         },
//
//         hideNavigationBar: false,
//         // decoration: NavBarDecoration(
//         //     colorBehindNavBar: Colors.indigo,
//         //     borderRadius: BorderRadius.circular(20.0)),
//         popAllScreensOnTapOfSelectedTab: false,
//         itemAnimationProperties: ItemAnimationProperties(
//           duration: Duration(milliseconds: 400),
//           curve: Curves.ease,
//         ),
//         screenTransitionAnimation: ScreenTransitionAnimation(
//           animateTabTransition: true,
//           curve: Curves.ease,
//           duration: Duration(milliseconds: 200),
//         ),
//         navBarStyle:
//         NavBarStyle.style2, // Choose the nav bar style with this property
//       ),
//     );
//   }
// }
