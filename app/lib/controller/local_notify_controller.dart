import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

import '../Constants.dart';
import '../language/controller/app_language.dart';
import '../repository/notification_repository.dart';
import 'notify_settings_controller.dart';

class LocalNotifyController extends GetxController {
  int attendLeaveDay() {
    if (stg.read(attendLeaveDayIndex) == null)
      stg.write(attendLeaveDayIndex, 0);
    return stg.read(attendLeaveDayIndex);
  }

  RxInt beforeHourCount() {
    if (stg.read(beforeHourCountIndex) == null)
      stg.write(beforeHourCountIndex, 0);
    return stg.read(beforeHourCountIndex);
  }
  RxInt beforeHalfHourCount() {
    if (stg.read(beforeHalfHourCountIndex) == null)
      stg.write(beforeHalfHourCountIndex, 0);
    return stg.read(beforeHalfHourCountIndex);
  }
  RxInt withinCheckInTimeCount() {
    if (stg.read(withinCheckInTimeCountIndex) == null)
      stg.write(withinCheckInTimeCountIndex, 0);
    return stg.read(withinCheckInTimeCountIndex);
  }
  RxInt outOfCheckInTimeCount() {
    if (stg.read(outOfCheckInTimeCountIndex) == null)
      stg.write(outOfCheckInTimeCountIndex, 0);
    return stg.read(outOfCheckInTimeCountIndex);
  }

  NotifySettingsController notifySettingsController = Get.put(NotifySettingsController());
  @override
  void onInit() {
    super.onInit();
    // notifySettingsController.ApiGetNotifySettings();
    notifySettingsController.LocalGetNotifySettings();
    stg.write(attendLeaveDayIndex,DateTime.now().day);
    stg.write(beforeHourCountIndex,0);
    stg.write(beforeHalfHourCountIndex, 0);
    stg.write(withinCheckInTimeCountIndex,0);
    stg.write(outOfCheckInTimeCountIndex,0);
  }

  void notifyBeforeHour(double distance) {
    if (notifySettingsController.getBeforeCheckInTimeNfySwitch()) {
      if (stg.read(beforeHourCountIndex) < int.parse(notifySettingsController.getBeforeCheckInTimeNfyTimes())) {
        String notify_body = "";
        if (distance == 0 || distanceIsNonCorrect(distance)) {
          notify_body = AppLanguage.manualTrans("notify before 1 hour");
        } else {
          notify_body = AppLanguage.manualTrans("notify before 1 hour") +
              AppLanguage.manualTrans('distance of attend region') +
              distanceToKM(distance);
        }
        RemoteNotification notification = RemoteNotification(body: notify_body);
        NotificationRepository.showLocalNotification(notification);
        checkAndUpdateToday();
        stg.write(beforeHourCountIndex,stg.read(beforeHourCountIndex) + 1);
      }
    }
  }

  void notifyBeforeHalfHour(double distance) {
    print("beforeHalfHourCountIndex:"+stg.read(beforeHalfHourCountIndex).toString());
    print("getBeforeHourHalfOfCheckInTimeNfyTimes:"+notifySettingsController.getBeforeHourHalfOfCheckInTimeNfyTimes().toString());
    if (notifySettingsController.getBeforeHourHalfOfCheckInTimeNfySwitch()) {
      if (stg.read(beforeHalfHourCountIndex) < int.parse(notifySettingsController.getBeforeHourHalfOfCheckInTimeNfyTimes())) {
        String notify_body = "";
        if (distance == 0 || distanceIsNonCorrect(distance)) {
          notify_body = AppLanguage.manualTrans("notify before half hour");
        } else {
          notify_body = AppLanguage.manualTrans('notify before half hour') +
              AppLanguage.manualTrans('distance of attend region') +
              distanceToKM(distance);
        }
        RemoteNotification notification = RemoteNotification(body: notify_body);
        NotificationRepository.showLocalNotification(notification);
        checkAndUpdateToday();
        stg.write(beforeHalfHourCountIndex,stg.read(beforeHalfHourCountIndex) + 1);
      }
    }
  }

  void notifyWithinCheckInTime(String remainTime, double distance) {
    if (notifySettingsController.getWithinCheckInTimeNfySwitch()) {
      if (stg.read(withinCheckInTimeCountIndex) < int.parse(notifySettingsController.getWithinCheckInTimeNfyTimes())) {
        String notify_body = "";
        if (distance == 0 || distanceIsNonCorrect(distance)) {
          notify_body =
              AppLanguage.manualTrans('notify you can check in') + remainTime;
        } else {
          notify_body = AppLanguage.manualTrans('notify you can check in') +
              remainTime +
              ' ' +
              AppLanguage.manualTrans('distance of attend region') +
              distanceToKM(distance);
        }
        RemoteNotification notification = RemoteNotification(body: notify_body);
        NotificationRepository.showLocalNotification(notification);
        checkAndUpdateToday();
        stg.write(withinCheckInTimeCountIndex,stg.read(withinCheckInTimeCountIndex) + 1);
      }
    }
  }

  void notifyOutOfCheckInTime() {
    if (notifySettingsController.getOutOfCheckInTimeNfySwitch()) {
      if (stg.read(outOfCheckInTimeCountIndex) < int.parse(notifySettingsController.getOutOfCheckInTimeNfyTimes())) {
        print('notify out of check in time');
        RemoteNotification notification = RemoteNotification(
            body: AppLanguage.manualTrans('notify out of check in time'));
        NotificationRepository.showLocalNotification(notification);
        checkAndUpdateToday();
        stg.write(outOfCheckInTimeCountIndex,stg.read(outOfCheckInTimeCountIndex) + 1);
      }
    }
  }

  String distanceToKM(double distance) {
    String km = '';
    String meter = '';
    if (distance / 1000 >= 1) {
      km = (distance / 1000).toInt().toStringAsFixed(0);
      print("distance:" + km + ' KM');
      if (int.parse(km) > 100) {
        return '';
      }
      km = km + 'KM';
    }
    meter = (distance % 1000).toStringAsFixed(0) + 'M';
    return km + ' ' + meter;
  }

  bool distanceIsNonCorrect(double distance) {
    int km = 0;
    if(distance==0)
      return false;
    if (distance / 1000 >= 1) {
      km = (distance / 1000).toInt();
      if (km > 100) {
        return true;
      }
    }
    return false;
  }

  void checkAndUpdateToday() {
    int today = DateTime.now().day;
    if (today != stg.read(attendLeaveDayIndex)) {
      stg.write(attendLeaveDayIndex,DateTime.now().day);
      stg.write(beforeHourCountIndex,0);
      stg.write(beforeHalfHourCountIndex, 0);
      stg.write(withinCheckInTimeCountIndex,0);
      stg.write(outOfCheckInTimeCountIndex,0);
    }
  }
}
