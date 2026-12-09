import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';
import 'package:logix_app/controller/profile_controller.dart';
import 'package:logix_app/model/gfsa_monthly_attendance.dart';

class GfsaMonthlyAttendanceController extends GetxController {
  final ProfileController _profileController = Get.put(ProfileController());
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt statusCode = 0.obs;
  final RxList<GfsaMonthlyAttendanceRecord> records =
      <GfsaMonthlyAttendanceRecord>[].obs;
  final Rx<DateTime> fromDate =
      buildGfsaMonthlyAttendanceStartDate(DateTime.now()).obs;
  final Rx<DateTime> toDate = DateTime.now().obs;

  List<GfsaMonthlyAttendanceRecord> get visibleRecords =>
      filterAndSortGfsaMonthlyAttendanceRecords(
          records, fromDate.value, toDate.value);

  @override
  void onInit() {
    super.onInit();
    fetchMonthlyAttendance(startDate: fromDate.value);
  }

  Future<void> fetchMonthlyAttendance({DateTime? startDate}) async {
    final accessToken = authToken;
    var userName = resolveGfsaMonthlyAttendanceUserName(
      profileEmpCode: _profileController.profile.value.empCode,
      loginUserName: stg.read(usernameStg)?.toString(),
    );

    if (accessToken.isEmpty) {
      errorMessage.value = 'Token not found'.tr;
      return;
    }

    if (userName.isEmpty) {
      await _profileController.apiGetProfile();
      userName = resolveGfsaMonthlyAttendanceUserName(
        profileEmpCode: _profileController.profile.value.empCode,
        loginUserName: stg.read(usernameStg)?.toString(),
      );
    }

    if (userName.isEmpty) {
      errorMessage.value = 'Username not found'.tr;
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    statusCode.value = 0;

    try {
      final uri = buildGfsaMonthlyAttendanceUri(
        userName: userName,
        startDate: startDate ?? fromDate.value,
      );
      print('GFSA monthly attendance url: $uri');

      final response = await http
          .get(
            uri,
            headers: buildGfsaAuthenticatedHeaders(accessToken),
          )
          .timeout(const Duration(seconds: 30));

      statusCode.value = response.statusCode;
      print('GFSA monthly attendance status: ${response.statusCode}');
      print('GFSA monthly attendance body: ${response.body}');

      if (await logoutIfGfsaSessionExpired(
        statusCode: response.statusCode,
        body: response.body,
        serviceName: 'Attendance/GetMonthlyAttendanceById',
      )) {
        return;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final parsed = parseGfsaMonthlyAttendance(
          response.body,
          locale: Get.locale?.languageCode ?? Get.deviceLocale?.languageCode,
        );
        if (parsed.isEmpty) {
          errorMessage.value = 'No records in selected range'.tr;
        }
        GfsaSessionGuard.resetWarnings();
        records.assignAll(parsed);
      } else {
        errorMessage.value =
            '${'Unable to load attendance'.tr} (${response.statusCode})';
      }
    } on TimeoutException {
      errorMessage.value = 'The connection has timed out, Please try again!'.tr;
    } catch (error) {
      errorMessage.value = error.toString();
      print('GFSA monthly attendance error: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshCurrentRange() {
    return fetchMonthlyAttendance(startDate: fromDate.value);
  }

  Future<void> setDateRange(DateTimeRange range) async {
    final start =
        DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    fromDate.value = start;
    toDate.value = end;
    await fetchMonthlyAttendance(startDate: start);
  }

  Future<void> resetDateRange() async {
    final start = buildGfsaMonthlyAttendanceStartDate(DateTime.now());
    final end = DateTime.now();
    fromDate.value = start;
    toDate.value = end;
    await fetchMonthlyAttendance(startDate: start);
  }
}
