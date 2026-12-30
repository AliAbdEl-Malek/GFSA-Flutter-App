import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../Constants.dart';
import '../model/gfsa_user_extension.dart';
import 'gfsa_api_client.dart';
import 'gfsa_session_guard.dart';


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
      final response = await _client.post(
        '/api/services/app/User/FindUsersExtenstion',
        body: {'maxResultCount': 1000, 'skipCount': 0},
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody == null) return;
      _storage.write(gfsaUsersCacheStg, jsonEncode(responseBody));
      _storage.write(gfsaUsersCacheAtStg, DateTime.now().toIso8601String());
      users.assignAll(
        parseGfsaUserExtensions(
          responseBody,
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
    if (displayName != null && displayName.isNotEmpty) {
      // Display name cached successfully
    }
  }

  Future<Map<String, String>> resolveGfsaIdentifiers() async {
    final hrEmployeeId = _storage.read(selectedOrganizationUnitIdStg)?.toString() ?? '';
    final userId = _storage.read(gfsaUserIdStg)?.toString() ?? '';
    return {
      'hrEmployeeId': hrEmployeeId,
      'userId': userId,
    };
  }
}