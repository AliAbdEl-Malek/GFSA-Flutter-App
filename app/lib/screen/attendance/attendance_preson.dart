


import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/attendance_data_controller.dart';
import 'package:logix_app/controller/forceLocation_controller.dart';
import 'package:logix_app/controller/network/network_controller.dart';
import 'package:logix_app/controller/notification_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/screen/attendance/widget/custom_attendance_card.dart';
import 'package:logix_app/screen/homescreen/drawer.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';
import 'package:logix_app/widget/circular_progress.dart';
import 'package:logix_app/widget/logix_chrome.dart';
import 'package:logix_app/widget/logix_section.dart';
import 'package:logix_app/widget/no_%20internet.dart';
import 'package:need_resume/need_resume.dart';
class AttendancePerson extends StatefulWidget {
   AttendancePerson({Key? key}) : super(key: key);

  @override
  ResumableState<AttendancePerson> createState() => _AttendancePersonState();
}

class _AttendancePersonState extends ResumableState<AttendancePerson> {
  final ProfileController _profileController = Get.put(ProfileController(),);

    final AttendanceDataController _attendanceDataController = Get.put(AttendanceDataController(),);
    final ForceLocationController forceLocationController = Get.find<ForceLocationController>();

  final CheckInterNet _networkController=Get.put(CheckInterNet(),);
  final NotificationUnReadController _notificationUnReadController = Get.put(NotificationUnReadController());
  final GlobalKey<ScaffoldState> _key = GlobalKey();
 @override
  void initState() {
    super.initState();
    _profileController.apiGetProfile();
    _attendanceDataController.apiGetAttendanceData();
    _attendanceDataController.onStreamTime();
    //forceLocationController.getLocation();
  }
  @override
  void onReady() {
  }

  @override
  void onResume() {
    forceLocationController.onPause();
  }

  @override
  void onPause() {
    forceLocationController.onPause();
  }
  @override
  Widget build(BuildContext context) {
    bool languageCode = Localizations.localeOf(context).languageCode=="ar";

    return  Scaffold(
      key: _key,
      drawer: MainDrawer(),
      bottomNavigationBar: CustomBottomNavBar(selectedMenu: MenuState.profile,),
      appBar: CusAppBar(context, 'Attendance'.tr ,  show: true,
          leading: LogixMenuAndNotification(scaffoldKey: _key)),
      body: LogixScreenBackground(
        child: Obx(() => Padding(
          padding: EdgeInsets.all(4.r),
          child: (_attendanceDataController.statusCode.value!=200)&&_networkController.connectionInterNet.value==1? CircularProgress():(_attendanceDataController.statusCode.value!=200)&&_networkController.connectionInterNet.value==0? NoInternet():
        ListView(
            children: [
              SizedBox(height: 5,),
              LogixSurface(
                margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                padding: EdgeInsets.all(10.r),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: kColorsBackground,
                      radius: 30,
                      child: _profileController.profile.value.empPhoto!=''?CircleAvatar(
                        radius: 28,
                        backgroundImage:NetworkImage(stg.read(erpUrl).toString()+_profileController.profile.value.empPhoto.toString().substring(1),),
                        //child: Image.asset('assets/man.jpg',fit: BoxFit.cover),
                         backgroundColor: kColorsBackground,
                      ):CircleAvatar( radius: 28, backgroundColor: kColorsBackground,),
                    ),
                    SizedBox(width: 10,),
                    Text('Welcome back'.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsDeepPrimary),)
                    ,SizedBox(width: 5,),
                    Flexible(child: Text(languageCode?_profileController.profile.value.arabicName.toString():_profileController.profile.value.englishName.toString(),style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: kColorsPrimary, fontWeight: FontWeight.w800),overflow: TextOverflow.ellipsis,))

                  ],
                ),
              ),
              LogixSectionHeader(title: 'Attendance'.tr),
              CustomAttendanceCard(),



            ],
          ),
        )),
      ),

    );
  }
}
