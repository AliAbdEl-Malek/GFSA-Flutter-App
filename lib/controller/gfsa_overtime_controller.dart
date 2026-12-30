import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../Constants.dart';
import '../model/gfsa_overtime.dart';
import '../model/gfsa_overtime_detail.dart';
import 'gfsa_api_client.dart';
import 'gfsa_session_guard.dart';
import 'gfsa_users_controller.dart';
import 'profile_controller.dart';


class GfsaOvertimeController extends GetxController {
  final ProfileController _profileController = Get.put(ProfileController());
  final GfsaUsersController _usersController = Get.put(GfsaUsersController());
  final GfsaApiClient _apiClient = GfsaApiClient();

  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final errorMessage = ''.obs;
  final totalCount = 0.obs;
  final hasMore = true.obs;
  final RxInt selectedYear = (DateTime.now().year < 2026 ? 2026 : DateTime.now().year).obs;
  final records = <GfsaOvertimeLineRecord>[].obs;

  List<GfsaOvertimeLineRecord> get visibleRecords => records.where((record) {
        final date = record.lineDate;
        if (date == null) return false;
        return date.year == selectedYear.value;
      }).toList();

  final isLoadingDetail = false.obs;
  final overtimeDetail = Rxn<GfsaOvertimeDetail>();

  final isSubmitting = false.obs;
  final paytxLines = <Map<String, dynamic>>[].obs;
  final lookups = Rxn<Map<String, dynamic>>();

  String requestNumber = '';
  String qararNumber = '';
  int _skipCount = 0;
  final int pageSize;
  final bool autoLoad;

