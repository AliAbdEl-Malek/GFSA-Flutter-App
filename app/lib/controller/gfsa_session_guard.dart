import 'dart:convert';

import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/router/route_constants.dart';

class GfsaSessionExpiredException implements Exception {
  const GfsaSessionExpiredException();

  @override
  String toString() => 'GFSA session expired';
}

bool isGfsaSessionExpired({
  int? statusCode,
  Object? body,
}) {
  if (statusCode == 401) {
    return true;
  }
  return isGfsaUnauthorizedPayload(
    body,
    trustAbpUnauthorizedFlag: statusCode == 401,
  );
}

bool isGfsaUnauthorizedPayload(
  Object? body, {
  bool trustAbpUnauthorizedFlag = true,
}) {
  if (body is String && _looksLikeLoginPage(body)) {
    return true;
  }

  final map = _asMap(body);
  if (map == null) {
    return false;
  }

  if (trustAbpUnauthorizedFlag && map['unAuthorizedRequest'] == true) {
    return true;
  }

  final error = _asMap(map['error']);
  final code = error?['code']?.toString().trim();
  if (code == '401') {
    return true;
  }

  final details = [
    error?['message'],
    error?['details'],
    map['message'],
    map['Message'],
  ]
      .whereType<Object>()
      .map((value) => value.toString().toLowerCase())
      .join(' ');

  return details.contains('unauthorized') ||
      details.contains('not authorized') ||
      details.contains('token') && details.contains('expired');
}

bool _looksLikeLoginPage(String body) {
  final text = body.toLowerCase();
  if (!text.contains('<html')) {
    return false;
  }
  return text.contains('login') ||
      text.contains('sign in') ||
      text.contains('تسجيل الدخول');
}

Future<bool> logoutIfGfsaSessionExpired({
  int? statusCode,
  Object? body,
  String? serviceName,
}) async {
  if (!isGfsaSessionExpired(statusCode: statusCode, body: body)) {
    return false;
  }

  await GfsaSessionGuard.logout(serviceName: serviceName);
  return true;
}

const String gfsaDashboardStatisticsServiceName =
    'EssDashboard/GetDashboardStatisticsData';

class GfsaSessionGuard {
  GfsaSessionGuard._();

  static bool _isShowingWarning = false;
  static const String _warningCountKey = 'session_warning_count_v1';

  static Future<void> logout({
    bool force = false,
    String? serviceName,
  }) async {
    final resolvedService = _cleanServiceName(serviceName);
    if (!force && isGfsaSessionWarningExcludedService(resolvedService)) {
      return;
    }

    if (_isShowingWarning && !force) {
      return;
    }

    _showSessionWarning(serviceName: resolvedService);
  }

  static Future<bool> logoutIfIdleExpired() async {
    if (!isAuthSessionIdleExpired()) {
      return false;
    }

    await clearAuthToken();
    resetWarnings();
    if (Get.key.currentState != null) {
      Get.snackbar(
        'Session expired'.tr,
        'Logged out due to inactivity'.tr,
        snackPosition: SnackPosition.TOP,
        backgroundColor: kColorsWarning,
        colorText: kColorsBackground,
        duration: const Duration(seconds: 3),
      );
    }
    if (Get.currentRoute != loginRoute) {
      Get.offAllNamed(loginRoute);
    }
    return true;
  }

  static Future<void> completeStartupDashboardLoad({
    required bool success,
    String? serviceName,
  }) async {
    if (success) {
      resetWarnings();
      return;
    }

    await logout(serviceName: serviceName ?? 'Dashboard');
  }

  static void resetWarnings() {
    stg.remove(_warningCountKey);
  }

  static void _showSessionWarning({
    required String serviceName,
  }) {
    if (_isShowingWarning || Get.key.currentState == null) {
      return;
    }

    _isShowingWarning = true;
    Get.snackbar(
      'Session warning'.tr,
      '${'Service error'.tr}: $serviceName\n'
              'Some data could not be loaded. Please try again.'
          .tr,
      snackPosition: SnackPosition.TOP,
      backgroundColor: kColorsWarning,
      colorText: kColorsBackground,
      duration: const Duration(seconds: 3),
    );

    Future<void>.delayed(const Duration(seconds: 3), () {
      _isShowingWarning = false;
    });
  }

  static String _cleanServiceName(String? serviceName) {
    return gfsaSessionDisplayServiceName(serviceName);
  }
}

String gfsaSessionDisplayServiceName(String? serviceName) {
  final value = serviceName?.trim() ?? '';
  if (value.isEmpty || value.toLowerCase() == 'null') {
    return 'GFSA service';
  }

  if (_isEmployeeProfileService(value)) {
    return gfsaDashboardStatisticsServiceName;
  }

  return value;
}

bool _isEmployeeProfileService(String serviceName) {
  final normalized = _normalizeServiceName(serviceName);
  return normalized == 'employees/profile' ||
      normalized == 'employee/profile' ||
      normalized.endsWith('/employees/profile') ||
      normalized.endsWith('/employee/profile');
}

bool isGfsaSessionWarningExcludedService(String? serviceName) {
  final normalized = _normalizeServiceName(serviceName);
  if (normalized.isEmpty) {
    return false;
  }

  // Dashboard statistics is the primary background service to exclude
  final dashboardService =
      _normalizeServiceName(gfsaDashboardStatisticsServiceName);
  if (normalized == dashboardService ||
      normalized.endsWith('/$dashboardService')) {
    return true;
  }

  // Exclude background initialization services from showing user-facing warnings
  const excludedServices = [
    'employees/calendar',
    'employees/timezone',
    'employees/getfacilities',
    'employees/screen_permission_app',
    'employees/profile',
  ];

  return excludedServices.contains(normalized);
}

String _normalizeServiceName(String? serviceName) {
  final value = serviceName?.trim().toLowerCase() ?? '';
  if (value.isEmpty) {
    return '';
  }

  final uri = Uri.tryParse(value);
  final path = uri != null && uri.hasScheme ? uri.path : value;
  return path.replaceFirst(RegExp(r'^/+'), '');
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  if (value is String) {
    final text = value.trim();
    if (text.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
  }
  return null;
}
