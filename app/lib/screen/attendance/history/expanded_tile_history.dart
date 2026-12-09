import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logix_app/controller/attendance_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/screen/attendance/attendance_info.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/no_%20internet.dart';

import '../../../Constants.dart';


class ExpandedTileHistory extends StatelessWidget {
   ExpandedTileHistory({
    Key? key,
  }) : super(key: key);
  final AttendanceController _attendanceController=Get.put(AttendanceController());
   final CheckInterNet _networkController=Get.put(CheckInterNet());
  @override
  Widget build(BuildContext context) {

    String languageCode = Localizations.localeOf(context).languageCode;
    return Obx(()
    => Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal:10.0),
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
                                        Text("وردية الدوام عن بعد",style: Theme.of(context).textTheme.headlineSmall,)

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
                                           Text("2023/08/08",style: Theme.of(context).textTheme.headlineSmall,)

                                         ],
                                       ),
                                       Row(
                                         children: [
                                           Image.asset("icons/timein.png",width: 25.r,height: 25.r,)
                                           ,  SizedBox(width: 5,),
                                           Text("الدخول : ",style: Theme.of(context).textTheme.headlineSmall,),
                                           Text("8:00 ص",style: Theme.of(context).textTheme.headlineSmall,),

                                         ],
                                       ),
                                       Row(
                                         children: [
                                           Image.asset("icons/timeout.png",width: 25.r,height: 25.r,)
                                           ,  SizedBox(width: 5,),
                                           Text("الخروج : ",style: Theme.of(context).textTheme.headlineSmall,),
                                           Text("8:00 م",style: Theme.of(context).textTheme.headlineSmall,)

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
    );
  }
}
