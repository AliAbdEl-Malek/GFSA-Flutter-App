import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/attendance_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/attendance/attendance_info.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import 'package:path/path.dart';
import '../../Constants.dart';
import 'package:get/get.dart';

import '../AttendanceConfirm/attendance_confirm_list_screen.dart';
import 'attendance_screen.dart';
import 'my_tab_controller.dart';


class AttendanceScreenV2 extends StatelessWidget {

  final controller = Get.put(MyTabController());

  List<Tab> myTabs = <Tab>[
    Tab( child: AttendanceTabButton()),
    Tab( child: ConfirmTabButton(),),
  ];
   @override
  Widget build(BuildContext context) {


     return DefaultTabController(
       initialIndex: 0,
       length: myTabs.length,
       child: Scaffold(
         appBar: AppBar(
           // title: Text( 'Attendance  Leave'.tr, style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 16, color: kColorsBlack),),
           centerTitle: true,
           elevation: 0,
           systemOverlayStyle: SystemUiOverlayStyle.dark,
           flexibleSpace: Container(decoration: BoxDecoration(color: kColorsBackground)),
           leading: Padding
             (
             padding: const EdgeInsets.all(4.0),
             child: Card(
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
               color: kColorsPrimary,
               child: IconButton(
                 icon: Icon(Icons.arrow_back,color: Colors.white,),
                 onPressed: () {
                   Get.back();
                   Get.delete<AttendanceController>();
                 },
               ),
             ),
           ),
           bottom: TabBar(
             tabs: myTabs,
           ),
         ),
         body: TabBarView(
             children:[
               AttendanceScreen(),
               AttendanceConfirmListScreen()
             ]
         ),
       ),
     );


     return DefaultTabController(
       initialIndex: 0,
       length: myTabs.length,
       child: Scaffold(
         appBar: AppBar(
           // title: Text( 'Attendance  Leave'.tr, style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 16, color: kColorsBlack),),
           centerTitle: true,
           elevation: 0,
           systemOverlayStyle: SystemUiOverlayStyle.dark,
           flexibleSpace: Container(decoration: BoxDecoration(color: kColorsBackground)),
           leading: Padding
             (
             padding: const EdgeInsets.all(4.0),
             child: Card(
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
               color: kColorsPrimary,
               child: IconButton(
                 icon: Icon(Icons.arrow_back,color: Colors.white,),
                 onPressed: () {
                   Get.back();
                   Get.delete<AttendanceController>();
                 },
               ),
             ),
           ),
           bottom: TabBar(
             tabs: myTabs,
           ),
         ),
         body: TabBarView(
             children:[
               AttendanceScreen(),
               AttendanceConfirmListScreen()
             ]
         ),
       ),
     );


   }
}
class AttendanceTabButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextButton(
        child:  Text('Attendance And Leave'.tr,style: TextStyle(fontSize: 22.sp,fontWeight: FontWeight.w600,color: kColorsPrimary),),
        onPressed: () {DefaultTabController.of(context).animateTo(0);}
    );
  }
}

class ConfirmTabButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextButton(
        child:  Text('Attendance Confirm List'.tr,style: TextStyle(fontSize: 22.sp,fontWeight: FontWeight.w600,color: kColorsPrimary),),
        onPressed: () {
          DefaultTabController.of(context).animateTo(1);
        }
    );
  }
}