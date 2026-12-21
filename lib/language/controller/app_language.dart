import 'dart:ui';

import 'package:get/get.dart';
import '../../Constants.dart';
import '../utils/langs/ar.dart';
import '../utils/langs/en.dart';

class AppLanguage extends GetxController {
  var appLocale = Arabic.obs;

  @override
  void onInit() {
    super.onInit();
    final storedLanguage = stg.read(language) as String?;
    final deviceLanguage = Get.deviceLocale?.languageCode;
    final resolvedLanguage = storedLanguage == null || storedLanguage.isEmpty
        ? Arabic
        : (storedLanguage == English ? English : Arabic);
    appLocale.value = resolvedLanguage;
    stg.write(language, resolvedLanguage);
    // GetMaterialApp derives its locale from appLocale, and it registers the
    // locale itself once it is mounted. Calling Get.updateLocale() here runs
    // during GfsaErpApp.build() and forceAppUpdate() reassembles the root while
    // the widget tree is still being built, which throws on newer Flutter.
    Get.locale = Locale(resolvedLanguage);
  }

  void changeLanguage(String type) {
    final normalized = type == English ? English : Arabic;
    if (appLocale.value == normalized) {
      return;
    }
    appLocale.value = normalized;
    stg.write(language, normalized);
    Get.updateLocale(Locale(normalized));
  }

  bool get isArabic => appLocale.value == Arabic;

  static String manualTrans(String key) {
    final locale =
        stg.read(language) ?? Get.deviceLocale?.languageCode ?? Arabic;
    return locale == Arabic ? ar[key].toString() : en[key].toString();
  }
}
