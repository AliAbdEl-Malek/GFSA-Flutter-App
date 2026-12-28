import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Constants.dart';
import '../../controller/gfsa_monthly_attendance_controller.dart';
import '../../model/gfsa_monthly_attendance.dart';
import '../../widget/appbar.dart';
import '../../widget/gfsa_bottom_nav_bar.dart';
import '../../widget/gfsa_chrome.dart';
import 'package:table_calendar/table_calendar.dart';

class GfsaCalendarScreen extends StatefulWidget {
  const GfsaCalendarScreen({super.key});

  @override
  State<GfsaCalendarScreen> createState() => _GfsaCalendarScreenState();
}

class _GfsaCalendarScreenState extends State<GfsaCalendarScreen> {
  final GfsaMonthlyAttendanceController controller =
      Get.put(GfsaMonthlyAttendanceController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDay = DateTime(now.year, now.month, now.day);
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(
        context,
        'Calendar'.tr,
        show: true,
        leading: const GfsaBackButton(),
      ),
      bottomNavigationBar: GfsaBottomNavBar(
        selectedMenu: GfsaMenuState.calendar,
      ),
      body: SafeArea(
        child: GfsaBackground(
          child: Obx(
            () => RefreshIndicator(
              onRefresh: controller.refreshCurrentRange,
              color: kColorsPrimary,
              backgroundColor: kColorsBackground,
              child: ListView(
                padding: gfsaPagePadding(),
                children: [
                  GfsaFadeSlide(
                    child: _CalendarSummary(
                      recordsCount: controller.records.length,
                      selectedRecordsCount: _recordsForDay(_selectedDay).length,
                      isRefreshing: controller.isLoading.value,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  GfsaFadeSlide(
                    delay: const Duration(milliseconds: 35),
                    child: _CalendarPanel(
                      focusedDay: _focusedDay,
                      selectedDay: _selectedDay,
                      eventLoader: _recordsForDay,
                      onDaySelected: _handleDaySelected,
                      onPageChanged: _handlePageChanged,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  GfsaFadeSlide(
                    delay: const Duration(milliseconds: 70),
                    child: _SelectedDayPanel(
                      selectedDay: _selectedDay,
                      records: _recordsForDay(_selectedDay),
                      isLoading: controller.isLoading.value,
                      errorMessage: controller.errorMessage.value,
                      onRefresh: controller.refreshCurrentRange,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<GfsaMonthlyAttendanceRecord> _recordsForDay(DateTime day) {
    return controller.records.where((record) => record.isForDay(day)).toList();
  }

  void _handleDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay =
          DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
      _focusedDay = DateTime(focusedDay.year, focusedDay.month, focusedDay.day);
    });
  }

  Future<void> _handlePageChanged(DateTime focusedDay) async {
    final monthStart = DateTime(focusedDay.year, focusedDay.month, 1);
    final monthEnd = DateTime(focusedDay.year, focusedDay.month + 1, 0);
    setState(() {
      _focusedDay = monthStart;
      _selectedDay = monthStart;
    });
    await controller
        .setDateRange(DateTimeRange(start: monthStart, end: monthEnd));
  }
}

class _CalendarSummary extends StatelessWidget {
  const _CalendarSummary({
    required this.recordsCount,
    required this.selectedRecordsCount,
    required this.isRefreshing,
  });

  final int recordsCount;
  final int selectedRecordsCount;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.all(16.r),
      radius: 20.r,
      child: Row(
        children: [
          GfsaIconBadge(icon: Icons.calendar_month_rounded, size: 48.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calendar'.tr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsBlack,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '$recordsCount ${'records'.tr} • $selectedRecordsCount ${'selected day records'.tr}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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

class _CalendarPanel extends StatelessWidget {
  const _CalendarPanel({
    required this.focusedDay,
    required this.selectedDay,
    required this.eventLoader,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final List<GfsaMonthlyAttendanceRecord> Function(DateTime day) eventLoader;
  final OnDaySelected onDaySelected;
  final void Function(DateTime focusedDay) onPageChanged;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    // table_calendar animates day-cell decorations with AnimatedContainer, so
    // every cell state must share the same shape (rectangle + borderRadius).
    // Mixing the default BoxShape.circle with a borderRadius makes
    // BoxDecoration.lerp produce an invalid circle-with-borderRadius decoration.
    final cellRadius = BorderRadius.circular(14.r);

    return GfsaSurface(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      radius: 20.r,
      child: TableCalendar<GfsaMonthlyAttendanceRecord>(
        locale: locale,
        firstDay: DateTime(2020),
        lastDay: DateTime.now().add(const Duration(days: 365)),
        focusedDay: focusedDay,
        selectedDayPredicate: (day) => isSameDay(day, selectedDay),
        eventLoader: eventLoader,
        onDaySelected: onDaySelected,
        onPageChanged: onPageChanged,
        startingDayOfWeek: StartingDayOfWeek.sunday,
        availableGestures: AvailableGestures.horizontalSwipe,
        availableCalendarFormats: const {
          CalendarFormat.month: 'Month',
        },
        rowHeight: 54.h,
        daysOfWeekHeight: 34.h,
        headerStyle: HeaderStyle(
          titleCentered: true,
          formatButtonVisible: false,
          leftChevronIcon: Icon(
            Icons.chevron_left_rounded,
            color: kColorsPrimary,
            size: 28.r,
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right_rounded,
            color: kColorsPrimary,
            size: 28.r,
          ),
          titleTextFormatter: (date, locale) =>
              DateFormat('MMMM y', locale).format(date),
          titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                  ) ??
              const TextStyle(),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsBlackLight,
                    fontWeight: FontWeight.w800,
                  ) ??
              const TextStyle(),
          weekendStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorsOrange,
                    fontWeight: FontWeight.w800,
                  ) ??
              const TextStyle(),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          markerDecoration: const BoxDecoration(
            color: kGfsaGold,
            shape: BoxShape.circle,
          ),
          defaultDecoration: BoxDecoration(borderRadius: cellRadius),
          weekendDecoration: BoxDecoration(borderRadius: cellRadius),
          disabledDecoration: BoxDecoration(borderRadius: cellRadius),
          outsideDecoration: BoxDecoration(borderRadius: cellRadius),
          withinRangeDecoration: BoxDecoration(borderRadius: cellRadius),
          rangeStartDecoration: BoxDecoration(borderRadius: cellRadius),
          rangeEndDecoration: BoxDecoration(borderRadius: cellRadius),
          holidayDecoration: BoxDecoration(
            border: Border.fromBorderSide(
              BorderSide(color: kColorsPrimary.withValues(alpha: .35)),
            ),
            borderRadius: cellRadius,
          ),
          todayDecoration: BoxDecoration(
            color: kColorsPrimaryLight,
            shape: BoxShape.rectangle,
            borderRadius: cellRadius,
          ),
          todayTextStyle: const TextStyle(
            color: kColorsDeepPrimary,
            fontWeight: FontWeight.w900,
          ),
          selectedDecoration: BoxDecoration(
            color: kColorsPrimary,
            shape: BoxShape.rectangle,
            borderRadius: cellRadius,
          ),
          selectedTextStyle: const TextStyle(
            color: kColorsBackground,
            fontWeight: FontWeight.w900,
          ),
          defaultTextStyle: const TextStyle(
            color: kColorsBlack,
            fontWeight: FontWeight.w700,
          ),
          weekendTextStyle: const TextStyle(
            color: kColorsOrange,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SelectedDayPanel extends StatelessWidget {
  const _SelectedDayPanel({
    required this.selectedDay,
    required this.records,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
  });

  final DateTime selectedDay;
  final List<GfsaMonthlyAttendanceRecord> records;
  final bool isLoading;
  final String errorMessage;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final dateLabel = DateFormat('EEEE, d MMMM y', locale).format(selectedDay);

    if (errorMessage.isNotEmpty && records.isEmpty) {
      return GfsaStatusPanel(
        icon: Icons.error_outline,
        title: 'Unable to load attendance'.tr,
        message: errorMessage,
        onRetry: onRefresh,
      );
    }

    if (records.isEmpty) {
      return GfsaSurface(
        padding: EdgeInsets.all(18.r),
        radius: 20.r,
        child: Column(
          children: [
            GfsaIconBadge(
              icon: isLoading
                  ? Icons.hourglass_empty_rounded
                  : Icons.event_busy_outlined,
              size: 54.r,
            ),
            SizedBox(height: 12.h),
            Text(
              dateLabel,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            SizedBox(height: 8.h),
            Text(
              isLoading
                  ? 'Loading attendance'.tr
                  : 'No attendance records for selected day'.tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kColorsBlackLight,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      );
    }

    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 20.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GfsaIconBadge(icon: Icons.event_available_rounded, size: 42.r),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  dateLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kColorsDeepPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          for (final record in records)
            _AttendanceRecordPreview(record: record),
        ],
      ),
    );
  }
}

class _AttendanceRecordPreview extends StatelessWidget {
  const _AttendanceRecordPreview({required this.record});

  final GfsaMonthlyAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final entries = record.displayEntries.take(4).toList();
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: kColorsPrimaryLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: kColorsPrimary.withValues(alpha: .12)),
      ),
      child: Column(
        children: [
          for (final entry in entries)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      record.labelForKey(entry.key).tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kColorsBlackLight,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 3,
                    child: _FlaggedValue(value: entry.value),
                  ),
                ],
              ),
            ),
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
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: kColorsBlack,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}
