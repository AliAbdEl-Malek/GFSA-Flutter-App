import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/attendance_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import '../../Constants.dart';
import 'package:get/get.dart';

import 'attendance_confirm_statistics.dart';



class AttendanceConfirmListScreen extends StatelessWidget {
  final AttendanceController _attendanceController=Get.put(AttendanceController());
  final CheckInterNet _networkController=Get.put(CheckInterNet());
   @override
  Widget build(BuildContext context) {
     String languageCode = Localizations.localeOf(context).languageCode;

     _networkController.checkNow();
     Get.delete<AttendanceController>();
     final _scaffoldKey = GlobalKey<ScaffoldState>();
    return GetBuilder<AttendanceController>(
      init: AttendanceController(),
      builder:(controller)=> Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
       // appBar: CusAppBar(context, 'Attendance Confirm List'.tr ,),

      body: Obx(()
      => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal:10.0,vertical: 10),
            child: Column(
              children: [
              ],
            ),
          ),
          AttendanceConfirmStatisticsWidget(attendanceController: _attendanceController,),
          Expanded(
            child: Container(
              child:_attendanceController.confirmStartLoading.value&&_networkController.connectionInterNet.value==1? CircularProgress():_attendanceController.confirmStartLoading.value&&_networkController.connectionInterNet.value==0? NoInternet():
              Column(
                children: [
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (!_attendanceController.confirmIsLoading.value && scrollInfo.metrics.pixels ==
                              scrollInfo.metrics.maxScrollExtent) {
                            _attendanceController.apiGetAttendanceConfirmList();
                            // start loading data
                            _attendanceController.onConfirmLoading(true);
                          }
                          return true;
                        },
                        child: AnimationLimiter(
                          child: ListView.builder(
                              shrinkWrap: true,
                              padding: EdgeInsets.only(top: 20.h),
                              itemCount: _attendanceController.confirmAttendanceList.value.length,
                              itemBuilder: (context, index) =>
                                  Card(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(6.0),
                                      child: Column(
                                        children: [
                                          Divider(),
                                          Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    Image.asset("icons/Calender.png",width: 25.r,height: 25.r,color: kColorsWarning,)
                                                    ,  SizedBox(width: 5,),
                                                    Text('${ DateFormat(' dd- MM- yyyy',languageCode).format(DateTime.parse(_attendanceController.confirmAttendanceList.value[index].requestDate!))}',style: Theme.of(context).textTheme.headlineSmall,)

                                                  ],
                                                ),
                                                (_attendanceController.confirmAttendanceList.value[index].confirmStatus==1)?
                                                Row(
                                                  children: [
                                                    Image.asset("icons/timein.png",width: 25.r,height: 25.r,),
                                                    SizedBox(width: 5,),
                                                    Text('تم التأكيد'.tr,style: Theme.of(context).textTheme.headlineSmall,),
                                                    SizedBox(width: 30,),
                                                  ],
                                                ):
                                                Row(
                                                  children: [
                                                    Image.asset("icons/timeout.png",width: 25.r,height: 25.r,),
                                                    SizedBox(width: 5,),
                                                    Text('لم يتم التأكيد'.tr,style: Theme.of(context).textTheme.headlineSmall,),
                                                    SizedBox(width: 30,),
                                                  ],
                                                ),
                                              ],),
                                          )
                                        ],
                                      ),
                                    ),
                                  )

                          ),
                        )),
                  ),

                  Container(
                    height: _attendanceController.confirmIsLoading.value ? 60.r : 0,
                    color: Colors.transparent,
                    child: Center(
                      child: LoadingIndicator(indicatorType: Indicator.ballGridPulse, colors: [kColorsPrimary],),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      )
    ));

  }
}
