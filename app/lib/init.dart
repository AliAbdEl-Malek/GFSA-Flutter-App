import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/attendance_data_controller.dart';
import 'package:logix_app/controller/app_theme_controller.dart';
import 'package:logix_app/controller/forceLocation_controller.dart';
import 'package:logix_app/controller/gfsa_hr_controller.dart';
import 'package:logix_app/controller/groupLogix_Controller.dart';
import 'package:logix_app/controller/news_controller.dart';
import 'package:logix_app/controller/no_atterdance_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/controller/url.dart';
import 'package:logix_app/language/controller/app_language.dart';
import 'package:logix_app/screen/task/myTask/task_controller.dart';
import 'package:logix_app/screen/user/user_controller.dart';

import 'screen/Advertisements/announcement_controllar.dart';
import 'screen/notification_list_Screen/notification_list_controllar.dart';

Future<void> initContainer() async {
  // Core
  Get.lazyPut(() => ForceLocationController());
  Get.lazyPut(() => ApiUrls());
  ApiUrls.refreshUrls();
  stg.write(fakeStg, false);
  if (!Get.isRegistered<AppLanguage>()) {
    Get.put(AppLanguage());
  }
  if (!Get.isRegistered<AppThemeController>()) {
    Get.put(AppThemeController());
  }
  if (hasAuthToken) {
    Get.put(GfsaHrController()).syncSelectedOrganizationContext();
    Get.put(ProfileController()).apiAppPermission();
    Get.put(ProfileController()).apiCalendarType();
    Get.put(ProfileController()).apiTimeZone();
    Get.put(ProfileController()).apiGetFacilities();
    Get.lazyPut<AnnouncementController>(() => AnnouncementController());
    Get.lazyPut<NotificationListController>(() => NotificationListController());
    Get.lazyPut<NewsController>(() => NewsController());
    Get.lazyPut<NoAttendanceController>(() => NoAttendanceController());
    Get.lazyPut(() => AttendanceDataController());
    Get.lazyPut(() => GroupLogixController());
    Get.find<GroupLogixController>().apiGetCountGroupLogix();
    Get.lazyPut(() => ProfileController());
    Get.find<ProfileController>().apiGetProfile();
    stg.remove(announcementStg);
    if (stg.read(userKey) == null) {
      Get.put(UserController()).getUserApi();
    }
    if (stg.read(priorityStg) == null) {
      Get.put(TaskController()).apiPriority();
    }
  }
}
