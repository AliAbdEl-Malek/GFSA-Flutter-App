import 'package:flutter/material.dart';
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
import '../../Constants.dart';
import 'package:get/get.dart';



class AttendanceScreen extends StatelessWidget {
  final AttendanceController _attendanceController=Get.put(AttendanceController());
  final CheckInterNet _networkController=Get.put(CheckInterNet());

   @override
  Widget build(BuildContext context) {
     String languageCode = Localizations.localeOf(context).languageCode;

     Get.delete<AttendanceController>();
     final _scaffoldKey = GlobalKey<ScaffoldState>();
    return GetBuilder<AttendanceController>(
      init: AttendanceController(),
      builder:(controller)=> Scaffold(
      key: _scaffoldKey,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.home,),
       // appBar: CusAppBar(context, 'Attendance  Leave'.tr ,),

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
          AttendanceInfoCustomWidget(attendanceController: _attendanceController,),
          Expanded(
            child: Container(
              child:_attendanceController.startLoading.value&&_networkController.connectionInterNet.value==1? CircularProgress():_attendanceController.startLoading.value&&_networkController.connectionInterNet.value==0? NoInternet():
              Column(
                children: [
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (!_attendanceController.isLoading.value && scrollInfo.metrics.pixels ==
                              scrollInfo.metrics.maxScrollExtent) {
                            _attendanceController.apiGetAttendance();
                            // start loading data
                            _attendanceController.onLoading(true);
                          }
                          return true;
                        },
                        child: AnimationLimiter(
                          child: ListView.builder(
                              shrinkWrap: true,
                              padding: EdgeInsets.only(top: 20.h),
                              itemCount: _attendanceController.attendanceList.value.length,
                              itemBuilder: (context, index) =>
                                  Card(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(6.0),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Image.asset("icons/time.png",width: 25.r,height: 25.r,)
                                              ,  SizedBox(width: 5,),
                                              Text(_attendanceController.attendanceList.value[index].timeTableName.toString(),style: Theme.of(context).textTheme.headlineSmall,)

                                            ],
                                          ),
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
                                                    Text('${ DateFormat(' dd- MM- yyyy',languageCode).format(DateTime.parse(_attendanceController.attendanceList.value[index].dayDateGregorian!))}',style: Theme.of(context).textTheme.headlineSmall,)

                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Image.asset("icons/timein.png",width: 25.r,height: 25.r,)
                                                    ,  SizedBox(width: 5,),
                                                    Text('Check in'.tr+": ",style: Theme.of(context).textTheme.headlineSmall,),
                                                    Text('${ DateFormat('jm',languageCode).format(DateTime.parse(_attendanceController.attendanceList.value[index].timeIn!))}',style: Theme.of(context).textTheme.headlineSmall,),

                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Image.asset("icons/timeout.png",width: 25.r,height: 25.r,)
                                                    ,  SizedBox(width: 5,),
                                                    Text('Check out'.tr+": ",style: Theme.of(context).textTheme.headlineSmall,),
                                                    Text('${ DateFormat('jm',languageCode).format(DateTime.parse(_attendanceController.attendanceList.value[index].timeOut!))}',style: Theme.of(context).textTheme.headlineSmall,)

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
                    height: _attendanceController.isLoading.value ? 60.r : 0,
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
