import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

class GfsaUsersController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  final GetStorage _storage = GetStorage();

  final users = <GfsaUserExtension>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    loadCachedUsers();
    super.onInit();
  }

  void loadCachedUsers() {
    final cached = _storage.read(gfsaUsersCacheStg)?.toString();
    if (cached == null || cached.isEmpty) {
      users.clear();
      return;
    }
    try {
      users.assignAll(
        parseGfsaUserExtensions(
          jsonDecode(cached),
          locale: Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
        ),
      );
      _cacheCurrentUserDisplayName();
    } catch (_) {
      users.clear();
    }
  }

  Future<void> refreshUsersCache() async {
    isLoading.value = true;
    try {
      final response = await _client.postJson(
        '/api/services/app/User/FindUsersExtenstion',
        body: {'maxResultCount': 1000, 'skipCount': 0},
      );
      if (response == null) return;
      _storage.write(gfsaUsersCacheStg, jsonEncode(response));
      _storage.write(gfsaUsersCacheAtStg, DateTime.now().toIso8601String());
      users.assignAll(
        parseGfsaUserExtensions(
          response,
          locale: Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
        ),
      );
      _cacheCurrentUserDisplayName();
    } on GfsaSessionExpiredException {
      // Automatic logout handled by client
    } catch (error) {
      debugPrint('refreshUsersCache.error.$error');
    } finally {
      isLoading.value = false;
    }
  }

  GfsaUserExtension? findByLoginName(String? loginName) {
    final trimmed = loginName?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    return users.firstWhereOrNull(
      (user) =>
          user.empCode == trimmed ||
          user.userId?.toString() == trimmed ||
          user.employeeId?.toString() == trimmed,
    );
  }

  String displayNameForLogin(String? loginName, {required bool isArabic}) {
    return findByLoginName(loginName)?.displayName(isArabic) ?? '';
  }

  String? get lastUpdatedAtLabel {
    final raw = _storage.read(gfsaUsersCacheAtStg)?.toString();
    if (raw == null || raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd/MM/yyyy • HH:mm').format(parsed.toLocal());
  }

  void _cacheCurrentUserDisplayName() {
    final loginName = _storage.read(usernameStg)?.toString();
    final user = findByLoginName(loginName);
    final displayName = user?.displayName(true).trim();
    if (displayName == null || displayName.isEmpty) return;

    _storage.write(empNameStg, displayName);
    if (user?.empCode?.isNotEmpty ?? false) {
      _storage.write(saveId, user!.empCode);
    }
  }

  Future<Map<String, String>> resolveGfsaIdentifiers() async {
    final loginName = _storage.read(usernameStg)?.toString();
    final savedEmployeeCode = _storage.read(saveId)?.toString();

    // 1. Try from cached users
    loadCachedUsers();
    var user = findByLoginName(loginName) ?? findByLoginName(savedEmployeeCode);

    final employeeCode = user?.empCode?.toString() ??
        savedEmployeeCode ??
        loginName ??
        _storage.read('employeeId')?.toString() ??
        _storage.read('hrEmployeeId')?.toString() ??
        '';
    String hrEmployeeId = user?.employeeId?.toString() ??
        _storage.read('hrEmployeeId')?.toString() ??
        _storage.read('employeeId')?.toString() ??
        '';

    String userId = _storage.read(gfsaUserIdStg)?.toString() ??
        user?.userId?.toString() ??
        '';

    // 1.5 Try from ProfileController if available
    if (Get.isRegistered<ProfileController>()) {
      final pc = Get.find<ProfileController>();
      final profile = pc.profile.value;
      if (hrEmployeeId.isEmpty || hrEmployeeId == '0') {
        hrEmployeeId = profile.empID ?? '';
      }
    }

    if (loginName == null || loginName.isEmpty) {
      return {
        'employeeCode': employeeCode,
        'hrEmployeeId': hrEmployeeId,
        'userId': userId,
      };
    }

    // 2. If missing, try calling GetDashboardStatisticsData as requested by the user.
    // Use the employee code because that is what the dashboard endpoint expects.
    if (employeeCode.isNotEmpty && employeeCode != '0' &&
        (hrEmployeeId.isEmpty || userId.isEmpty || hrEmployeeId == '0' || userId == '0')) {
      try {
        final response = await _client.getJson(
          '/api/services/app/EssDashboard/GetDashboardStatisticsData',
          query: {
            'EmployeeCode': employeeCode,
          },
        );

        final result = _asMap(response?['result'] ?? response);
        final basicData = result['basicData'];
        Map<String, dynamic>? first;
        if (basicData is List && basicData.isNotEmpty) {
          if (basicData.first is Map) first = Map<String, dynamic>.from(basicData.first);
        } else if (basicData is Map) {
          first = Map<String, dynamic>.from(basicData);
        }

        if (first != null) {
          final foundHrId = first['hrEmployeeId'] ?? first['employeeId'] ?? first['hREmployeeId'];
          final foundUserId = first['userId'] ?? first['id'];

          if (foundHrId != null && foundHrId.toString() != '0') {
            hrEmployeeId = foundHrId.toString();
            _storage.write('hrEmployeeId', hrEmployeeId);
          }
          if (foundUserId != null && foundUserId.toString() != '0') {
            userId = foundUserId.toString();
            _storage.write(gfsaUserIdStg, userId);
          }
        }
      } catch (e) {
        debugPrint('resolveGfsaIdentifiers.fetch.error: $e');
      }
    }

    return {
      'employeeCode': employeeCode,
      'hrEmployeeId': hrEmployeeId,
      'userId': userId,
    };
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }
}
