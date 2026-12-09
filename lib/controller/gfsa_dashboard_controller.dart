import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/gfsa_sign_in_token_auth.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/init.dart';
import 'package:logix_app/model/gfsa_dashboard_data.dart';

class GfsaDashboardController extends GetxController {
  static const Duration _dashboardRequestTimeout = Duration(seconds: 60);
  static const Duration _dashboardRetryDelay = Duration(seconds: 2);
  static const int _dashboardMaxAttempts = 4;

  GfsaDashboardController({
    GfsaApiClient? client,
    GfsaUsersController? usersController,
  })  : _client = client ?? GfsaApiClient(),
        _usersController = usersController ?? Get.put(GfsaUsersController());

  final GfsaApiClient _client;
  final GetStorage _storage = GetStorage();
  final GfsaUsersController _usersController;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final dashboard = Rxn<GfsaDashboardData>();
  final stats = <GfsaDashboardStat>[].obs;
  Future<void>? _loadFuture;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard({bool forceRefresh = false}) {
    final activeLoad = _loadFuture;
    if (activeLoad != null) {
      return activeLoad;
    }

    final load = _loadDashboard(forceRefresh: forceRefresh);
    _loadFuture = load;
    load.whenComplete(() => _loadFuture = null);
    return load;
  }

  Future<void> refreshDashboard() => loadDashboard(forceRefresh: true);

