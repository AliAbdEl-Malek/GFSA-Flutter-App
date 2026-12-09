import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:timer_builder/timer_builder.dart';

import '../../controller/attendance_data_controller.dart';
import '../../controller/forceLocation_controller.dart';
import '../../widget/customButton.dart';
import '../attendance/attendance_preson.dart';

ShowAttendanceConfirmScreen () {
  if(Get.isDialogOpen == null || Get.isDialogOpen == false) {
    Get.dialog(
        Center(
          child: Builder(
              builder: (context) {
                return SizedBox(
                    height: 200,
                    child:
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: new BorderRadius.all(
                            new Radius.circular(12.0)),
                      ),
                      height: 1.2.sw,
                      width: .9.sw,
                      //
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(width: 20,),
                                Text(
                                  'Confirm Attendance'.tr,
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(color: kColorsPrimary),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: GestureDetector(
                                      onTap: () {
                                        Get.back();
                                      },
                                      child: CircleAvatar(
                                          backgroundColor: kColorsRed
                                              .withOpacity(.8),
                                          radius: 12,
                                          child: Icon(Icons.clear,
                                            color: kColorsBackground,
                                            size: 20,))),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10,),
                          Expanded(
                              child: Card(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                        color: kColorsPrimary.withOpacity(.3))),
                                child: Padding(
                                  padding: EdgeInsets.all(10.0.r),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment
                                        .start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment
                                            .spaceBetween,
                                        children: [
                                          Flexible(child: FittedBox(child: Text(
                                            'AttendanceRequestMsg'.tr,
                                            style: Theme
                                                .of(context)
                                                .textTheme
                                                .headlineLarge
                                                ?.copyWith(
                                                color: kColorsDanger),))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              )
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [

                              GetBuilder<AttendanceDataController>(
                                  builder: (_attendanceDataController) {
                                    return
                                          GetBuilder<ForceLocationController>(
                                              init:ForceLocationController(),
                                              builder: (forceLocationController) {
                                                return TimerBuilder.periodic(Duration(seconds: 5),
                                                    builder: (context)  {
                                                      _attendanceDataController.GetConfirmAttendance();
                                                      if(_attendanceDataController.hasConfirmRequest.isFalse) Get.back();
                                                      _attendanceDataController!.onStreamTime();
                                                      if(_attendanceDataController!.attendanceDataModel.value.locations.isNotEmpty){
                                                        _attendanceDataController!.attendanceDataModel.value.locations.forEach((element) {
                                                          element.distanceMeter.value = Geolocator.distanceBetween(double.parse (element.latitude!)
                                                              ,double.parse(element.longitude!) , forceLocationController.latitude.value,  forceLocationController.longitude.value);
                                                        });
                                                        _attendanceDataController!.attendanceDataModel.value.locations.forEach((element) {
                                                          RxDouble minMater = _attendanceDataController!.attendanceDataModel.value.locations
                                                              .map((model) => model.distanceMeter) // Extract the mater values
                                                              .reduce((min, current) => current.value < min.value ? current : min);
                                                          forceLocationController.distanceInMeters.value=minMater.value;
                                                        });
                                                      }
                                                      return (_attendanceDataController.hasConfirmRequest.isFalse)? SizedBox():
                                                      CustomButton(
                                                          sizeWidth: .38.sw,
                                                          style: Get.textTheme.displayMedium?.copyWith(
                                                              color: kColorsBackground),
                                                          color: kColorsPrimary,
                                                        onPress: // ( forceLocationController.distanceInMeters.value>_attendanceDataController.attendanceDataModel.value.shifts![index].gpsAllow!||forceLocationController.distanceInMeters.value ==0.0)?null:
                                                            () async
                                                            {
                                                              int WithinRegion = 1;
                                                              int? shiftCount = 0;
                                                               if(_attendanceDataController.attendanceDataModel.value.shifts?.length != null) shiftCount = _attendanceDataController.attendanceDataModel.value.shifts!.length ;
                                                              for(int i=0; i < shiftCount; i++){
                                                                if( forceLocationController.distanceInMeters.value>_attendanceDataController.attendanceDataModel.value.shifts![i].gpsAllow!||forceLocationController.distanceInMeters.value ==0.0)
                                                                  {
                                                                    print("WithinRegion");
                                                                    WithinRegion = 1;
                                                                  }
                                                              }
                                                              if(WithinRegion==1)
                                                               {
                                                                 List<Map<String,dynamic>> body = [];
                                                                 body.add({
                                                                   'Latitude': forceLocationController.latitude.value.toString(),
                                                                   'longitude': forceLocationController.longitude.value.toString(),
                                                                 });
                                                                 _attendanceDataController.PostConfirmAttendance(body);
                                                               }
                                                            },
                                                        sizeHeight: .063.sh,
                                                        row: Row(
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          children: [
                                                            Image.asset("icons/log-in.png", width: 20.w,
                                                                height: 20.w,
                                                                color: Colors.white),
                                                            SizedBox(width:10.w,),
                                                            Text(
                                                              'Confirm Attendance'.tr,
                                                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: kColorsBackground),
                                                            )
                                                          ],),
                                                      );
                                                    }
                                                );
                                              }
                                          );
                                  }),
                              // CustomButton(
                              //   sizeWidth: .38.sw,
                              //   style: Get.textTheme.displayMedium?.copyWith(
                              //       color: kColorsBackground),
                              //   color: kColorsPrimary,
                              //   text: 'GoToAttendance'.tr,
                              //   onPress: () {
                              //     Get.offAll(AttendancePerson(), transition: Transition.noTransition,);
                              //     con.ConfirmDialogActive.value = false;
                              //     Get.back();
                              //   },
                              // ),
                              CustomButton(
                                style: Get.textTheme.displayMedium?.copyWith(
                                    color: kColorsPrimary),
                                borderColor: kColorsPrimary,
                                sizeWidth: .38.sw,
                                // sizeHeight: 50.w,
                                color: kColorsBackground,
                                text: 'Cancel'.tr,
                                onPress: () {
                                  Get.back();
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 10,),
                        ],
                      ),
                    ));
              }
          ),
        )
    );
  }
}
