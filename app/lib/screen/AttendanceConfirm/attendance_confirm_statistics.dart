import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/attendance_controller.dart';

import 'package:shimmer_animation/shimmer_animation.dart';
class AttendanceConfirmStatisticsWidget extends StatelessWidget {
  AttendanceConfirmStatisticsWidget({
    Key ?key, required this.attendanceController,
  }) : super(key: key);

  final AttendanceController attendanceController;
bool enable=false;

  @override
  Widget build(BuildContext context) {
    return Obx(()=>
       Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           Padding(
             padding: const EdgeInsets.symmetric(horizontal:10.0),
             child: Text("الاحصائيات الشهرية",style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.black)),
           ),
           Card(
            child:   attendanceController.confirmStartLoadingInfo.value==false? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomCard(cardColor: kColorsSuccessLight,name: 'تم التأكيد'.tr, text: "${attendanceController.confirmAttendanceInfo?.value.ConfirmedCount}",color: kColorsSuccess, onTap: () {},),
                SizedBox(width: 10.w,),
                CustomCard(cardColor: kColorsDangerLight,name: 'لم يتم التأكيد'.tr, text:"${attendanceController.confirmAttendanceInfo?.value.UnConfirmedCount}",color: kColorsDanger, onTap: () {},),
                SizedBox(width: 10.w,),
              ],

            ):Shimmer(

              enabled:attendanceController.confirmAttendanceInfo?.value==null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomCard(name: ''.tr, text: '',color: kColorsSuccess, onTap: () {},
                  ),
                  SizedBox(width: 10.w,),
                  CustomCard(name: ''.tr, text: '',color: kColorsDanger, onTap: () {
                  },
                  ),  SizedBox(width: 10.w,),
                ],

              ),
            ),
      ),
         ],
       ),
    )
       ;
  }
}


class CustomCard extends StatelessWidget {
  const CustomCard({
    Key? key,required this.text, required this.name,required  this.color,required  this.onTap,  this.cardColor,
  }) : super(key: key);
  final String text;
  final String name;
  final Function() onTap;
  final Color color;
  final Color? cardColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:onTap ,
      child: Container(
        width: .30.sw,
        child: Padding(
            padding: EdgeInsets.symmetric(vertical:10.r),
            child: Card(
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(text,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge
                        !.copyWith(color:color,fontSize: 27.sp ),),
                      Text(name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                        ,
                      ),]),
              ),
            )),
      ),
    );
  }
}