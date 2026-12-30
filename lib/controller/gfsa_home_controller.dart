import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../Constants.dart';
import '../model/gfsa_dashboard_data.dart';
import 'gfsa_api_client.dart';
import 'gfsa_dashboard_controller.dart';
import 'news_controller.dart';
import 'profile_controller.dart';

class GfsaHomeController extends GetxController {
  final GfsaDashboardController dashboardController =
      Get.put(GfsaDashboardController());
  final ProfileController profileController = Get.put(ProfileController());
  final NewsController newsController = Get.isRegistered<NewsController>()
      ? Get.find<NewsController>()
      : Get.put(NewsController(), permanent: true);

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;

  final isReloading = false.obs;
  final hasActiveAds = false.obs;

  @override
  void onInit() {
    super.onInit();
    profileController.apiGetProfile();
    dashboardController.loadDashboard();
    _checkActiveAdsPopup();
    _triggerReloadFeedback();

    _accelerometerSubscription = accelerometerEventStream().listen((_) {
      // Accelerometer events keep the screen alive for reload feedback
    });
  }

  @override
  void onClose() {
    _accelerometerSubscription?.cancel();
    super.onClose();
  }

  void _triggerReloadFeedback() {
    if (isReloading.value) return;
    isReloading.value = true;
    Future.delayed(const Duration(seconds: 2), () {
      isReloading.value = false;
    });
  }

  Future<void> _checkActiveAdsPopup() async {
    try {
      final employeeCode = stg.read(usernameStg)?.toString() ?? '';
      if (employeeCode.isEmpty) return;

      final response = await GfsaApiClient().get(
        '/api/services/app/Adservices/GetActiveAdsForView',
        query: {'EmployeeCode': employeeCode},
      );

      final responseBody = jsonDecode(response.body);
      final result = responseBody?['result'];
      List? items;
      if (result is List) {
        items = result;
      } else if (result is Map) {
        items = result['items'] as List?;
      }

      if (items != null && items.isNotEmpty) {
        hasActiveAds.value = true;
      }
    } catch (_) {
      // silently fail
    }
  }

  Future<void> refreshDashboard() async {
    dashboardController.loadDashboard(forceRefresh: true);
    _triggerReloadFeedback();
  }

  GfsaDashboardData? get dashboard => dashboardController.dashboard.value;

  List<dynamic> get newsList => newsController.newsList;

  bool get newsIsLoading => newsController.isLoading;

  /// Find a dashboard counter value by label keyword
  String? counterValue(String keyword) {
    final dashboardData = dashboard;
    if (dashboardData == null) return null;
    for (final counter in dashboardData.counters) {
      if (counter.label.toLowerCase().contains(keyword.toLowerCase())) {
        return counter.value;
      }
    }
    return null;
  }
}
