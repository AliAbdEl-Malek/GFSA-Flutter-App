import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../Constants.dart';
import '../model/gfsa_exemption.dart';
import '../model/gfsa_exemption_submit_result.dart';
import '../model/gfsa_lookup_item.dart';
import 'gfsa_api_client.dart';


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
      final remainingResponse = await _client.get(
        '/api/services/app/HREmployeeHelper/GetVacationsRemaining',
        query: {'empId': employeeId},
      );
      final remaining = jsonDecode(remainingResponse.body);
      normalVacationRemaining.value = _resultText(remaining);

      final usedResponse = await _client.post(
        '/api/services/app/HREmployeeHelper/CalculateUsedNormalVacationBalanceLessThanFive',
        query: {
          'employeeId': employeeId,
          'startDate': from.toUtc().toIso8601String(),
          'endDate': to.toUtc().toIso8601String(),
        },
      );
      final used = jsonDecode(usedResponse.body);
      usedNormalVacation.value = _resultText(used);

      final medicalResponse = await _client.get(
        '/api/services/app/HREmployeeHelper/GetMedicalLeave_Count',
        query: {'empId': employeeId},
      );
      final medical = jsonDecode(medicalResponse.body);
      medicalLeaveCount.value = _resultText(medical);
    } catch (error) {
      debugPrint('loadHomeBalances.error.$error');
    } finally {
      isLoadingHome.value = false;
    }
  }

  Future<void> loadVacationLookups() async {
    try {
      final response = await _client.get(
        '/api/services/app/HRVacations/GetVacationLookups',
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody == null) return;
      _storage.write(gfsaVacationLookupsCacheStg, jsonEncode(responseBody));
      final result = responseBody['result'] ?? responseBody;
      vacationTypes.assignAll(_parseLookups(responseBody, key: 'types'));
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
      final response = await _client.post(
        '/api/services/app/OrganizationUnit/FindUsersSameOrganization',
        body: {'filter': ''},
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody == null) return;
      final result = responseBody['result'] ?? responseBody;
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
      final response = await _client.post(
        '/api/services/app/HRVacations/CheckDelegatedEmployeeVacationIntersection',
        query: {
          'usrID': usrID.toString(),
          'sDate': DateFormat('MM/dd/yyyy').format(sDate),
          'eDate': DateFormat('MM/dd/yyyy').format(eDate),
        },
      );
      final responseBody = jsonDecode(response.body);
      return responseBody != null && responseBody['success'] == true;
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
      final response = await _client.post(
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
      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == true) {
        return parseGfsaExemptionCreatedId(responseBody);
      }
      if (responseBody != null && responseBody['success'] == false) {
        throw Exception(_extractErrorMessage(responseBody));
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
      final response = await _client.post(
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
      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == false) {
        debugPrint(
            'operateVacationWorkflow failed: ${_extractErrorMessage(responseBody)}');
      }
      return responseBody != null && responseBody['success'] == true;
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
      final res1Response = await _client.post(
        '/api/services/app/HRVacations/CheckHasVacationOrWeekendJoinRule',
        query: {
          'employeeId': employeeId,
          'startDate': startDate.toUtc().toIso8601String(),
          'endDate': endDate.toUtc().toIso8601String(),
          'vacationTypeId': vacationTypeId.toString(),
        },
      );
      final res1 = jsonDecode(res1Response.body);
      if (res1 != null && res1['success'] == false) {
        return _extractErrorMessage(res1);
      }

      final res2Response = await _client.post(
        '/api/services/app/HREmployeeHelper/Vacation_ValidateEmpAttedance',
        query: {
          'EmployeeCode': employeeCode,
          'fromDate': startDate.toUtc().toIso8601String(),
          'toDate': endDate.toUtc().toIso8601String(),
        },
      );
      final res2 = jsonDecode(res2Response.body);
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
      await _client.post(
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
      final response = await _client.post(
        gfsaExemptionValidationPath,
        query: {
          'empcd': employeeCode,
          'sdate': formatGfsaExemptionDate(startDate),
          'edate': formatGfsaExemptionDate(endDate),
          'Stime': startTime,
          'Etime': endTime,
        },
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == false) {
        return _extractErrorMessage(responseBody);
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
      final response = await _client.post(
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
      final responseBody = jsonDecode(response.body);
      final createdId = parseGfsaExemptionCreatedId(responseBody);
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
    final response = await _client.post(
      gfsaExemptionDeductionCheckPath,
      query: buildGfsaExemptionDeductionCheckQuery(
        startDate: startDate,
        orgUnitId: orgUnitId,
        natType: natType,
      ),
    );
    final responseBody = jsonDecode(response.body);
    return parseGfsaExemptionDeductionCheckResult(responseBody);
  }

  Future<String?> operateExemptionWorkflow({
    required int requestId,
    required int assignedTo,
    required int subjectId,
  }) async {
    try {
      await _client.post(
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
      final response = await _client.get(
        '/api/services/app/User/GetUser',
        query: {
          'id': resolvedUserId.toString(),
          'userId': resolvedUserId.toString(),
        },
      );
      final responseBody = jsonDecode(response.body);
      final result = responseBody?['result'] ?? responseBody?['Result'] ?? responseBody;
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

  Future<VacationWorkflowInfo> resolveVacationWorkflowInfo({
    required int fallbackId,
  }) async {
    try {
      final userId = resolveCurrentGfsaUserId(fallback: fallbackId);
      final response = await _client.get(
        '/api/services/app/User/GetUser',
        query: {
          'id': userId.toString(),
          'userId': userId.toString(),
        },
      );
      final responseBody = jsonDecode(response.body);
      final result = responseBody?['result'] ?? responseBody;
      final assignedTo = (result?['assignedTo'] ?? result?['AssignedTo'] ?? userId) as int?;
      final actionCode = (result?['actionCode'] ?? result?['ActionCode'] ?? 'APPROVE') as String?;
      return VacationWorkflowInfo(
        assignedTo: assignedTo ?? userId,
        actionCode: actionCode ?? 'APPROVE',
      );
    } catch (_) {
      return VacationWorkflowInfo(
        assignedTo: fallbackId,
        actionCode: 'APPROVE',
      );
    }
  }

  Future<int?> resolveExemptionAssignedTo({required int fallbackId}) async {
    try {
      final userId = resolveCurrentGfsaUserId(fallback: fallbackId);
      final response = await _client.get(
        '/api/services/app/User/GetUser',
        query: {
          'id': userId.toString(),
          'userId': userId.toString(),
        },
      );
      final responseBody = jsonDecode(response.body);
      final result = responseBody?['result'] ?? responseBody;
      final assignedTo = (result?['assignedTo'] ?? result?['AssignedTo'] ?? userId) as int?;
      return assignedTo ?? userId;
    } catch (_) {
      return fallbackId;
    }
  }

  int resolveSelectedRootUnitId({int fallback = 0, int defaultValue = 10037}) {
    final rawValue = _storage.read(selectedOrganizationUnitRootIdStg);
    final parsed = int.tryParse(rawValue?.toString().trim() ?? '');
    if (parsed != null && parsed > 0) {
      return parsed;
    }
    return defaultValue;
  }

  String _resultText(dynamic result) {
    if (result == null) return '0';
    return result.toString();
  }

  List<GfsaLookupItem> _parseLookups(Map<String, dynamic> responseBody, {required String key}) {
    final items = responseBody[key] as List?;
    if (items == null) return [];
    return items
        .whereType<Map>()
        .map((e) => GfsaLookupItem(
              id: int.tryParse(e['id']?.toString() ?? ''),
              name: e['name']?.toString() ?? '',
            ))
        .toList();
  }

  Future<void> _loadCachedLookups() async {
    final cached = _storage.read(gfsaVacationLookupsCacheStg)?.toString();
    if (cached == null || cached.isEmpty) return;
    try {
      final decoded = jsonDecode(cached);
      if (decoded is Map<String, dynamic>) {
        final map = Map<String, dynamic>.from(decoded);
        vacationTypes.assignAll(_parseLookups(map, key: 'types'));
      }
    } catch (_) {
      vacationTypes.clear();
    }
  }

  String? _tokenClaimValue(String claim) {
    try {
      final storedToken = stg.read(token)?.toString();
      if (storedToken == null || storedToken.isEmpty) return null;
      final parts = storedToken.split('.');
      if (parts.length < 2) return null;
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final json = jsonDecode(decoded) as Map<String, dynamic>;
      return json[claim]?.toString();
    } catch (_) {
      return null;
    }
  }

  int? _parsePositiveInt(dynamic value) {
    if (value == null) return null;
    final parsed = int.tryParse(value.toString());
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }
}

class VacationWorkflowInfo {
  final int assignedTo;
  final String actionCode;

  const VacationWorkflowInfo({
    required this.assignedTo,
    required this.actionCode,
  });
}