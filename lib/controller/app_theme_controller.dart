import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';
import '../Constants.dart';

class AppThemeController extends GetxController {
  final themeMode = ThemeMode.light.obs;

  @override
  void onInit() {
    super.onInit();
    final storedMode = stg.read(themeModeKey) as String?;
    final resolvedMode =
        storedMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
    themeMode.value = resolvedMode;
    stg.write(themeModeKey, resolvedMode == ThemeMode.dark ? 'dark' : 'light');
    Get.changeThemeMode(resolvedMode);
  }

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  void setDarkMode(bool enabled) {
    final nextMode = enabled ? ThemeMode.dark : ThemeMode.light;
    if (themeMode.value == nextMode) {
      return;
    }
    themeMode.value = nextMode;
    stg.write(themeModeKey, enabled ? 'dark' : 'light');
    Get.changeThemeMode(nextMode);
  }

  void toggleTheme() => setDarkMode(!isDarkMode);
}
