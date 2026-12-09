import 'package:get/get.dart';

class DashboardController extends GetxController {
  var tabIndex = 1;
  var title='Home'.tr;
  void changeTabIndex(int index) {
    tabIndex = index;

    update();
  }
 }