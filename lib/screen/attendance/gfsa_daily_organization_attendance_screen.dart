import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Constants.dart';
import '../../controller/gfsa_daily_attendance_controller.dart';
import '../../model/gfsa_daily_attendance.dart';
import '../../widget/appbar.dart';
import '../../widget/gfsa_bottom_nav_bar.dart';
import '../../widget/gfsa_chrome.dart';

class GfsaDailyOrganizationAttendanceScreen extends StatefulWidget {
  const GfsaDailyOrganizationAttendanceScreen({super.key});

  @override
  State<GfsaDailyOrganizationAttendanceScreen> createState() =>
      _GfsaDailyOrganizationAttendanceScreenState();
}

class _GfsaDailyOrganizationAttendanceScreenState
    extends State<GfsaDailyOrganizationAttendanceScreen> {
  final GfsaDailyAttendanceController _attendanceController =
      Get.put(GfsaDailyAttendanceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        'Daily organization attendance'.tr,
      ),
      bottomNavigationBar: const GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.calendar,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(() {
            if (_attendanceController.isLoading.value &&
                _attendanceController.attendanceList.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            final items = _attendanceController.attendanceList;

            return RefreshIndicator(
              onRefresh: _attendanceController.loadAttendance,
              child: ListView.separated(
                padding: gfsaPagePadding(),
                itemCount: items.isEmpty ? 3 : items.length + 2,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _DailyAttendanceHero(
                      total: _attendanceController.totalCount,
                      present: _attendanceController.presentCount,
                      late: _attendanceController.lateCount,
                      absent: _attendanceController.absentCount,
                      vacation: _attendanceController.vacationCount,
                      isWeekend: _attendanceController.isWeekend,
                    );
                  }
                  if (index == 1) {
                    return _DateFilterBar(
                      date: _attendanceController.selectedDate.value,
                      onTap: () => _showFilterSheet(context),
                    );
                  }
                  if (items.isEmpty) {
                    return _EmptyAttendanceState(
                      message: _attendanceController.errorMessage.value,
                      onRetry: _attendanceController.loadAttendance,
                    );
                  }
                  return _DailyEmployeeCard(
                    attendance: items[index - 2],
                    isWeekend: _attendanceController.isWeekend,
                  );
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _attendanceController.selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: kPrimaryColor,
              onPrimary: Colors.white,
              onSurface: kColorsDeepPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _attendanceController.updateDate(picked);
    }
  }
}

class _DateFilterBar extends StatelessWidget {
  const _DateFilterBar({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final dateStr = isArabic
        ? '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}'
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

    return GfsaSurface(
      radius: 20.r,
      padding: EdgeInsets.all(14.r),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: kGfsaMint,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: kGfsaBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 20.r,
                      color: kColorsPrimary,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date'.tr,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: kColorsBlackLight,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            dateStr,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w900,
                              color: kColorsDeepPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 22.r,
                      color: kColorsBlackLight,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          SizedBox(
            width: 54.r,
            height: 54.r,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: kGfsaGold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18.r),
                ),
              ),
              child: Icon(Icons.search_rounded, size: 24.r),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyAttendanceHero extends StatelessWidget {
  const _DailyAttendanceHero({
    required this.total,
    required this.present,
    required this.late,
    required this.absent,
    this.vacation = 0,
    this.isWeekend = false,
  });

  final int total;
  final int present;
  final int late;
  final int absent;
  final int vacation;
  final bool isWeekend;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily organization attendance'.tr,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kColorsDeepPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 20.sp,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '$total ${'employees'.tr}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              GfsaIconBadge(
                icon: Icons.groups_2_rounded,
                color: kAccent2Color,
                backgroundColor: kAccent2Color.withValues(alpha: .12),
                size: 48.r,
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(child: _Metric(label: 'Present'.tr, value: '$present')),
              SizedBox(width: 8.w),
              Expanded(child: _Metric(label: 'Late'.tr, value: '$late')),
              SizedBox(width: 8.w),
              Expanded(
                child: _Metric(
                  label: isWeekend ? 'Vacation'.tr : 'Absent'.tr,
                  value: isWeekend ? '$vacation' : '$absent',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyAttendanceState extends StatelessWidget {
  const _EmptyAttendanceState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return GfsaStatusPanel(
      icon: Icons.event_busy_rounded,
      title: 'No attendance records for the selected date'.tr,
      message: message.isEmpty
          ? 'Try another date or pull down to refresh'.tr
          : message,
      onRetry: onRetry,
    );
  }
}

class _DailyEmployeeCard extends StatelessWidget {
  const _DailyEmployeeCard({
    required this.attendance,
    this.isWeekend = false,
  });

  final GfsaDailyAttendance attendance;
  final bool isWeekend;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == Arabic;
    final bool isPresent = attendance.isPresent;
    final bool isLate = attendance.isLate;
    final statusLabel = isLate
        ? 'Late'.tr
        : (isPresent
            ? 'Present'.tr
            : (isWeekend ? 'Vacation'.tr : 'Absent'.tr));
    final statusColor = isLate
        ? kColorsOrange
        : (isPresent
            ? kColorsSuccess
            : (isWeekend ? kGfsaGold : kColorsDanger));
    final highlightColor =
        isPresent && !isLate ? null : statusColor.withValues(alpha: .06);

    return GfsaSurface(
      radius: 20.r,
      padding: EdgeInsets.all(16.r),
      child: Container(
        decoration: BoxDecoration(
          color: highlightColor,
          borderRadius: BorderRadius.circular(16.r),
          border: highlightColor == null
              ? null
              : Border.all(color: statusColor.withValues(alpha: .28)),
        ),
        padding: EdgeInsets.all(highlightColor == null ? 0 : 10.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: kColorsPrimary.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '#${attendance.userId ?? '--'}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: kColorsPrimary,
                    ),
                  ),
                ),
                const Spacer(),
                _StatusPill(label: statusLabel, color: statusColor),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              attendance.getDisplayName(isArabic),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 18.sp,
                  ),
            ),
            if (attendance.shiftName != null &&
                attendance.shiftName!.trim().isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(
                attendance.shiftName!.trim(),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: kGfsaGold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            SizedBox(height: 12.h),
            const Divider(height: 1),
            SizedBox(height: 12.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 420;
                final tileWidth = wide
                    ? (constraints.maxWidth - 20.w) / 3
                    : (constraints.maxWidth - 10.w) / 2;
                return Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: [
                    SizedBox(
                      width: tileWidth,
                      child: _TimeBlock(
                        label: 'Entry time'.tr,
                        time: attendance.entryTime,
                        icon: Icons.login_rounded,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _TimeBlock(
                        label: 'Exit time'.tr,
                        time: attendance.exitTime,
                        icon: Icons.logout_rounded,
                        color: Colors.orange,
                      ),
                    ),
                    SizedBox(
                      width: tileWidth,
                      child: _TimeBlock(
                        label: 'Late hours'.tr,
                        time: attendance.deductionDisplay ?? '--:--',
                        icon: Icons.schedule_rounded,
                        color: isLate ? kColorsDanger : kColorsPrimary,
                      ),
                    ),
                  ],
                );
              },
            ),
            if (attendance.notes?.isNotEmpty == true) ...[
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withValues(alpha: .05)
                      : kGfsaMist,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: kGfsaBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.notes_rounded,
                        size: 16.r, color: kColorsBlackLight),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        attendance.notes!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: kColorsBlackLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  const _TimeBlock({
    required this.label,
    required this.time,
    required this.icon,
    required this.color,
  });

  final String label;
  final String? time;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.r, color: color.withValues(alpha: .7)),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                color: kColorsBlackLight,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          time ?? '--:--',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: kColorsDeepPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 14.sp,
              ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: kGfsaMint,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kGfsaBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: kColorsDeepPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 22.sp,
                ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: kColorsBlackLight,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}
