import 'dart:convert';

import 'package:get/get.dart';

import '../Constants.dart';
import '../model/gfsa_daily_attendance.dart';
import 'gfsa_api_client.dart';
import 'gfsa_session_guard.dart';
import 'profile_controller.dart';


class GfsaDailyAttendanceController extends GetxController {
  final GfsaApiClient _apiClient = GfsaApiClient();
  final isLoading = false.obs;
  final attendanceList = <GfsaDailyAttendance>[].obs;
  final selectedDate =
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)
          .obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAttendance();
  }

  void updateDate(DateTime date) {
    selectedDate.value = DateTime(date.year, date.month, date.day);
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final ProfileController profileController = Get.find<ProfileController>();
      final profile = profileController.profile.value;
      
      String? userName = stg.read(usernameStg)?.toString().trim();
      if (userName == null || userName.isEmpty) {
        userName = stg.read(saveId)?.toString().trim();
      }
      if (userName == null || userName.isEmpty) {
        userName = profile.empCode?.toString().trim();
      }
      if (userName == null || userName.isEmpty) {
        userName = profile.empID?.toString().trim();
      }

      if (userName == null || userName.isEmpty) {
        attendanceList.clear();
        errorMessage.value = 'Missing employee identification'.tr;
        return;
      }

      final date = selectedDate.value;
      // Start of day local time to match curl behavior
      final requestDate = DateTime(date.year, date.month, date.day);
      final startDate = requestDate.toUtc().toIso8601String();

      final response = await _apiClient.get(
        '/api/services/app/HREmployeeHelper/GetExemptionDailyTimesheetById',
        query: {
          'UserName': userName,
          'StartDate': startDate,
          'MaxResultCount': '1000',
        },
      );

      final responseBody = jsonDecode(response.body);
      if (responseBody != null && (responseBody['success'] == true || responseBody['result'] != null)) {
        final data = GfsaDailyAttendanceResponse.fromJson(responseBody);
        // Filter out invalid items if any, but show all valid ones
        attendanceList.value = data.result.where((e) => e.isValid).toList();
        
        if (attendanceList.isEmpty) {
          errorMessage.value = 'No attendance records for the selected date'.tr;
        }
      } else {
        attendanceList.clear();
        final error = responseBody?['error']?['message']?.toString();
        errorMessage.value = error ?? 'Unable to load attendance records'.tr;
      }
    } on GfsaSessionExpiredException {
      // Handled by client
    } catch (e) {
      errorMessage.value = 'Error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  int get presentCount => attendanceList.where((e) => e.isPresent).length;
  int get totalCount => attendanceList.length;

  bool get isWeekend {
    final day = selectedDate.value.weekday;
    // Friday = 5, Saturday = 6
    return day == DateTime.friday || day == DateTime.saturday;
  }

  int get absentCount => isWeekend ? 0 : (totalCount - presentCount);
  int get vacationCount => isWeekend ? (totalCount - presentCount) : 0;
  int get lateCount => attendanceList.where((e) => e.isLate).length;
}
