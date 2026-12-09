import 'dart:async';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';

class SessionController extends GetxController {
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    // Check every minute if the session has expired
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkSession();
    });
  }

  Future<void> _checkSession() async {
    if (hasAuthToken && isAuthSessionIdleExpired()) {
      await clearAuthToken();
      if (Get.currentRoute != loginRoute && Get.currentRoute != splashRoute) {
        Get.offAllNamed(loginRoute);
        Get.snackbar(
          'Session Expired'.tr,
          'You have been logged out due to inactivity'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