  GfsaOvertimeController({
    this.pageSize = 10,
    this.autoLoad = true,
  });

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      fetchOvertimeLines(refresh: true);
    }
  }

  @override
  void onReady() {
    super.onReady();
  }

  Future<void> refreshLines() {
    return fetchOvertimeLines(refresh: true, year: selectedYear.value);
  }

  Future<void> setYear(int year) async {
    if (year < 2026) return;
    selectedYear.value = year;
    await fetchOvertimeLines(refresh: true, year: year);
  }

  Future<void> fetchOvertimeLines({
    bool refresh = false,
    String? requestNumber,
    String? qararNumber,
    int? year,
  }) async {
    // Ensure we don't trigger state changes during build
    await Future.microtask(() {});

    if (refresh) {
      isLoading.value = true;
      errorMessage.value = '';
      this.requestNumber = requestNumber?.trim() ?? '';
      this.qararNumber = qararNumber?.trim() ?? '';
      _skipCount = 0;
      records.clear();
      totalCount.value = 0;
      hasMore.value = true;
    } else {
      isLoadingMore.value = true;
    }

    final employeeId = await _employeeId();
    if (employeeId.isEmpty) {
      isLoading.value = false;
      isLoadingMore.value = false;
      debugPrint('GFSA Overtime: Employee ID not found');
      errorMessage.value = 'Employee id not found'.tr;
      return;
    }

    try {
      final accessToken = authToken;
      if (accessToken.isEmpty) {
        isLoading.value = false;
        isLoadingMore.value = false;
        errorMessage.value = 'Token not found'.tr;
        return;
      }

      final targetYear = year ?? selectedYear.value;
      selectedYear.value = targetYear;

      final uri = buildGfsaOvertimeListUri(
        employeeId: employeeId,
        maxResultCount: pageSize,
        skipCount: _skipCount,
        requestNumber: this.requestNumber,
        qararNumber: this.qararNumber,
        year: targetYear,
      );
      debugPrint('GFSA overtime url: $uri');

      final response = await _apiClient.get(
        uri.path,
        query: uri.queryParameters,
      );

      final responseBody = jsonDecode(response.body);
      if (responseBody == null || responseBody['success'] == false) {
        errorMessage.value = 'Unable to load overtime'.tr;
        return;
      }

      final parsedRecords = parseGfsaOvertimeLines(jsonEncode(responseBody));
      final parsedTotal = parseGfsaOvertimeTotalCount(jsonEncode(responseBody));

      totalCount.value = parsedTotal;
      if (refresh) {
        records.assignAll(parsedRecords);
      } else {
        records.addAll(parsedRecords);
      }
      _skipCount = records.length;
      hasMore.value = parsedTotal > 0
          ? records.length < parsedTotal
          : parsedRecords.length >= pageSize;
    } on GfsaSessionExpiredException {
      errorMessage.value = 'GFSA session expired'.tr;
    } on TimeoutException {
      errorMessage.value = 'The connection has timed out, Please try again!'.tr;
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> fetchOvertimeDetail(int id) async {
    isLoadingDetail.value = true;
    overtimeDetail.value = null;
    try {
      final response = await _apiClient.get(
        '/api/services/app/HROvertimeTxs/GetHROvertimeTxForEdit',
        query: {'id': id.toString()},
        logoutOnSessionExpired: false,
      );

      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == true) {
        overtimeDetail.value = GfsaOvertimeDetail.fromJson(responseBody['result']);
        return;
      }
      errorMessage.value = 'Unable to load overtime'.tr;
    } on GfsaSessionExpiredException {
      errorMessage.value = 'GFSA session expired'.tr;
    } catch (e) {
      debugPrint('Error loading overtime detail: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoading.value || isLoadingMore.value) {
      return;
    }
    await fetchOvertimeLines(
      refresh: false,
      requestNumber: requestNumber,
      qararNumber: qararNumber,
    );
  }

  Future<String> _employeeId() async {
    final identifiers = await _usersController.resolveGfsaIdentifiers();
    var empId = identifiers['hrEmployeeId'] ?? '';
    if (empId.isNotEmpty && empId != '0') {
      return empId;
    }

    _usersController.loadCachedUsers();
    if (_usersController.users.isEmpty) {
      await _usersController.refreshUsersCache();
    }

    empId = resolveGfsaOvertimeEmployeeId(
      profileEmpId: _profileController.profile.value.empID,
      loginUserName: stg.read(usernameStg)?.toString(),
      fallbackIdentifiers: [
        _profileController.profile.value.empCode,
        stg.read(saveId)?.toString(),
      ],
      users: _usersController.users,
    );
    if (empId.isNotEmpty) {
      return empId;
    }

    if (_profileController.profile.value.empID == null ||
        _profileController.profile.value.empID.toString() == 'null' ||
        _profileController.profile.value.empID.toString() == '0') {
      await _profileController.apiGetProfile();
    }

    if (_usersController.users.isEmpty) {
      await _usersController.refreshUsersCache();
    }

    empId = resolveGfsaOvertimeEmployeeId(
      profileEmpId: _profileController.profile.value.empID,
      loginUserName: stg.read(usernameStg)?.toString(),
      fallbackIdentifiers: [
        _profileController.profile.value.empCode,
        stg.read(saveId)?.toString(),
      ],
      users: _usersController.users,
    );
    if (empId.isNotEmpty) {
      return empId;
    }
    return '';
  }

  Future<String?> calculateEndDate({
    required int nDays,
    required int hDays,
    required String sDate,
    required String employeeNumber,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/services/app/HROvertimeTxs/CalculateEndDate',
        body: {
          'nDays': nDays,
          'hDays': hDays,
          'sDate': sDate,
          'employeeNumber': employeeNumber,
        },
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == true) {
        return responseBody['result']['eDate']?.toString();
      }
    } catch (e) {
      debugPrint('calculateEndDate error: $e');
    }
    return null;
  }

  Future<bool> checkHasOvertime({
    required String sdate,
    required String edate,
    required String empId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/services/app/HREmployeeHelper/CheckEmpHasOverTime',
        query: {
          'sdate': sdate,
          'edate': edate,
          'empId': empId,
          'paytxlineId': '0',
        },
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == true) {
        return responseBody['result']?.toString() == "0";
      }
    } catch (e) {
      debugPrint('checkHasOvertime error: $e');
    }
    return false;
  }

  Future<int?> createOvertime({
    required int organizationUnitId,
    required int creatorBranchId,
    required int yearId,
    required int periodId,
    required String name,
    required String notes,
    required String reqBy,
    required int assignedTo,
    required List<Map<String, dynamic>> lines,
  }) async {
    isSubmitting.value = true;
    try {
      final response = await _apiClient.post(
        '/api/services/app/HROvertimeTxs/Create',
        body: {
          'organizationUnitId': organizationUnitId,
          'creatorBranchId': creatorBranchId,
          'year_Id': yearId,
          'tx_dt': DateTime.now().toUtc().toIso8601String(),
          'periodId': periodId,
          'name': name,
          'notes': notes,
          'hrTxStatusId': 1,
          'budget_ref': 0,
          'reqBy': reqBy,
          'rejectReason': '',
          'assignedTo': assignedTo,
          'paytxLines': lines,
        },
      );

      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == true) {
        return responseBody['result'] as int?;
      }
    } catch (e) {
      debugPrint('createOvertime error: $e');
    } finally {
      isSubmitting.value = false;
    }
    return null;
  }

  Future<bool> operateWorkflow({
    required int id,
    required int assignedTo,
    required String actionCode,
    required int oldStatusId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/services/app/WorkFlow/OperateWorkflow',
        body: {
          'id': id.toString(),
          'actionCode': actionCode,
          'oldStatusId': oldStatusId,
          'assignedTo': assignedTo.toString(),
          'moduleName': 7,
          'messageDetails': {
            'message': 'Overtime request $id',
            'userId': assignedTo.toString(),
          },
          'attachments': {'files': []},
          'chatMessages': '',
        },
      );
      final responseBody = jsonDecode(response.body);
      return responseBody != null && responseBody['success'] == true;
    } catch (e) {
      debugPrint('operateWorkflow error: $e');
    }
    return false;
  }

  Future<void> loadCreateOvertimeLookups() async {
    try {
      final response = await _apiClient.get(
        '/api/services/app/HROvertimeTxs/GetHROvertimeTxForCreate',
      );
      final responseBody = jsonDecode(response.body);
      if (responseBody != null && responseBody['success'] == true) {
        lookups.value = responseBody['result'];
      }
    } catch (e) {
      debugPrint('loadCreateOvertimeLookups error: $e');
    }
  }
}