  Future<void> _loadDashboard({required bool forceRefresh}) async {
    isLoading.value = true;
    errorMessage.value = '';
    dashboard.value = null;
    stats.clear();

    try {
      _usersController.loadCachedUsers();

      // Ensure identifiers are resolved, using storage fallback if possible
      final identifiers = await _usersController.resolveGfsaIdentifiers();
      final resolvedEmployeeCodeFromIdentifiers =
          identifiers['employeeCode'] ?? '';
      final hrEmployeeId = identifiers['hrEmployeeId'] ?? '';
      final userId = identifiers['userId'] ?? '';

      // Fallback to ProfileController's stored empID if still missing
      final profileHrId = _storage.read('hrEmployeeId')?.toString() ?? '';
      final profileUserId = _storage.read(gfsaUserIdStg)?.toString() ?? '';
      final profileEmployeeCode = _storage.read(saveId)?.toString() ?? '';

      final resolvedHrId = hrEmployeeId.isNotEmpty && hrEmployeeId != '0'
          ? hrEmployeeId
          : (profileHrId.isNotEmpty && profileHrId != '0' ? profileHrId : '');

      final resolvedEmployeeCode =
          resolvedEmployeeCodeFromIdentifiers.isNotEmpty &&
                  resolvedEmployeeCodeFromIdentifiers != '0'
              ? resolvedEmployeeCodeFromIdentifiers
              : (profileEmployeeCode.isNotEmpty && profileEmployeeCode != '0'
                  ? profileEmployeeCode
                  : (resolvedHrId.isNotEmpty && resolvedHrId != '0'
                      ? resolvedHrId
                      : ''));

      final resolvedUserId = userId.isNotEmpty && userId != '0'
          ? userId
          : (profileUserId.isNotEmpty && profileUserId != '0' ? profileUserId : '');

      final dashboardIdentity = _DashboardIdentity(
        hrEmployeeId: resolvedHrId,
        employeeCode: resolvedEmployeeCode,
        userId: resolvedUserId,
      );

      if (!forceRefresh &&
          await _loadDashboardFromCache(
            dashboardIdentity,
            allowIdentityFallback: true,
          )) {
        await GfsaSessionGuard.completeStartupDashboardLoad(success: true);
        isLoading.value = false;
        return;
      }

      // If we don't have strong identifiers yet, we might want to try 
      // calling the API with what we have (e.g. loginName) via resolveGfsaIdentifiers
      // which already does its own internal API call if needed.

      final response = await _loadDashboardWithRetry(dashboardIdentity);
      _updateStoredIdentifiers(response);
      final resolvedDashboardIdentity = _dashboardIdentity();
      final snapshot = GfsaDashboardData.fromJson(
        response ?? const <String, dynamic>{},
        locale: _locale(),
      );

      _logDashboardResult(snapshot);

      final hasUsableServiceData = _hasUsableDashboardData(
        response,
        snapshot,
      );
      if (!hasUsableServiceData) {
        final loadedCache = await _loadDashboardFromCache(
          resolvedDashboardIdentity,
          allowIdentityFallback: true,
        );
        if (loadedCache) {
          await GfsaSessionGuard.completeStartupDashboardLoad(success: true);
          return;
        }
      }
      dashboard.value = snapshot;
      stats.assignAll(
        snapshot.counters
            .map(
              (counter) =>
                  GfsaDashboardStat(label: counter.label, value: counter.value),
            )
            .toList(),
      );
      if (hasUsableServiceData) {
        await _cacheDashboardResponse(resolvedDashboardIdentity, response);
      }
      await GfsaSessionGuard.completeStartupDashboardLoad(success: true);
    } catch (error) {
      debugPrint('Dashboard load failed: $error');
      if (dashboard.value?.hasContent != true) {
        errorMessage.value = error.toString();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> _loadDashboardFromCache(
    _DashboardIdentity identity, {
    bool allowIdentityFallback = false,
  }) async {
    final cachedIdentity =
        _storage.read(gfsaDashboardCacheIdentityStg)?.toString().trim();
    final cachedJson = _storage.read(gfsaDashboardCacheStg)?.toString().trim();
    if (cachedIdentity == null ||
        cachedIdentity.isEmpty ||
        cachedJson == null ||
        cachedJson.isEmpty) {
      return false;
    }

    try {
      final decoded = jsonDecode(cachedJson);
      final cachedResponse = decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded as Map);
      final identityMatches = cachedIdentity == identity.cacheKey;
      final canUseFallback = allowIdentityFallback &&
          (identity.isWeak ||
              _cachedResponseMatchesCurrentLogin(cachedResponse) ||
              _cachedResponseMatchesIdentity(cachedResponse, identity));
      if (!identityMatches && !canUseFallback) {
        return false;
      }

      _updateStoredIdentifiers(cachedResponse);
      final resolvedIdentity = _dashboardIdentity();
      if (cachedIdentity != resolvedIdentity.cacheKey) {
        await _storage.write(
          gfsaDashboardCacheIdentityStg,
          resolvedIdentity.cacheKey,
        );
      }
      final snapshot = GfsaDashboardData.fromJson(
        cachedResponse,
        locale: _locale(),
      );
      dashboard.value = snapshot;
      stats.assignAll(
        snapshot.counters
            .map(
              (counter) =>
                  GfsaDashboardStat(label: counter.label, value: counter.value),
            )
            .toList(),
      );
      return true;
    } catch (_) {
      await _clearDashboardCache();
      return false;
    }
  }

  Future<void> _cacheDashboardResponse(
    _DashboardIdentity identity,
    Map<String, dynamic>? response,
  ) async {
    if (response == null) {
      return;
    }

    await _storage.write(gfsaDashboardCacheIdentityStg, identity.cacheKey);
    await _storage.write(gfsaDashboardCacheStg, jsonEncode(response));
    await _storage.write(
      gfsaDashboardCacheAtStg,
      DateTime.now().toIso8601String(),
    );
  }

  Future<void> _clearDashboardCache() async {
    await _storage.remove(gfsaDashboardCacheStg);
    await _storage.remove(gfsaDashboardCacheAtStg);
    await _storage.remove(gfsaDashboardCacheIdentityStg);
  }

  void _updateStoredIdentifiers(Map<String, dynamic>? response) {
    if (response == null) return;
    try {
      final result = _dashboardResultMap(response);
      if (result.isEmpty) return;
      final basicData = result['basicData'];
      Map<String, dynamic>? first;
      if (basicData is List && basicData.isNotEmpty) {
        final item = basicData.first;
        if (item is Map) {
          first = Map<String, dynamic>.from(item);
        }
      } else if (basicData is Map) {
        first = Map<String, dynamic>.from(basicData);
      }

      if (first != null) {
        final hrId =
            first['hrEmployeeId'] ?? first['employeeId'] ?? first['hREmployeeId'];
        final uId = first['userId'] ?? first['id'];

        if (hrId != null && hrId.toString() != '0') {
          _storage.write('hrEmployeeId', hrId.toString());
        }
        if (uId != null && uId.toString() != '0') {
          _storage.write(gfsaUserIdStg, uId.toString());
        }

        final employeeCode = first['employeeNumber'] ??
            first['employeeCode'] ??
            first['empCode'] ??
            first['userName'];
        if (employeeCode != null &&
            employeeCode.toString().trim().isNotEmpty &&
            employeeCode.toString() != '0') {
          _storage.write(saveId, employeeCode.toString());
        }
      }
    } catch (e) {
      debugPrint('Error updating stored identifiers from dashboard: $e');
    }
  }

  Future<Map<String, dynamic>?> _loadDashboardWithRetry(
    _DashboardIdentity dashboardIdentity,
  ) async {
    Object? lastError;
    for (var attempt = 1; attempt <= _dashboardMaxAttempts; attempt++) {
      try {
        final query = <String, String>{};
        final employeeCode = dashboardIdentity.employeeCode.isNotEmpty &&
                dashboardIdentity.employeeCode != '0'
            ? dashboardIdentity.employeeCode
            : dashboardIdentity.hrEmployeeId;
        if (employeeCode.isNotEmpty && employeeCode != '0') {
          query['EmployeeCode'] = employeeCode;
        }

        return await _client.getJson(
          '/api/services/app/EssDashboard/GetDashboardStatisticsData',
          query: query,
          // We handle session expiration ourselves to attempt a token refresh
          logoutOnSessionExpired: false,
          timeout: _dashboardRequestTimeout,
        );
      } catch (error) {
        lastError = error;

        // If it's a session error or generic failure, try to refresh token once
        if (attempt == 1 &&
            (error is GfsaSessionExpiredException ||
                error is GfsaApiException)) {
          final refreshed = await _attemptTokenRefresh();
          if (refreshed) {
            continue; // Retry immediately after successful refresh
          }
        }

        if (attempt >= _dashboardMaxAttempts) {
          // If we still fail after max attempts and it was a session error,
          // trigger the formal logout/warning flow.
          if (error is GfsaSessionExpiredException) {
            await GfsaSessionGuard.logout(serviceName: 'Dashboard');
          }
          rethrow;
        }
        await Future.delayed(_dashboardRetryDelay);
      }
    }

    throw lastError ?? const GfsaApiException(0, 'Dashboard load failed');
  }

  Future<bool> _attemptTokenRefresh() async {
    final sToken = savedSignInToken;
    if (sToken.isEmpty) return false;

    try {
      final authService = const GfsaSignInTokenAuthService();
      final response = await authService.authenticate(
        sToken,
        userName: _storage.read(usernameStg)?.toString(),
      );
      if (response.hasToken) {
        await storeAuthToken(response.accessToken!);
        if ((response.signInToken ?? '').trim().isNotEmpty) {
          await _storage.write(signInTokenStg, response.signInToken!.trim());
        }
        if (response.encryptedAccessToken != null) {
          await _storage.write(
            'encryptedAccessToken',
            response.encryptedAccessToken,
          );
        }
        if (response.userId != null && response.userId! > 0) {
          await _storage.write(gfsaUserIdStg, response.userId);
        }
        await _storage.write(erpUrl, GfsaSignInTokenAuthService.erpOrigin);
        await initContainer();
        return true;
      }
    } catch (e) {
      debugPrint('Dashboard token refresh failed: $e');
    }
    return false;
  }

  _DashboardIdentity _dashboardIdentity() {
    final loginName = _storage.read(usernameStg)?.toString();
    final savedEmployeeCode = _storage.read(saveId)?.toString();
    final user = _usersController.findByLoginName(loginName) ??
        _usersController.findByLoginName(savedEmployeeCode);

    final employeeCode = user?.empCode?.toString() ??
        _positiveString(_storage.read(saveId)) ??
        loginName ??
        _positiveString(_storage.read('employeeId')) ??
        _positiveString(_storage.read('hrEmployeeId')) ??
        '';

    String hrEmployeeId = user?.employeeId?.toString() ??
        _positiveString(_storage.read('hrEmployeeId')) ??
        _positiveString(_storage.read('employeeId')) ??
        '';

    String userId = _positiveString(_storage.read(gfsaUserIdStg)) ??
        user?.userId?.toString() ??
        '';

    if (hrEmployeeId.isEmpty || hrEmployeeId == '0') {
      if (Get.isRegistered<ProfileController>()) {
        hrEmployeeId = Get.find<ProfileController>().profile.value.empID ?? '';
      }
    }

    return _DashboardIdentity(
      hrEmployeeId: hrEmployeeId.isNotEmpty && hrEmployeeId != '0'
          ? hrEmployeeId
          : (savedEmployeeCode ?? loginName ?? ''),
      employeeCode: employeeCode.isNotEmpty && employeeCode != '0'
          ? employeeCode
          : (savedEmployeeCode ?? loginName ?? hrEmployeeId),
      userId: userId.isNotEmpty && userId != '0'
          ? userId
          : (loginName ?? savedEmployeeCode ?? ''),
    );
  }

  String? _locale() =>
      Get.locale?.languageCode ?? Get.deviceLocale?.languageCode;
}

String? _positiveString(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) {
    return null;
  }
  final parsed = int.tryParse(text);
  if (parsed == null || parsed <= 0) {
    return null;
  }
  return text;
}

Map<String, dynamic> _dashboardResultMap(Map<String, dynamic>? response) {
  if (response == null) return const <String, dynamic>{};
  final topLevel = response['result'] ?? response;
  if (topLevel is Map<String, dynamic>) {
    final nested = topLevel['result'];
    if (nested is Map<String, dynamic>) {
      return nested;
    }
    if (nested is Map) {
      return Map<String, dynamic>.from(nested);
    }
    return topLevel;
  }
  if (topLevel is Map) {
    final map = Map<String, dynamic>.from(topLevel);
    final nested = map['result'];
    if (nested is Map<String, dynamic>) {
      return nested;
    }
    if (nested is Map) {
      return Map<String, dynamic>.from(nested);
    }
    return map;
  }
  return const <String, dynamic>{};
}

Map<String, dynamic>? _firstBasicDashboardRecord(
  Map<String, dynamic>? response,
) {
  final result = _dashboardResultMap(response);
  final basicData = result['basicData'];
  if (basicData is! List || basicData.isEmpty) {
    return null;
  }

  final first = basicData.first;
  if (first is Map<String, dynamic>) {
    return first;
  }
  if (first is Map) {
    return Map<String, dynamic>.from(first);
  }
  return null;
}

String? _firstPositiveRecordValue(
  Map<String, dynamic>? record,
  Iterable<String> keys,
) {
  if (record == null) return null;
  for (final key in keys) {
    final value = _positiveString(record[key]);
    if (value != null) {
      return value;
    }
  }
  return null;
}

bool _cachedResponseMatchesIdentity(
  Map<String, dynamic>? response,
  _DashboardIdentity identity,
) {
  final record = _firstBasicDashboardRecord(response);
  final cachedEmployeeCode = _firstPositiveRecordValue(record, const [
    'employeeNumber',
    'employeeNo',
    'employeeCode',
    'empCode',
    'userName',
  ]);
  final cachedHrEmployeeId = _firstPositiveRecordValue(record, const [
    'hrEmployeeId',
    'employeeId',
    'hREmployeeId',
  ]);
  final cachedUserId = _firstPositiveRecordValue(record, const [
    'userId',
    'id',
  ]);

  if (cachedEmployeeCode == null &&
      cachedHrEmployeeId == null &&
      cachedUserId == null) {
    return false;
  }

  final employeeCodeMatches = cachedEmployeeCode != null &&
      cachedEmployeeCode ==
          (identity.employeeCode.isNotEmpty
              ? identity.employeeCode
              : identity.hrEmployeeId);
  final hrMatches = cachedHrEmployeeId != null &&
      cachedHrEmployeeId == identity.hrEmployeeId;
  final userMatches = cachedUserId != null && cachedUserId == identity.userId;

  if (cachedEmployeeCode != null && cachedUserId != null) {
    return employeeCodeMatches && userMatches;
  }

  if (cachedHrEmployeeId != null && cachedUserId != null) {
    return hrMatches && userMatches;
  }

  return employeeCodeMatches || hrMatches || userMatches;
}

bool _cachedResponseMatchesCurrentLogin(Map<String, dynamic>? response) {
  final record = _firstBasicDashboardRecord(response);
  if (record == null) return false;

  final currentLoginValues = {
    stg.read(usernameStg)?.toString().trim(),
    stg.read(saveId)?.toString().trim(),
  }..removeWhere((value) => value == null || value.isEmpty);

  if (currentLoginValues.isEmpty) {
    return false;
  }

  for (final key in const [
    'employeeNumber',
    'employeeNo',
    'employeeCode',
    'empCode',
    'userName',
    'userId',
    'id',
  ]) {
    final value = record[key]?.toString().trim();
    if (value != null && currentLoginValues.contains(value)) {
      return true;
    }
  }

  return false;
}

bool _hasUsableDashboardData(
  Map<String, dynamic>? response,
  GfsaDashboardData snapshot,
) {
  if (snapshot.sections.isNotEmpty) {
    return true;
  }

  final result = _dashboardResultMap(response);
  if (result.isEmpty) {
    return false;
  }

  for (final key in const [
    'basicData',
    'vacationData',
    'attendanceData',
    'travelData',
  ]) {
    final value = result[key];
    if (value is List && value.isNotEmpty) {
      return true;
    }
    if (value is Map && value.isNotEmpty) {
      return true;
    }
  }

  for (final key in _dashboardCounterKeys) {
    if (result.containsKey(key)) {
      return true;
    }
  }

  return false;
}

const List<String> _dashboardCounterKeys = [
  'vacationStatusCount',
  'overtimeStatusCount',
  'travelStatusCount',
  'exemptionStatusCount',
  'delegationStatusCount',
  'deductionQararStatusCount',
  'ticketStatusCount',
  'resignationStatusCount',
  'jobOfferStatusCount',
  'salaryCertificateStatusCount',
];

class _DashboardIdentity {
  const _DashboardIdentity({
    required this.hrEmployeeId,
    required this.employeeCode,
    required this.userId,
  });

