import 'package:get/get.dart';
import 'Constants.dart';
import 'controller/attendance_data_controller.dart';
import 'controller/app_theme_controller.dart';
import 'controller/forceLocation_controller.dart';
import 'controller/gfsa_hr_controller.dart';
import 'controller/groupLogix_Controller.dart';
import 'controller/news_controller.dart';
import 'controller/no_atterdance_controller.dart';
import 'controller/profile_controller.dart';
import 'controller/url.dart';
import 'language/controller/app_language.dart';
import 'screen/task/myTask/task_controller.dart';
import 'screen/user/user_controller.dart';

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
    final profileController = Get.put(ProfileController());
    await profileController.apiGetProfile();
    await Get.put(GfsaHrController()).syncSelectedOrganizationContext();
    await profileController.apiAppPermission();
    await profileController.apiCalendarType();
    await profileController.apiTimeZone();
    await profileController.apiGetFacilities();
    Get.lazyPut<AnnouncementController>(() => AnnouncementController());
    Get.lazyPut<NotificationListController>(() => NotificationListController());
    Get.lazyPut<NewsController>(() => NewsController());
    Get.lazyPut<NoAttendanceController>(() => NoAttendanceController());
    Get.lazyPut(() => AttendanceDataController());
    Get.lazyPut(() => GroupLogixController());
    Get.find<GroupLogixController>().apiGetCountGroupLogix();
    stg.remove(announcementStg);
    if (stg.read(userKey) == null) {
      Get.put(UserController()).getUserApi();
    }
    if (stg.read(priorityStg) == null) {
      Get.put(TaskController()).apiPriority();
    }
  }
}
