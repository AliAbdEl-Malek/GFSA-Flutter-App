import 'package:get/get.dart';

import '../attendance_data_controller.dart';
import '../inbox_controller.dart';
import 'network_controller.dart';
import '../no_atterdance_controller.dart';
import '../profile_controller.dart';
import '../status_controller.dart';
import '../../screen/Assignes/Assignes_inbox/Assignes_inbox_controller.dart';
import '../../screen/policy/policy_controller.dart';
import '../session_controller.dart';
import '../../screen/Advertisements/announcement_controllar.dart';
import '../../screen/Assignes/assignes_send/assignes_sent_controller.dart';
import '../../screen/notification_email/notification_email_controller.dart';
import '../../screen/task/detail_task/detail_task_controller.dart';
import '../../screen/task/myTask/task_controller.dart';



class NetworkBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<CheckInterNet>(
            () => CheckInterNet()
    );
    Get.put(SessionController(), permanent: true);
  }}

class StatusBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<StatusController>(
            () => StatusController()
    );
  }

}class NoAttendanceBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<NoAttendanceController>(
            () => NoAttendanceController()
    );
  }

}class AnnouncementBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<AnnouncementController>(
            () => AnnouncementController()
    );
  }

}class TaskBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<TaskController>(
            () => TaskController()
    );
  }

}class TaskDetailBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<TaskDetailController>(
            () => TaskDetailController()
    );
  }

}

class PolicyBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<PolicyController>(
            () => PolicyController()
    );
  }

}class NotificatinMailBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<NotificatinMailController>(
            () => NotificatinMailController()
    );
  }

}class AssignesBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<AssignesController>(
            () => AssignesController()
    );
  }

}

class AssignesSendBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<AssignesSendController>(
            () => AssignesSendController()
    );
  }

}
class AttendanceDataBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<AttendanceDataController>(
            () => AttendanceDataController()
    );
  }

}
class ProfileBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>( () => ProfileController() );
  }
}
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(() => ProfileController());
    //Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
class EmpCardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(() => ProfileController());
    //Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
  class InboxCountBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<InboxCountController>(
            () => InboxCountController()
    );
  }

}class NotificationMailBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<NotificationMailCountController>(
            () => NotificationMailCountController()
    );
  }

}class AssignesCountBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<AssignesCountController>(
            () => AssignesCountController()
    );
  }

}