  final String hrEmployeeId;
  final String employeeCode;
  final String userId;

  bool get isWeak {
    final loginName = stg.read(usernameStg)?.toString().trim();
    final savedEmployeeCode = stg.read(saveId)?.toString().trim();
    final weakValues = {
      if (loginName != null && loginName.isNotEmpty) loginName,
      if (savedEmployeeCode != null && savedEmployeeCode.isNotEmpty)
        savedEmployeeCode,
    };
    if (weakValues.isEmpty) {
      return false;
    }
    return weakValues.contains(hrEmployeeId) ||
        weakValues.contains(employeeCode) ||
        weakValues.contains(userId);
  }

  String get cacheKey {
    final primary = employeeCode.isNotEmpty ? employeeCode : hrEmployeeId;
    return '$primary|$userId';
  }
}

class GfsaDashboardStat {
  const GfsaDashboardStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

void _logDashboardResult(GfsaDashboardData snapshot) {
  debugPrint('--- Dashboard Parse Result ---');
  for (var section in snapshot.sections) {
    debugPrint('Section: ${section.title} (${section.key})');
    for (var record in section.records) {
      if (record.title != null) {
        debugPrint('  Record: ${record.title}');
      }
      for (var field in record.fields) {
        debugPrint('    ${field.label}: ${field.value}');
      }
    }
  }
  for (var counter in snapshot.counters) {
    debugPrint('Counter: ${counter.label}: ${counter.value}');
  }
  debugPrint('------------------------------');
}
