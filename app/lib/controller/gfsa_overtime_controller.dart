import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_overtime.dart';
import 'package:logix_app/model/gfsa_overtime_detail.dart';
import 'package:logix_app/router/route_constants.dart';

class GfsaOvertimeController extends GetxController {
  final ProfileController _profileController = Get.put(ProfileController());
  final GfsaUsersController _usersController = Get.put(GfsaUsersController());
  final GfsaApiClient _apiClient = GfsaApiClient();

  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final errorMessage = ''.obs;
  final totalCount = 0.obs;
  final hasMore = true.obs;
  final records = <GfsaOvertimeLineRecord>[].obs;

  final isLoadingDetail = false.obs;
  final overtimeDetail = Rxn<GfsaOvertimeDetail>();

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
    return fetchOvertimeLines(refresh: true);
  }

  Future<void> fetchOvertimeLines({
    bool refresh = false,
    String? requestNumber,
    String? qararNumber,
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

      final uri = buildGfsaOvertimeListUri(
        employeeId: employeeId,
        maxResultCount: pageSize,
        skipCount: _skipCount,
        requestNumber: this.requestNumber,
        qararNumber: this.qararNumber,
      );
      debugPrint('GFSA overtime url: $uri');

      final response = await _apiClient.getJson(
        uri.path,
        query: uri.queryParameters,
      );

      if (response == null || response['success'] == false) {
        errorMessage.value = 'Unable to load overtime'.tr;
        return;
      }

      final parsedRecords = parseGfsaOvertimeLines(jsonEncode(response));
      final parsedTotal = parseGfsaOvertimeTotalCount(jsonEncode(response));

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
      final response = await _apiClient.getJson(
        '/api/services/app/HROvertimeTxs/GetHROvertimeTxForEdit',
        query: {'id': id.toString()},
        logoutOnSessionExpired: false,
      );

      if (response != null && response['success'] == true) {
        overtimeDetail.value = GfsaOvertimeDetail.fromJson(response['result']);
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
}
