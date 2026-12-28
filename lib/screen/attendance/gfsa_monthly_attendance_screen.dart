import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import '../../Constants.dart';
import '../../controller/gfsa_monthly_attendance_controller.dart';
import '../../controller/profile_controller.dart';
import '../../model/gfsa_locale_utils.dart';
import '../../model/gfsa_monthly_attendance.dart';
import '../../widget/appbar.dart';
import '../../widget/gfsa_bottom_nav_bar.dart';
import '../../widget/gfsa_chrome.dart';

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
        'Monthly attendance'.tr,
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

    final employeeNo = _resolveEmployeeNo();
    final employeeName =
        _resolveEmployeeName(Localizations.localeOf(context).languageCode);

    // Page order: filter on top, day records in the middle (table or cards),
    // summary always at the bottom.
    final children = <Widget>[
      GfsaFadeSlide(
        child: _MonthYearFilter(
          month: controller.selectedMonth,
          onApply: controller.setMonth,
        ),
      ),
      SizedBox(height: 10.h),
      GfsaFadeSlide(
        delay: const Duration(milliseconds: 35),
        child: _ViewToolbar(
          count: visibleRecords.length,
          asTable: controller.viewAsTable.value,
          onToggle: controller.toggleView,
          isRefreshing: controller.isLoading.value,
        ),
      ),
      SizedBox(height: 10.h),
    ];

    if (controller.viewAsTable.value) {
      children.add(
        GfsaFadeSlide(
          delay: const Duration(milliseconds: 55),
          child: _AttendanceTable(records: visibleRecords),
        ),
      );
    } else {
      for (var i = 0; i < visibleRecords.length; i++) {
        children.add(
          GfsaFadeSlide(
            delay: Duration(milliseconds: (i * 35).clamp(0, 220)),
            child: _AttendanceCard(record: visibleRecords[i]),
          ),
        );
        children.add(SizedBox(height: 10.h));
      }
    }

    children.add(
      GfsaFadeSlide(
        delay: const Duration(milliseconds: 55),
        child: _EmployeesTableCard(
          employeeNo: employeeNo,
          employeeName: employeeName,
          totals: controller.totals,
          dayCount: visibleRecords.length,
        ),
      ),
    );

    return ListView(
      padding: EdgeInsets.all(12.r),
      children: children,
    );
  }

  String _resolveEmployeeNo() {
    final profile = Get.find<ProfileController>().profile.value;
    return resolveGfsaMonthlyAttendanceUserName(
      profileEmpCode: profile.empCode,
      loginUserName: stg.read(usernameStg)?.toString(),
    );
  }

  String _resolveEmployeeName(String locale) {
    final profile = Get.find<ProfileController>().profile.value;
    final arabic = isGfsaArabicLocale(locale);
    final candidates = arabic
        ? [profile.arabicName, profile.englishName]
        : [profile.englishName, profile.arabicName];

    for (final name in candidates) {
      final text = name?.trim() ?? '';
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return '—';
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
          child: _MonthYearFilter(
            month: controller.selectedMonth,
            onApply: controller.setMonth,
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
}

class _ViewToolbar extends StatelessWidget {
  const _ViewToolbar({
    required this.count,
    required this.asTable,
    required this.onToggle,
    required this.isRefreshing,
  });

  final int count;
  final bool asTable;
  final VoidCallback onToggle;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    return GfsaSurface(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      radius: 16.r,
      child: Row(
        children: [
          Icon(Icons.event_note_rounded, size: 20.r, color: kColorsPrimary),
          SizedBox(width: 8.w),
          Text(
            '$count ${'records'.tr}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kColorsBlack,
                  fontWeight: FontWeight.w700,
                ),
          ),
          if (isRefreshing) ...[
            SizedBox(width: 8.w),
            SizedBox(
              width: 14.r,
              height: 14.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
          const Spacer(),
          _ViewChip(
            label: 'Table'.tr,
            icon: Icons.table_rows_rounded,
            selected: asTable,
            onTap: asTable ? null : onToggle,
          ),
          SizedBox(width: 6.w),
          _ViewChip(
            label: 'Cards'.tr,
            icon: Icons.grid_view_rounded,
            selected: !asTable,
            onTap: asTable ? onToggle : null,
          ),
        ],
      ),
    );
  }
}

class _ViewChip extends StatelessWidget {
  const _ViewChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: selected ? kColorsPrimary : kColorsBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? kColorsPrimary
                : kColorsPrimary.withValues(alpha: .2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14.r,
              color: selected ? kColorsBackground : kColorsBlackLight,
            ),
            SizedBox(width: 5.w),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: selected ? kColorsBackground : kColorsBlackLight,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceTable extends StatelessWidget {
  const _AttendanceTable({required this.records});

  final List<GfsaMonthlyAttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    // Columns come straight from the returned payload: every field the API
    // sent is present (even when its value is empty) and values are shown
    // exactly as returned — only labels are translated.
    final rows = records
        .map((record) => Map<String, String>.fromEntries(record.displayEntries))
        .toList();

    final columnKeys = <String>[];
    for (final row in rows) {
      for (final key in row.keys) {
        if (!columnKeys.contains(key)) {
          columnKeys.add(key);
        }
      }
    }

    final labelOf = records.first.labelForKey;

    return GfsaSurface(
      padding: EdgeInsets.symmetric(vertical: 6.r),
      radius: 18.r,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll(kColorsPrimaryLight),
          columnSpacing: 18.w,
          horizontalMargin: 14.w,
          columns: [
            DataColumn(label: Text('Date'.tr)),
            for (final key in columnKeys)
              DataColumn(label: Text(labelOf(key).tr)),
          ],
          rows: [
            for (var i = 0; i < records.length; i++)
              DataRow(
                cells: [
                  DataCell(Text(
                    records[i].dateLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  )),
                  for (final key in columnKeys)
                    DataCell(_tableCell(rows[i][key] ?? '')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Flagged values (holiday 1, vacation 1, ...) render as a check mark,
  // exactly like the card view; everything else is shown as returned.
  Widget _tableCell(String value) {
    if (value.trim() == '1') {
      return Icon(
        Icons.check_circle_rounded,
        color: kColorsSuccess,
        size: 18.r,
      );
    }
    return Text(value);
  }
}

class _MonthYearFilter extends StatefulWidget {
  const _MonthYearFilter({
    required this.month,
    required this.onApply,
  });

  final DateTime month;
  final Future<void> Function(DateTime month) onApply;

  @override
  State<_MonthYearFilter> createState() => _MonthYearFilterState();
}

class _MonthYearFilterState extends State<_MonthYearFilter> {
  late int _selectedMonth = widget.month.month;
  late int _selectedYear = widget.month.year;
  bool _searching = false;

  Future<void> _apply() async {
    if (_searching) return;
    setState(() => _searching = true);
    try {
      await widget.onApply(DateTime(_selectedYear, _selectedMonth));
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final currentYear = DateTime.now().year;
    final years = [
      for (var y = currentYear - 1; y <= currentYear + 1; y++) y
    ];

    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: kColorsPrimaryLight,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.filter_alt_rounded,
                  color: kColorsPrimary,
                  size: 18.r,
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                'Filter by month'.tr,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: kColorsBlack,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _DropdownTile<int>(
                  label: 'Month'.tr,
                  value: _selectedMonth,
                  items: [
                    for (var m = 1; m <= 12; m++)
                      DropdownMenuItem(
                        value: m,
                        child: Text(
                          DateFormat('MMMM', locale).format(DateTime(2000, m)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedMonth = value ?? _selectedMonth),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _DropdownTile<int>(
                  label: 'Year'.tr,
                  value: _selectedYear,
                  items: years
                      .map((y) => DropdownMenuItem(
                            value: y,
                            child: Text('$y'),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedYear = value ?? _selectedYear),
                ),
              ),
              SizedBox(width: 10.w),
              InkWell(
                borderRadius: BorderRadius.circular(14.r),
                onTap: _searching ? null : _apply,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    color: kColorsPrimary,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: _searching
                      ? SizedBox(
                          width: 18.r,
                          height: 18.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: kColorsBackground,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 18.r,
                              color: kColorsBackground,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Search'.tr,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: kColorsBackground,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DropdownTile<T> extends StatelessWidget {
  const _DropdownTile({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: kColorsBlackLight,
                fontWeight: FontWeight.w700,
              ),
        ),
        SizedBox(height: 4.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: kColorsBackground,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: kColorsPrimary.withValues(alpha: .18)),
          ),
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            items: items,
            onChanged: onChanged,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kColorsBlack,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}

class _EmployeeMetric {
  const _EmployeeMetric(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

class _EmployeesTableCard extends StatelessWidget {
  const _EmployeesTableCard({
    required this.employeeNo,
    required this.employeeName,
    required this.totals,
    required this.dayCount,
  });

  final String employeeNo;
  final String employeeName;
  final GfsaMonthlyAttendanceTotals totals;
  final int dayCount;

  @override
  Widget build(BuildContext context) {
    final metrics = <_EmployeeMetric>[
      _EmployeeMetric('Present'.tr, totals.presentDays, kColorsSuccess),
      _EmployeeMetric('Late'.tr, totals.lateDays, kColorsOrange),
      _EmployeeMetric('Absent'.tr, totals.absentDays, kColorsDanger),
      _EmployeeMetric('Leave'.tr, totals.vacationDays, kAccent2Color),
    ];

    return GfsaSurface(
      padding: EdgeInsets.all(14.r),
      radius: 18.r,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 560;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // GfsaIconBadge(icon: Icons.groups_rounded, size: 42.r),
                  // SizedBox(width: 10.w),
                  // Expanded(
                  //   child: Text(
                  //     'Attendance Employees'.tr,
                  //     style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  //           color: kColorsBlack,
                  //           fontWeight: FontWeight.w800,
                  //         ),
                  //   ),
                  // ),
                  Text(
                    '$dayCount ${'records'.tr}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: kColorsBlackLight,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              if (wide)
                Column(
                  children: [
                    Row(
                      children: [
                        _HeaderCell(
                          label: 'Employee No'.tr,
                          flex: 1,
                        ),
                        _HeaderCell(
                          label: 'Employee Name'.tr,
                          flex: 2,
                        ),
                        for (final metric in metrics)
                          _HeaderCell(
                            label: metric.label,
                            flex: 1,
                            align: TextAlign.center,
                          ),
                      ],
                    ),
                    const Divider(height: 1),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        _ValueCell(value: employeeNo, flex: 1),
                        _ValueCell(value: employeeName, flex: 2),
                        for (final metric in metrics)
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${metric.value}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: metric.color,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ],
                )
              else ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: kColorsPrimaryLight,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: kColorsPrimary.withValues(alpha: .16),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_rounded,
                        size: 20.r,
                        color: kColorsPrimary,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employeeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: kColorsDeepPrimary,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              '${'Employee No'.tr}: $employeeNo',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: kColorsBlackLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: [
                    for (final metric in metrics)
                      SizedBox(
                        width: (constraints.maxWidth - 10.w) / 2,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: metric.color.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: metric.color.withValues(alpha: .2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                metric.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: kColorsBlackLight,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${metric.value}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: metric.color,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.label,
    required this.flex,
    this.align = TextAlign.start,
  });

  final String label;
  final int flex;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kColorsBlackLight,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _ValueCell extends StatelessWidget {
  const _ValueCell({required this.value, required this.flex});

  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kColorsBlack,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.record});

  final GfsaMonthlyAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final entries = record.displayEntries;

    final isToday = record.isForDay(DateTime.now());
    // Gregorian date exactly as returned by the API, date only (no time).
    final dateLabel = record.dateLabel;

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
                if (record.isHoliday || record.isVacation) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: record.isHoliday ? kColorsOrange : kAccent2Color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      (record.isHoliday ? 'Holiday' : 'Vacation').tr,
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
