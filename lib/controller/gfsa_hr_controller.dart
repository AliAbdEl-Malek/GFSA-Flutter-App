import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/model/gfsa_exemption.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaHrController extends GetxController {
  final GfsaApiClient _client = GfsaApiClient();
  final GetStorage _storage = GetStorage();

  final isLoadingHome = false.obs;
  final isSubmittingVacation = false.obs;
  final isSubmittingExemption = false.obs;
  final normalVacationRemaining = ''.obs;
  final usedNormalVacation = ''.obs;
  final medicalLeaveCount = ''.obs;
  final vacationTypes = <GfsaLookupItem>[].obs;
  final annualBalance = 0.obs;
  final remainingShortVacationBalance = 0.obs;
  final delegationUsers = <GfsaLookupItem>[].obs;

  Future<void> loadHomeBalances({
    required String employeeId,
    required DateTime from,
    required DateTime to,
  }) async {
    if (employeeId.isEmpty || employeeId == 'null') return;
    isLoadingHome.value = true;
    try {
      final remaining = await _client.getJson(
        '/api/services/app/HREmployeeHelper/GetVacationsRemaining',
        query: {'empId': employeeId},
      );
      normalVacationRemaining.value = _resultText(remaining);

      final used = await _client.postJson(
        '/api/services/app/HREmployeeHelper/CalculateUsedNormalVacationBalanceLessThanFive',
        query: {
          'employeeId': employeeId,
          'startDate': from.toUtc().toIso8601String(),
          'endDate': to.toUtc().toIso8601String(),
        },
      );
      usedNormalVacation.value = _resultText(used);

      final medical = await _client.getJson(
        '/api/services/app/HREmployeeHelper/GetMedicalLeave_Count',
        query: {'empId': employeeId},
      );
      medicalLeaveCount.value = _resultText(medical);
    } catch (error) {
      debugPrint('loadHomeBalances.error.$error');
    } finally {
      isLoadingHome.value = false;
    }
  }

  Future<void> loadVacationLookups() async {
    try {
      final response = await _client
          .getJson('/api/services/app/HRVacations/GetVacationLookups');
      if (response == null) return;
      _storage.write(gfsaVacationLookupsCacheStg, jsonEncode(response));
      final result = response['result'] ?? response;
      vacationTypes.assignAll(_parseLookups(response, key: 'types'));
      annualBalance.value = (result['annualBalance'] as num?)?.toInt() ?? 0;
      remainingShortVacationBalance.value =
          (result['remainingShortVacationBalance'] as num?)?.toInt() ?? 0;
    } catch (error) {
      debugPrint('loadVacationLookups.error.$error');
      _loadCachedLookups();
    }
  }

  Future<void> loadDelegationUsers() async {
    try {
      final response = await _client.postJson(
        '/api/services/app/OrganizationUnit/FindUsersSameOrganization',
        body: {'filter': ''},
      );
      if (response == null) return;
      final result = response['result'] ?? response;
      final items = result['items'] as List?;
      if (items != null) {
        delegationUsers.assignAll(items
            .map((e) => GfsaLookupItem(
                  id: int.tryParse(e['id']?.toString() ?? ''),
                  name: e['name']?.toString() ?? '',
                ))
            .where((item) => item.id != null)
            .toList());
      }
    } catch (error) {
      debugPrint('loadDelegationUsers.error.$error');
    }
  }

  Future<bool> checkDelegatedEmployeeIntersection({
    required int usrID,
    required DateTime sDate,
    required DateTime eDate,
  }) async {
    try {
      final response = await _client.postJson(
        '/api/services/app/HRVacations/CheckDelegatedEmployeeVacationIntersection',
        query: {
          'usrID': usrID.toString(),
          'sDate': DateFormat('MM/dd/yyyy').format(sDate),
          'eDate': DateFormat('MM/dd/yyyy').format(eDate),
        },
      );
      // Usually these APIs return something in result if there is an intersection
      // Or they throw error if blocked.
      return response != null && response['success'] == true;
    } catch (e) {
      return false;
    }
  }

  Future<int?> createVacationReturnId({
    required int employeeId,
    required int typeId,
    required int period,
    required DateTime startDate,
    required DateTime endDate,
    required String notes,
    required int assignedTo,
  }) async {
    isSubmittingVacation.value = true;
    try {
      final response = await _client.postJson(
        '/api/services/app/HRVacations/CreateOrEdit',
        body: {
          'employeeId': employeeId,
          'type_Id': typeId,
          'vacation_period': period,
          'start_dt': startDate.toUtc().toIso8601String(),
          'end_dt': endDate.toUtc().toIso8601String(),
          'notes': notes,
          'hrTxStatusId': 1,
          'assignedto': assignedTo,
        },
      );
      if (response != null && response['success'] == true) {
        return parseGfsaExemptionCreatedId(response);
      }
      if (response != null && response['success'] == false) {
        throw Exception(_extractErrorMessage(response));
      }
      return null;
    } catch (error) {
      debugPrint('createVacationReturnId.error.$error');
      rethrow;
    } finally {
      isSubmittingVacation.value = false;
    }
  }

  Future<bool> operateVacationWorkflow({
    required int id,
    required int assignedTo,
    required String actionCode,
    required int oldStatusId,
  }) async {
    try {
      final response = await _client.postJson(
        '/api/services/app/WorkFlow/OperateWorkflow',
        body: {
          'id': id.toString(),
          'actionCode': actionCode,
          'oldStatusId': oldStatusId,
          'assignedTo': assignedTo.toString(),
          'moduleName': 7,
          'messageDetails': {
            'message':
                'لديك مهمة جديدة بنظام خدمات الموظفين هل ترغب في ارسال هذا الطلب ؟! ',
            'userId': assignedTo.toString(),
          },
          'attachments': {'files': []},
          'chatMessages': '',
        },
      );
      if (response != null && response['success'] == false) {
        debugPrint(
            'operateVacationWorkflow failed: ${_extractErrorMessage(response)}');
      }
      return response != null && response['success'] == true;
    } catch (e) {
      debugPrint('operateVacationWorkflow error: $e');
      return false;
    }
  }

  Future<String?> validateVacation({
    required String employeeId,
    required String employeeCode,
    required int vacationTypeId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final res1 = await _client.postJson(
        '/api/services/app/HRVacations/CheckHasVacationOrWeekendJoinRule',
        query: {
          'employeeId': employeeId,
          'startDate': startDate.toUtc().toIso8601String(),
          'endDate': endDate.toUtc().toIso8601String(),
          'vacationTypeId': vacationTypeId.toString(),
        },
      );
      if (res1 != null && res1['success'] == false) {
        return _extractErrorMessage(res1);
      }

      final res2 = await _client.postJson(
        '/api/services/app/HREmployeeHelper/Vacation_ValidateEmpAttedance',
        query: {
          'EmployeeCode': employeeCode,
          'fromDate': startDate.toUtc().toIso8601String(),
          'toDate': endDate.toUtc().toIso8601String(),
        },
      );
      if (res2 != null && res2['success'] == false) {
        return _extractErrorMessage(res2);
      }

      return null;
    } catch (error) {
      return error.toString();
    }
  }

  String _extractErrorMessage(Map<String, dynamic> response) {
    final error = response['error'];
    if (error is Map) {
      return error['message']?.toString() ??
          error['details']?.toString() ??
          'Unknown error'.tr;
    }
    return response['message']?.toString() ?? 'Unknown error'.tr;
  }

  Future<String?> createVacation({
    required int employeeId,
    required int typeId,
    required int period,
    required DateTime startDate,
    required DateTime endDate,
    required String notes,
    required int assignedTo,
  }) async {
    isSubmittingVacation.value = true;
    try {
      await _client.postJson(
        '/api/services/app/HRVacations/CreateOrEdit',
        body: {
          'employeeId': employeeId,
          'type_Id': typeId,
          'vacation_period': period,
          'start_dt': startDate.toUtc().toIso8601String(),
          'end_dt': endDate.toUtc().toIso8601String(),
          'notes': notes,
          'hrTxStatusId': 1,
          'assignedto': assignedTo,
        },
      );
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      isSubmittingVacation.value = false;
    }
  }

  Future<String?> validateExemption({
    required String employeeCode,
    required DateTime startDate,
    required DateTime endDate,
    required String startTime,
    required String endTime,
  }) async {
    try {
      final response = await _client.postJson(
        gfsaExemptionValidationPath,
        query: {
          'empcd': employeeCode,
          'sdate': formatGfsaExemptionDate(startDate),
          'edate': formatGfsaExemptionDate(endDate),
          'Stime': startTime,
          'Etime': endTime,
        },
      );
      if (response != null && response['success'] == false) {
        return _extractErrorMessage(response);
      }
      return null;
    } catch (error) {
      return error.toString();
    }
  }

  Future<GfsaExemptionSubmitResult> submitExemption({
    required int requestorId,
    required String employeeCode,
    required int orgUnitId,
    required int subjectId,
    required String reason,
    required DateTime startDate,
    required DateTime endDate,
    required String startTime,
    required String endTime,
    int? creatorUnitId,
    int? rootUnitId,
    int? assignedTo,
  }) async {
    isSubmittingExemption.value = true;
    try {
      final response = await _client.postJson(
        gfsaExemptionSubmitPath,
        body: buildGfsaExemptionSubmitBody(
          requestorId: requestorId,
          employeeCode: employeeCode,
          orgUnitId: orgUnitId,
          subjectId: subjectId,
          reason: reason,
          startDate: startDate,
          endDate: endDate,
          startTime: startTime,
          endTime: endTime,
          creatorUnitId: creatorUnitId,
          rootUnitId: rootUnitId,
          assignedTo: assignedTo,
        ),
      );
      final createdId = parseGfsaExemptionCreatedId(response);
      if (createdId == null || createdId <= 0) {
        return const GfsaExemptionSubmitResult(
          errorMessage: 'Unable to create exemption request',
        );
      }
      return GfsaExemptionSubmitResult(createdId: createdId);
    } catch (error) {
      return GfsaExemptionSubmitResult(errorMessage: error.toString());
    } finally {
      isSubmittingExemption.value = false;
    }
  }

  Future<bool> checkDeductionQararExists({
    required DateTime startDate,
    required int orgUnitId,
    int natType = 2,
  }) async {
    final response = await _client.postJson(
      gfsaExemptionDeductionCheckPath,
      query: buildGfsaExemptionDeductionCheckQuery(
        startDate: startDate,
        orgUnitId: orgUnitId,
        natType: natType,
      ),
    );
    return parseGfsaExemptionDeductionCheckResult(response);
  }

  Future<String?> operateExemptionWorkflow({
    required int requestId,
    required int assignedTo,
    required int subjectId,
  }) async {
    try {
      await _client.postJson(
        gfsaExemptionWorkflowOperatePath,
        body: buildGfsaExemptionWorkflowBody(
          requestId: requestId,
          assignedTo: assignedTo,
          subjectId: subjectId,
        ),
      );
      return null;
    } catch (error) {
      return error.toString();
    }
  }

  int resolveCurrentGfsaUserId({int fallback = 0}) {
    for (final candidate in [
      _storage.read(gfsaUserIdStg),
      _tokenClaimValue(
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier',
      ),
      _tokenClaimValue('user_identifier'),
      _tokenClaimValue('sub'),
    ]) {
      final parsed = int.tryParse(candidate?.toString().trim() ?? '');
      if (parsed != null && parsed > 0) {
        return parsed;
      }
    }
    return fallback;
  }

  Future<bool> syncSelectedOrganizationContext({int? userId}) async {
    final resolvedUserId = userId ?? resolveCurrentGfsaUserId();
    if (resolvedUserId <= 0) {
      return false;
    }

    try {
      final response = await _client.getJson(
        '/api/services/app/User/GetUser',
        query: {
          'id': resolvedUserId.toString(),
          'userId': resolvedUserId.toString(),
        },
      );
      final result = response?['result'] ?? response?['Result'] ?? response;
      final items = result is Map ? result['items'] ?? result['Items'] : null;
      if (items is! List || items.isEmpty) {
        return false;
      }
      final firstItem = items.first;
      if (firstItem is! Map) {
        return false;
      }

      final item = Map<String, dynamic>.from(firstItem);
      final selectedOrganizationUnitId =
          _parsePositiveInt(item['selectedOrganizationUnitId']);
      final selectedOrganizationUnitRootId =
          _parsePositiveInt(item['selectedOrganizationUnitRootId']);
      final selectedRoleId = _parsePositiveInt(item['selectedRoleId']);
      final currentUserId = _parsePositiveInt(item['id']) ?? resolvedUserId;

      if (currentUserId > 0) {
        _storage.write(gfsaUserIdStg, currentUserId);
      }
      if (selectedOrganizationUnitId != null) {
        _storage.write(
          selectedOrganizationUnitIdStg,
          selectedOrganizationUnitId,
        );
      }
      if (selectedOrganizationUnitRootId != null) {
        _storage.write(
          selectedOrganizationUnitRootIdStg,
          selectedOrganizationUnitRootId,
        );
      }
      if (selectedRoleId != null) {
        _storage.write(selectedRoleIdStg, selectedRoleId);
      }

      return selectedOrganizationUnitId != null;
    } catch (error) {
      debugPrint('syncSelectedOrganizationContext.error.$error');

      // Profile-based fallback: use cached branchId as org unit ID
      final branchIdRaw = _storage.read('branchId');
      final branchId = int.tryParse(branchIdRaw?.toString() ?? '');
      if (branchId != null && branchId > 0) {
        _storage.write(selectedOrganizationUnitIdStg, branchId);
        if (!_storage.hasData(selectedOrganizationUnitRootIdStg)) {
          _storage.write(selectedOrganizationUnitRootIdStg, branchId);
        }
      }

      if (!_storage.hasData(selectedOrganizationUnitIdStg)) {
        final savedEmployeeCode = _storage.read(saveId)?.toString();
        if (savedEmployeeCode != null && savedEmployeeCode.isNotEmpty) {
          _storage.write(gfsaUserIdStg, resolvedUserId);
        }
      }
      return false;
    }
  }

  int resolveSelectedOrganizationUnitId({int fallback = 0}) {
    final rawValue = _storage.read(selectedOrganizationUnitIdStg);
    final parsed = int.tryParse(rawValue?.toString().trim() ?? '');
    if (parsed != null && parsed > 0) {
      return parsed;
    }
    return fallback;
  }

  int resolveSelectedRoleId({int fallback = 0}) {
    final rawValue = _storage.read(selectedRoleIdStg);
    final parsed = int.tryParse(rawValue?.toString().trim() ?? '');
    if (parsed != null && parsed > 0) {
      return parsed;
    }
    return fallback;
  }

  int resolveSelectedRootUnitId({
    int fallback = 0,
    int defaultValue = 10037,
  }) {
    for (final key in const [
      selectedOrganizationUnitRootIdStg,
      'selectedorgnizationrootid',
      'selectedRootUnitId',
      'selectedBranchRootId',
    ]) {
      final rawValue = _storage.read(key);
      final parsed = int.tryParse(rawValue?.toString().trim() ?? '');
      if (parsed != null && parsed > 0) {
        return parsed;
      }
    }
    if (fallback > 0) return fallback;
    return defaultValue;
  }

  Future<int?> resolveExemptionAssignedTo({int? fallbackId}) async {
    final roleId = resolveSelectedRoleId();
    final String workflowCode;
    if (roleId == 18 || roleId == 85) {
      workflowCode = 'Vacation_request'; // Use the same code as vacation if special role
    } else {
      workflowCode = gfsaExemptionWorkflowCode;
    }

    try {
      final response = await _client.postJson(
        gfsaExemptionWorkflowDetailsPath,
        body: {'code': workflowCode},
      );

      final payload = response?['result'] ?? response?['Result'] ?? response;
      if (payload is Map) {
        for (final source in [
          payload['currentAvailableAthenticatedTransitions'],
          payload['authorizedActionsForTheCurrentUser'],
          payload['allActionsOfPage'],
        ]) {
          final resolved = _extractAssigneeId(source);
          if (resolved != null && resolved > 0) {
            return resolved;
          }
        }
      }
    } catch (e) {
      debugPrint('resolveExemptionAssignedTo error: $e');
    }

    return fallbackId ?? 1217;
  }

  Future<({int assignedTo, String actionCode})>
      resolveVacationWorkflowInfo({int? fallbackId}) async {
    try {
      final response = await _client.postJson(
        '/api/services/app/WorkFlow/CurrentPageDetailsByCode',
        body: {'code': 'Vacation_request'},
      );

      final payload = response?['result'] ?? response?['Result'] ?? response;
      if (payload is Map) {
        for (final source in [
          payload['currentAvailableAthenticatedTransitions'],
          payload['authorizedActionsForTheCurrentUser'],
          payload['allActionsOfPage'],
        ]) {
          final info =
              _extractWorkflowInfo(source, preferredPrefix: 'VC_SendTo');
          if (info != null) {
            return info;
          }
        }
      }
    } catch (e) {
      debugPrint('resolveVacationWorkflowInfo error: $e');
    }

    return (
      assignedTo: fallbackId ?? 1217,
      actionCode: 'VC_SendToDepartmentManager'
    );
  }

  ({int assignedTo, String actionCode})? _extractWorkflowInfo(
    dynamic source, {
    String? preferredPrefix,
  }) {
    if (source is! List) return null;

    final transitions = source.whereType<Map>().toList();
    Map? selected;

    if (preferredPrefix != null) {
      selected = transitions.cast<Map?>().firstWhere(
            (item) =>
                item?['code']?.toString().startsWith(preferredPrefix) ?? false,
            orElse: () => null,
          );
    }

    selected ??= transitions.isNotEmpty ? transitions.first : null;
    if (selected == null) return null;

    final code = selected['code']?.toString();
    if (code == null) return null;

    int? userId;
    // Try toUsers then informerUsers
    for (final key in ['toUsers', 'informerUsers']) {
      final usersMap = selected[key];
      if (usersMap is Map) {
        final users = usersMap['users'];
        if (users is List && users.isNotEmpty) {
          final first = users.first;
          if (first is Map) {
            userId = int.tryParse(first['id']?.toString() ?? '');
            if (userId != null && userId > 0) break;
          }
        }
      }
    }

    if (userId != null && userId > 0) {
      return (assignedTo: userId, actionCode: code);
    }

    return null;
  }

  Future<int?> resolveVacationAssignedTo({int? fallbackId}) async {
    final info = await resolveVacationWorkflowInfo(fallbackId: fallbackId);
    return info.assignedTo;
  }

  void _loadCachedLookups() {
    final cached = _storage.read(gfsaVacationLookupsCacheStg)?.toString();
    if (cached == null || cached.isEmpty) return;
    try {
      vacationTypes.assignAll(_parseLookups(jsonDecode(cached), key: 'types'));
    } catch (_) {}
  }

  List<GfsaLookupItem> _parseLookups(Object? source, {String? key}) {
    if (key != null && source is Map) {
      final data = source['result'] ?? source['Result'] ?? source;
      if (data is Map) {
        final list = data[key] ?? data[key.capitalizeFirst];
        if (list is List) {
          final locale = Get.locale?.languageCode;
          return list
              .whereType<Map>()
              .map((item) => GfsaLookupItem.fromJson(
                  Map<String, dynamic>.from(item),
                  locale: locale))
              .where((item) => item.id != null && item.name.isNotEmpty)
              .toList();
        }
      }
    }

    final lists = <List<dynamic>>[];
    _collectLists(source, lists);
    final best = lists
        .where(
            (list) => list.whereType<Map>().any((item) => _idOf(item) != null))
        .fold<List<dynamic>>(const [],
            (current, next) => next.length > current.length ? next : current);

    final locale = Get.locale?.languageCode;
    return best
        .whereType<Map>()
        .map((item) => GfsaLookupItem.fromJson(Map<String, dynamic>.from(item),
            locale: locale))
        .where((item) => item.id != null && item.name.isNotEmpty)
        .toList();
  }

  void _collectLists(Object? source, List<List<dynamic>> lists) {
    if (source is List) {
      lists.add(source);
      for (final item in source) {
        _collectLists(item, lists);
      }
    } else if (source is Map) {
      for (final value in source.values) {
        _collectLists(value, lists);
      }
    }
  }

  String _resultText(Map<String, dynamic>? response) {
    if (response == null) return '--';
    final value = response['result'] ??
        response['Result'] ??
        response['value'] ??
        response['Value'];
    if (value is Map) {
      for (final item in value.values) {
        if (item != null) return item.toString();
      }
      return '--';
    }
    return value?.toString() ?? '--';
  }

  String? _tokenClaimValue(String claim) {
    try {
      final tokenValue = authToken;
      if (tokenValue.isEmpty) {
        return null;
      }
      final rawToken = tokenValue.toLowerCase().startsWith('bearer ')
          ? tokenValue.substring(7).trim()
          : tokenValue;
      final parts = rawToken.split('.');
      if (parts.length < 2) {
        return null;
      }
      var payloadPart = parts[1];
      // Normalize base64url padding
      while (payloadPart.length % 4 != 0) {
        payloadPart += '=';
      }
      final payload = utf8.decode(base64Url.decode(payloadPart));
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        return decoded[claim]?.toString();
      }
    } catch (_) {}
    return null;
  }

  int? _parsePositiveInt(Object? value) {
    final parsed = int.tryParse(value?.toString().trim() ?? '');
    if (parsed == null || parsed <= 0) {
      return null;
    }
    return parsed;
  }

  int? _idOf(Map item) {
    return GfsaLookupItem._asInt(
        item['id'] ?? item['Id'] ?? item['value'] ?? item['Value']);
  }

  int? _extractAssigneeId(dynamic source, {String? preferredCode}) {
    if (source is! List) return null;

    final transitions = source.whereType<Map>().toList();
    final targetCode = preferredCode ?? gfsaExemptionWorkflowTransitionCode;

    final preferred = transitions.cast<Map?>().firstWhere(
          (item) => item?['code']?.toString() == targetCode,
          orElse: () => null,
        );

    final ordered = [
      if (preferred != null) preferred,
      ...transitions.where((item) => item != preferred),
    ];

    for (final item in ordered) {
      // 1. Try toUsers (Most common for assignedTo)
      final toUsers = item['toUsers'];
      if (toUsers is Map) {
        final users = toUsers['users'];
        if (users is List && users.isNotEmpty) {
          final first = users.first;
          if (first is Map) {
            final id = int.tryParse(first['id']?.toString() ?? '');
            if (id != null && id > 0) return id;
          }
        }
      }

      // 2. Try informerUsers (Fallback)
      final informerUsers = item['informerUsers'];
      if (informerUsers is Map) {
        final users = informerUsers['users'];
        if (users is List && users.isNotEmpty) {
          final first = users.first;
          if (first is Map) {
            final id = int.tryParse(first['id']?.toString() ?? '');
            if (id != null && id > 0) return id;
          }
        }
      }
    }

    return null;
  }
}

class GfsaExemptionSubmitResult {
  const GfsaExemptionSubmitResult({
    this.createdId,
    this.errorMessage,
  });

  final int? createdId;
  final String? errorMessage;

  bool get isSuccess => createdId != null && createdId! > 0;
}

class GfsaLookupItem {
  const GfsaLookupItem({required this.id, required this.name});

  final int? id;
  final String name;

  factory GfsaLookupItem.fromJson(Map<String, dynamic> json, {String? locale}) {
    final rawName = json['displayName'] ??
        json['DisplayName'] ??
        json['displayText'] ??
        json['DisplayText'] ??
        json['name'] ??
        json['Name'] ??
        json['arabicName'] ??
        json['Arabic_Name'] ??
        json['text'] ??
        json['Text'] ??
        '';

    return GfsaLookupItem(
      id: _asInt(json['id'] ?? json['Id'] ?? json['value'] ?? json['Value']),
      name: localizedGfsaText(rawName, locale: locale),
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }
}
