

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class HistoryTabController extends GetxController with SingleGetTickerProviderMixin{
  List<String> year = [ '2020', '2021', '2022', '2023','2024', '2025', '2026', '2027'];
  List months = ['jan'.tr, 'feb'.tr, 'mar'.tr, 'apr'.tr, 'may'.tr,'jun'.tr,'jul'.tr,'aug'.tr,'sep'.tr,'oct'.tr,'nov'.tr,'dec'.tr];
  String? selectedYear;
late  TabController tabController;
  @override
  void onInit() {
    // TODO: implement onInit
    tabController = TabController(length: months.length, vsync: this);
    super.onInit();
  }
  void changeTabIndex(String year) {
     selectedYear = year;
    update();
  }
  @override
  void dispose() {
    // TODO: implement dispose
    tabController.dispose();
    super.dispose();
  }
}