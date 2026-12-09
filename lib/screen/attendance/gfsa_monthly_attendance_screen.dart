import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_monthly_attendance_controller.dart';
import 'package:logix_app/model/gfsa_monthly_attendance.dart';
import 'package:logix_app/router/route_constants.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_bottom_nav_bar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaMonthlyAttendanceScreen extends StatelessWidget {
  GfsaMonthlyAttendanceScreen({super.key});

  final GfsaMonthlyAttendanceController controller =
      Get.put(GfsaMonthlyAttendanceController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        'GFSA Monthly Attendance'.tr,
        show: true,
        leading: const GfsaBackButton(),
      ),
      bottomNavigationBar: GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.calendar,
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.refreshCurrentRange,
          child: _buildBody(context),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading.value && controller.records.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final visibleRecords = controller.visibleRecords;

    if (controller.errorMessage.value.isNotEmpty &&
        controller.records.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'Unable to load attendance'.tr,
        message: controller.errorMessage.value,
        icon: Icons.error_outline,
      );
    }

    if (controller.records.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'No attendance records'.tr,
        message: 'Pull down to refresh'.tr,
        icon: Icons.event_busy_outlined,
      );
    }

    if (visibleRecords.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'No records in selected range'.tr,
        message: 'Try another date range or reset the filter'.tr,
        icon: Icons.filter_alt_off_outlined,
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(12.r),
      itemCount: visibleRecords.length + 2,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (index == 0) {
          return GfsaFadeSlide(
            child: _SummaryHeader(
              count: visibleRecords.length,
              isRefreshing: controller.isLoading.value,
            ),
          );
        }
        if (index == 1) {
          return GfsaFadeSlide(
            delay: const Duration(milliseconds: 35),
            child: _FilterPanel(
              fromDate: controller.fromDate.value,
              toDate: controller.toDate.value,
              onSelectRange: () => _pickDateRange(context),
              onReset: controller.resetDateRange,
            ),
          );
        }
        return GfsaFadeSlide(
          delay: Duration(milliseconds: (index * 35).clamp(0, 220)),
          child: _AttendanceCard(record: visibleRecords[index - 2]),
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
  }) {
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        GfsaFadeSlide(
          child: _SummaryHeader(
            count: controller.visibleRecords.length,
            isRefreshing: controller.isLoading.value,
          ),
        ),
        SizedBox(height: 10.h),
        GfsaFadeSlide(
          delay: const Duration(milliseconds: 35),
          child: _FilterPanel(
            fromDate: controller.fromDate.value,
            toDate: controller.toDate.value,
            onSelectRange: () => _pickDateRange(context),
            onReset: controller.resetDateRange,
          ),
        ),
        SizedBox(height: 10.h),
        GfsaStatusPanel(
          icon: icon,
          title: title,
          message: message,
          onRetry: controller.refreshCurrentRange,
        ),
      ],
    );
  }



  Future<void> _pickDateRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: controller.fromDate.value,
        end: controller.toDate.value,
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: kColorsPrimary,
                  onPrimary: kColorsBackground,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (range != null) {
      await controller.setDateRange(range);
    }
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.count,
    required this.isRefreshing,
  });

  final int count;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 20.r,
      child: Row(
        children: [
          GfsaIconBadge(icon: Icons.calendar_month, size: 46.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly attendance'.tr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsBlack,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '$count ${'records'.tr}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          if (isRefreshing)
            SizedBox(
              width: 22.r,
              height: 22.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }
}

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.fromDate,
    required this.toDate,
    required this.onSelectRange,
    required this.onReset,
  });

  final DateTime fromDate;
  final DateTime toDate;
  final VoidCallback onSelectRange;
  final Future<void> Function() onReset;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final formatter = DateFormat('yyyy-MM-dd', locale);
    final isSameDay = fromDate.year == toDate.year &&
        fromDate.month == toDate.month &&
        fromDate.day == toDate.day;

    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: kColorsPrimaryLight,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.date_range,
                  color: kColorsPrimary,
                  size: 20.r,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter by date'.tr,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: kColorsBlack,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isSameDay
                          ? formatter.format(fromDate)
                          : '${formatter.format(fromDate)} ${'to'.tr} ${formatter.format(toDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: onSelectRange,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: kColorsPrimaryLight,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: kColorsPrimary.withValues(alpha: .14),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Date Start :'.tr,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: kColorsBlackLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          formatter.format(fromDate),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: onSelectRange,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: kColorsBackground,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: kColorsPrimary.withValues(alpha: .14),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Date End :'.tr,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: kColorsBlackLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          formatter.format(toDate),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: kColorsBlack,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.today_outlined),
              label: Text('This month'.tr),
            ),
          ),
          SizedBox(height: 2.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'Tap the date boxes to choose a range'.tr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsBlackLight2,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.record});

  final GfsaMonthlyAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    var entries = record.displayEntries;

    if (record.isVacation || record.isHoliday) {
      // For vacations and holidays, we want to see the key details
      // and ensure the status fields (vacation/holiday) are visible if they are the reason
      entries = entries.where((e) {
        final key = e.key.toLowerCase();
        return key.contains('date') ||
            key == 'day' ||
            key == 'vacation' ||
            key == 'holiday' ||
            key == 'shiftname' ||
            key == 'vacationtypeid';
      }).take(6).toList();
    } else if (entries.length > 6) {
      // Normal days: show main attendance fields
      // Usually the first few fields in displayOrder are entry/exit/total/deduction
      entries = entries.take(6).toList();
    }

    final isToday = record.isForDay(DateTime.now());
    final locale = Localizations.localeOf(context).languageCode;
    final dateLabel = record.attendanceDate == null
        ? record.title
        : DateFormat('EEEE, d MMMM y', locale).format(record.attendanceDate!);

    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: Container(
        padding: EdgeInsets.all(isToday ? 10.r : 0),
        decoration: BoxDecoration(
          color: isToday ? kColorsPrimaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
          border: isToday
              ? Border.all(color: kColorsPrimary.withValues(alpha: .22))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isToday ? kColorsDeepPrimary : kColorsPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                if (record.isHoliday) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: kColorsOrange,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Holiday'.tr,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBackground,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
                if (isToday) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: kColorsPrimary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Today'.tr,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBackground,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 10.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 720
                    ? 3
                    : constraints.maxWidth < 320
                        ? 1
                        : 2;
                final tileWidth = columns == 1
                    ? constraints.maxWidth
                    : (constraints.maxWidth - ((columns - 1) * 10.w)) / columns;

                return Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: entries.map(
                    (entry) {
                      Color? backgroundColor;
                      IconData? icon;
                      Color? iconColor;

                      if (entry.key == 'entrytime') {
                        backgroundColor = Colors.green.withValues(alpha: .08);
                        icon = Icons.login_rounded;
                        iconColor = Colors.green;
                      } else if (entry.key == 'exittime') {
                        backgroundColor = Colors.blue.withValues(alpha: .08);
                        icon = Icons.logout_rounded;
                        iconColor = Colors.blue;
                      } else if (entry.key == 'totaltime') {
                        backgroundColor = kColorsPrimary.withValues(alpha: .08);
                      } else if (entry.key == 'deductiontime') {
                        backgroundColor = Colors.red.withValues(alpha: .08);
                      } else if (entry.key == 'holiday') {
                        backgroundColor = kColorsOrange.withValues(alpha: .08);
                        icon = Icons.celebration_rounded;
                        iconColor = kColorsOrange;
                      } else if (entry.key == 'vacation') {
                        backgroundColor = kAccent2Color.withValues(alpha: .08);
                        icon = Icons.beach_access_rounded;
                        iconColor = kAccent2Color;
                      }

                      return SizedBox(
                        width: tileWidth,
                        child: _FieldTile(
                          label: record.labelForKey(entry.key).tr,
                          value: entry.value,
                          backgroundColor: backgroundColor,
                          icon: icon,
                          iconColor: iconColor,
                        ),
                      );
                    },
                  ).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({
    required this.label,
    required this.value,
    this.backgroundColor,
    this.icon,
    this.iconColor,
  });

  final String label;
  final String value;
  final Color? backgroundColor;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: backgroundColor ?? kColorsBackground,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: iconColor?.withValues(alpha: .2) ??
              kColorsPrimary.withValues(alpha: .10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14.r, color: iconColor),
                SizedBox(width: 6.w),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kColorsBlackLight,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          _FlaggedValue(value: value),
        ],
      ),
    );
  }
}

class _FlaggedValue extends StatelessWidget {
  const _FlaggedValue({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.trim() == '1') {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Icon(
          Icons.check_circle_rounded,
          color: kColorsSuccess,
          size: 22.r,
        ),
      );
    }

    return Text(
      value,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: kColorsBlack,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
    );
  }
}
