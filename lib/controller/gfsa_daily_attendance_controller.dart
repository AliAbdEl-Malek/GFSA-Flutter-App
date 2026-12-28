import 'package:get/get.dart';

import '../model/gfsa_daily_attendance.dart';
import 'gfsa_api_client.dart';
import 'gfsa_hr_controller.dart';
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
      // The daily organization timesheet is read for the current user's
      // organization unit:
      // GetAttendanceDailyTimesheetById?OrgUnitId=10043&StartDate=2026-12-26T21:00:00.000Z
      final hrController = Get.put(GfsaHrController());
      var orgUnitId = hrController.resolveSelectedOrganizationUnitId();
      if (orgUnitId <= 0) {
        await hrController.syncSelectedOrganizationContext();
        orgUnitId = hrController.resolveSelectedOrganizationUnitId();
      }

      if (orgUnitId <= 0) {
        attendanceList.clear();
        errorMessage.value = 'Missing organization unit'.tr;
        return;
      }

      final uri = buildGfsaDailyAttendanceUri(
        orgUnitId: orgUnitId,
        startDate: buildGfsaDailyAttendanceStartDate(selectedDate.value),
      );
      final response = await _apiClient.getJson(
        uri.path,
        query: uri.queryParameters,
      );

      if (response != null &&
          (response['success'] == true || response['result'] != null)) {
        final data = GfsaDailyAttendanceResponse.fromJson(response);
        // Filter out invalid items if any, but show all valid ones
        attendanceList.value = data.result.where((e) => e.isValid).toList();

        if (attendanceList.isEmpty) {
          errorMessage.value = 'No attendance records for the selected date'.tr;
        }
      } else {
        attendanceList.clear();
        final error = response?['error']?['message']?.toString();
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

  int get presentCount =>
      attendanceList.where((e) => e.isPresent && !e.isLate).length;
  int get lateCount => attendanceList.where((e) => e.isLate).length;
  int get totalCount => attendanceList.length;

  bool get isWeekend {
    final day = selectedDate.value.weekday;
    // Friday = 5, Saturday = 6
    return day == DateTime.friday || day == DateTime.saturday;
  }

  int get absentCount => isWeekend ? 0 : (totalCount - presentCount);
  int get vacationCount => isWeekend ? (totalCount - presentCount) : 0;
}
