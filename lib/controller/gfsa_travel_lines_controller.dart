import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_travel_lines.dart';
import 'package:logix_app/model/gfsa_travel_detail.dart';

class GfsaTravelLinesController extends GetxController {
  final ProfileController _profileController = Get.put(ProfileController());
  final GfsaUsersController _usersController = Get.put(GfsaUsersController());
  final GfsaApiClient _apiClient = GfsaApiClient();

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxInt statusCode = 0.obs;
  final RxInt totalCount = 0.obs;
  final RxInt selectedYear = (DateTime.now().year < 2026 ? 2026 : DateTime.now().year).obs;
  final RxList<GfsaTravelRecord> records = <GfsaTravelRecord>[].obs;

  List<GfsaTravelRecord> get visibleRecords => records.where((record) {
        final date = record.startDate ?? record.endDate;
        if (date == null) return false;
        return date.year == selectedYear.value;
      }).toList();

  final isLoadingDetail = false.obs;
  final travelDetail = Rxn<GfsaTravelDetail>();

  @override
  void onInit() {
    super.onInit();
    fetchTravelLines();
  }

  @override
  void onReady() {
    super.onReady();
  }

  Future<void> refreshTravelLines() {
    return fetchTravelLines(year: selectedYear.value);
  }

  Future<void> setYear(int year) async {
    if (year < 2026) return;
    selectedYear.value = year;
    await fetchTravelLines(year: year);
  }

  Future<void> fetchTravelDetail(int id) async {
    isLoadingDetail.value = true;
    travelDetail.value = null;
    try {
      final response = await _apiClient.getJson(
        '/api/services/app/HRTrvTxs/GetHRTrvTxForEdit',
        query: {'id': id.toString()},
      );

      if (response != null && response['success'] == true) {
        travelDetail.value = GfsaTravelDetail.fromJson(response['result']);
      }
    } catch (e) {
      debugPrint('Error loading travel detail: $e');
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> fetchTravelLines({int? year}) async {
    // Ensure we don't trigger state changes during build
    await Future.microtask(() {});

    isLoading.value = true;
    errorMessage.value = '';
    statusCode.value = 0;

    final accessToken = authToken;
    if (accessToken.isEmpty) {
      isLoading.value = false;
      errorMessage.value = 'Token not found'.tr;
      return;
    }

    try {
      final identifiers = await _usersController.resolveGfsaIdentifiers();
      var employeeId = int.tryParse(identifiers['hrEmployeeId'] ?? '') ?? 0;

      if (employeeId == 0) {
        if (_profileController.profile.value.empID == null ||
            _profileController.profile.value.empID.toString() == 'null' ||
            _profileController.profile.value.empID.toString() == '0') {
          await _profileController.apiGetProfile();
        }

        if (_usersController.users.isEmpty) {
          await _usersController.refreshUsersCache();
        }

        employeeId = resolveGfsaTravelEmployeeId(
          profileEmpId: _profileController.profile.value.empID,
          loginUserName: stg.read(usernameStg)?.toString(),
          users: _usersController.users,
        );
      }

      if (employeeId == 0) {
        errorMessage.value = 'Employee ID not found'.tr;
        isLoading.value = false;
        return;
      }

      debugPrint('GFSA travel lines using employeeId: $employeeId');

      final targetYear = year ?? selectedYear.value;
      selectedYear.value = targetYear;

      final uri = buildGfsaTravelLinesUri(
        employeeId: employeeId,
        year: targetYear,
        sorting: '',
        skipCount: 0,
        maxResultCount: 2000,
      );

      final response = await _apiClient.getJson(
        uri.path,
        query: uri.queryParameters,
      );

      if (response == null || response['success'] == false) {
        errorMessage.value = 'Unable to load travel lines'.tr;
        return;
      }

      final body = jsonEncode(response);
      records.assignAll(parseGfsaTravelLines(body));
      totalCount.value = parseGfsaTravelLinesTotalCount(body);
    } on GfsaSessionExpiredException {
      errorMessage.value = 'GFSA session expired'.tr;
    } catch (error) {
      errorMessage.value = error.toString();
      debugPrint('GFSA travel lines error: $error');
    } finally {
      isLoading.value = false;
    }
  }
}
