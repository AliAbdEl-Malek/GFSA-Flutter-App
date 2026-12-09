// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';
import 'package:logix_app/widget/appbar.dart';
import 'package:logix_app/widget/gfsa_chrome.dart';

class GfsaVacationViewScreen extends StatefulWidget {
  const GfsaVacationViewScreen({super.key});

  @override
  State<GfsaVacationViewScreen> createState() => _GfsaVacationViewScreenState();
}

class _GfsaVacationViewScreenState extends State<GfsaVacationViewScreen> {
  final GfsaApiClient _client = GfsaApiClient();
  late Future<Map<String, dynamic>> _future;
  int? _vacationId;

  @override
  void initState() {
    super.initState();
    _resolveArguments();
    _future = _load();
  }

  void _resolveArguments() {
    final args = Get.arguments;
    if (args is int) {
      _vacationId = args;
      return;
    }
    if (args is String) {
      _vacationId = int.tryParse(args);
      return;
    }
    if (args is Map) {
      final map = Map<String, dynamic>.from(args);
      final value = map['vacationId'] ?? map['VacationId'] ?? map['id'];
      _vacationId = value is num ? value.toInt() : int.tryParse('$value');
    }
  }

  Future<Map<String, dynamic>> _load() async {
    final vacationId = _vacationId;
    if (vacationId == null || vacationId <= 0) {
      throw StateError('Missing vacation id');
    }

    final response = await _client.getJson(
      '/api/services/app/HRVacations/GetEmployeeVacationById',
      query: {'VacationId': '$vacationId'},
    );
    return _unwrapResult(response);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Map<String, dynamic> _unwrapResult(Map<String, dynamic>? response) {
    if (response == null) {
      return <String, dynamic>{};
    }
    final result = response['result'];
    if (result is Map<String, dynamic>) {
      return result;
    }
    if (result is Map) {
      return Map<String, dynamic>.from(result);
    }
    if (response.isNotEmpty) {
      return response;
    }
    return <String, dynamic>{};
  }

  Map<String, dynamic> _mapValue(
    Map<String, dynamic> data,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = _valueForKey(data, key);
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }
    return <String, dynamic>{};
  }

  String _firstText(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '',
    String? locale,
  }) {
    for (final key in keys) {
      final value = _valueForKey(data, key);
      if (value == null) {
        continue;
      }
      final text = _stringifyValue(value, locale: locale);
      if (text.trim().isNotEmpty) {
        return text;
      }
    }
    return fallback;
  }

  String _formatVacationDate(dynamic value, {String? locale}) {
    final text = _stringifyValue(value, locale: locale);
    if (text.isEmpty) {
      return '';
    }

    final normalized = text.split(' ').first.trim();
    final dateTime = DateTime.tryParse(normalized.replaceAll('/', '-'));
    if (dateTime != null) {
      final year = dateTime.year.toString();
      final month = dateTime.month.toString().padLeft(2, '0');
      final day = dateTime.day.toString().padLeft(2, '0');
      return '$year/$month/$day';
    }

    final slashParts = normalized.split('/');
    if (slashParts.length == 3) {
      final month = slashParts[0].padLeft(2, '0');
      final day = slashParts[1].padLeft(2, '0');
      final year = slashParts[2];
      return '$year/$month/$day';
    }

    final dashParts = normalized.split('-');
    if (dashParts.length == 3) {
      final year = dashParts[0];
      final month = dashParts[1].padLeft(2, '0');
      final day = dashParts[2].padLeft(2, '0');
      return '$year/$month/$day';
    }

    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kColorsDeepBackground,
      appBar: CusAppBar(context, 'Vacation details'.tr),
      body: SafeArea(
        child: GfsaBackground(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: FutureBuilder<Map<String, dynamic>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: gfsaPagePadding(),
                    children: [
                      GfsaStatusPanel(
                        icon: Icons.event_busy_rounded,
                        title: 'Vacation details'.tr,
                        message: snapshot.error.toString(),
                        onRetry: _refresh,
                      ),
                    ],
                  );
                }

                final data = snapshot.data ?? <String, dynamic>{};
                final locale = Get.locale?.languageCode;
                final vacation = _mapValue(data, const ['hrVacation']);
                final employeeName = _firstText(
                  data,
                  const ['emp_name', 'name', 'VacationEmployeeName'],
                  fallback: '--',
                  locale: locale,
                );
                final requestId = _firstText(
                  data,
                  const ['id', 'VacationId'],
                  fallback: '--',
                  locale: locale,
                );
                final yearId = _firstText(
                  vacation,
                  const ['year_Id', 'yearId'],
                  fallback: '--',
                  locale: locale,
                );
                final periodName = _firstText(
                  data,
                  const ['periodName'],
                  fallback: '--',
                  locale: locale,
                );
                final vacationType = _firstText(
                  data,
                  const ['vacationTypeName'],
                  fallback: '--',
                  locale: locale,
                );
                final status = _firstText(
                  data,
                  const ['statusName', 'StatusName'],
                  fallback: '--',
                  locale: locale,
                );
                final startDate = _formatVacationDate(
                  _valueForKey(vacation, 'start_dt_str') ??
                      _valueForKey(vacation, 'start_dt') ??
                      _valueForKey(data, 'start_dt_str') ??
                      _valueForKey(data, 'start_dt'),
                  locale: locale,
                );
                final endDate = _formatVacationDate(
                  _valueForKey(vacation, 'end_dt_str') ??
                      _valueForKey(vacation, 'end_dt') ??
                      _valueForKey(data, 'end_dt_str') ??
                      _valueForKey(data, 'end_dt'),
                  locale: locale,
                );
                final days = _firstText(
                  vacation,
                  const ['vacation_period', 'vacationPeriod'],
                  fallback: '--',
                  locale: locale,
                );
                final reason = _firstText(
                  vacation,
                  const ['notes', 'reason', 'Notes'],
                  fallback: '--',
                  locale: locale,
                );

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: gfsaPagePadding(),
                  children: [
                    GfsaSurface(
                      radius: 24.r,
                      padding: EdgeInsets.all(16.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Vacation request description'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          SizedBox(height: 12.h),
                          _VacationSummaryGrid(
                            items: [
                              _VacationSummaryItem(
                                label: 'Request number'.tr,
                                value: requestId,
                              ),
                              _VacationSummaryItem(
                                label: 'Year ID'.tr,
                                value: yearId,
                              ),
                              _VacationSummaryItem(
                                label: 'Period name'.tr,
                                value: periodName,
                              ),
                              _VacationSummaryItem(
                                label: 'Vacation type'.tr,
                                value: vacationType,
                              ),
                              _VacationSummaryItem(
                                label: 'Status'.tr,
                                value: status,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),
                    GfsaSurface(
                      radius: 22.r,
                      padding: EdgeInsets.all(14.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Vacation request line'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          SizedBox(height: 12.h),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Table(
                              border: TableBorder.all(
                                color: kGfsaBorder,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              defaultColumnWidth: FixedColumnWidth(150.w),
                              children: [
                                _vacationTableRow(
                                  backgroundColor:
                                      kColorsPrimary.withValues(alpha: .08),
                                  textColor: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color ??
                                      kColorsDeepPrimary,
                                  cells: [
                                    'Employee'.tr,
                                    'Start date'.tr,
                                    'End date'.tr,
                                    'Days'.tr,
                                    'Request reason'.tr,
                                  ],
                                  isHeader: true,
                                ),
                                _vacationTableRow(
                                  backgroundColor: Colors.transparent,
                                  textColor: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color ??
                                      kColorsDeepPrimary,
                                  cells: [
                                    employeeName,
                                    startDate,
                                    endDate,
                                    days,
                                    reason,
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<_VacationField> _priorityFields(
    Map<String, dynamic> data, {
    String? locale,
  }) {
    final keys = const [
      'VacationId',
      'vacationId',
      'VacationEmployeeName',
      'EmployeeName',
      'VacationTypeName',
      'VacationTypeID',
      'VacationTypeId',
      'StatusName',
      'Status',
      'CreationDate',
      'startDate',
      'StartDate',
      'vacationStartDate',
      'endDate',
      'EndDate',
      'vacationEndDate',
      'VacationDays',
      'Balance',
      'vacationBalance',
      'Reason',
      'Note',
      'Notes',
      'BranchName',
      'OrganizationUnitName',
      'EmployeeNumber',
      'EmployeeId',
      'MobileNo',
      'NationalId',
    ];

    final fields = <_VacationField>[];
    for (final key in keys) {
      final value = _valueForKey(data, key);
      if (value == null) {
        continue;
      }
      final text = _stringifyValue(value, locale: locale);
      if (text.trim().isEmpty) {
        continue;
      }
      fields.add(_VacationField(
        label: _labelForKey(key, locale: locale),
        value: text,
      ));
    }
    return fields;
  }

  List<_VacationField> _flattenFields(
    Map<String, dynamic> data, {
    String? locale,
  }) {
    final fields = <_VacationField>[];
    for (final entry in data.entries) {
      if (entry.key == '@category') {
        continue;
      }
      _collectField(
        fields,
        _labelForKey(entry.key, locale: locale),
        entry.value,
        locale: locale,
      );
    }
    return fields;
  }

  void _collectField(
    List<_VacationField> fields,
    String label,
    dynamic value, {
    String? locale,
  }) {
    if (value == null) {
      return;
    }

    if (value is String && value.trim().isEmpty) {
      return;
    }

    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      if (_looksLocalizedMap(map)) {
        final text = localizedGfsaText(map, locale: locale);
        if (text.trim().isNotEmpty) {
          fields.add(_VacationField(label: label, value: text));
        }
        return;
      }
      for (final entry in map.entries) {
        _collectField(
          fields,
          '$label / ${_labelForKey(entry.key, locale: locale)}',
          entry.value,
          locale: locale,
        );
      }
      return;
    }

    if (value is List) {
      if (value.isEmpty) {
        return;
      }

      if (_looksLocalizedList(value)) {
        final text = localizedGfsaText(value, locale: locale);
        if (text.trim().isNotEmpty) {
          fields.add(_VacationField(label: label, value: text));
        }
        return;
      }

      final parts = <String>[];
      for (final item in value) {
        final text = _stringifyValue(item, locale: locale);
        if (text.trim().isNotEmpty) {
          parts.add(text);
        }
      }
      if (parts.isNotEmpty) {
        fields.add(_VacationField(label: label, value: parts.join(' | ')));
      }
      return;
    }

    final text = _stringifyValue(value, locale: locale);
    if (text.trim().isNotEmpty) {
      fields.add(_VacationField(label: label, value: text));
    }
  }

  bool _looksLocalizedMap(Map<String, dynamic> map) {
    const markers = {'ar', 'en', 'name', 'name2', 'title', 'status', 'subject'};
    return map.keys
        .map((key) => key.toString().toLowerCase())
        .any(markers.contains);
  }

  bool _looksLocalizedList(List<dynamic> list) {
    return list.every((item) {
      if (item is! Map) {
        return false;
      }
      final map = Map<String, dynamic>.from(item);
      return _looksLocalizedMap(map);
    });
  }

  dynamic _valueForKey(Map<String, dynamic> data, String key) {
    if (data.containsKey(key)) {
      return data[key];
    }
    final normalizedKey = _normalizeKey(key);
    for (final entry in data.entries) {
      if (_normalizeKey(entry.key) == normalizedKey) {
        return entry.value;
      }
    }
    return null;
  }

  String _textFor(
    Map<String, dynamic> data,
    List<String> keys, {
    required String fallback,
    String? locale,
  }) {
    for (final key in keys) {
      final value = _valueForKey(data, key);
      if (value == null) {
        continue;
      }
      final text = _stringifyValue(value, locale: locale).trim();
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return fallback;
  }

  String _stringifyValue(dynamic value, {String? locale}) {
    final text = localizedGfsaText(value, locale: locale).trim();
    if (text.isEmpty || text.toLowerCase() == 'null') {
      return '';
    }
    final normalized = text.replaceAll('/', '-');
    final parsed = DateTime.tryParse(normalized);
    if (parsed != null && text.contains('-')) {
      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year.toString();
      return '$day/$month/$year';
    }
    return text;
  }

  String _labelForKey(String key, {String? locale}) {
    final normalized = _normalizeKey(key);
    final isArabic = resolveGfsaLocale(locale) == gfsaArabicLocale;

    switch (normalized) {
      case 'vacationid':
        return isArabic ? 'رقم الإجازة' : 'Vacation ID';
      case 'employeeid':
        return isArabic ? 'رقم الموظف' : 'Employee ID';
      case 'employeenumber':
        return isArabic ? 'رقم الموظف' : 'Employee Number';
      case 'vacationemployeename':
      case 'employeename':
      case 'empname':
        return isArabic ? 'اسم الموظف' : 'Employee Name';
      case 'vacationtypename':
      case 'typename':
      case 'vacationtypeid':
        return isArabic ? 'نوع الإجازة' : 'Vacation Type';
      case 'statusname':
      case 'status':
        return isArabic ? 'الحالة' : 'Status';
      case 'creationdate':
        return isArabic ? 'تاريخ الإنشاء' : 'Creation Date';
      case 'startdate':
      case 'vacationstartdate':
        return isArabic ? 'بداية الإجازة' : 'Start Date';
      case 'enddate':
      case 'vacationenddate':
        return isArabic ? 'نهاية الإجازة' : 'End Date';
      case 'vacationdays':
        return isArabic ? 'أيام الإجازة' : 'Vacation Days';
      case 'balance':
      case 'vacationbalance':
        return isArabic ? 'الرصيد' : 'Balance';
      case 'reason':
        return isArabic ? 'السبب' : 'Reason';
      case 'note':
      case 'notes':
        return isArabic ? 'ملاحظات' : 'Notes';
      case 'branchname':
        return isArabic ? 'الفرع' : 'Branch';
      case 'organizationunitname':
        return isArabic ? 'الإدارة' : 'Department';
      case 'mobileno':
        return isArabic ? 'رقم الجوال' : 'Mobile No';
      case 'nationalid':
        return isArabic ? 'رقم الهوية' : 'National ID';
      default:
        return _humanizeKey(key);
    }
  }

  String _humanizeKey(String key) {
    final cleaned = key
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .trim();
    if (cleaned.isEmpty) {
      return key;
    }
    return cleaned
        .split(RegExp(r'\s+'))
        .map((part) =>
            part.isEmpty ? part : part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}

class _VacationHeader extends StatelessWidget {
  const _VacationHeader({
    required this.vacationId,
    required this.title,
    required this.status,
    required this.subtitle,
  });

  final int? vacationId;
  final String title;
  final String status;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GfsaSurface(
      radius: 24.r,
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54.r,
                height: 54.r,
                decoration: BoxDecoration(
                  color: kColorsPrimary.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Icon(
                  Icons.beach_access_rounded,
                  color: kColorsPrimary,
                  size: 30.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodyMedium?.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (subtitle.trim().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              subtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (vacationId != null) ...[
            SizedBox(height: 10.h),
            _SmallBadge(label: 'Vacation ID'.tr, value: '$vacationId'),
          ],
        ],
      ),
    );
  }
}

class _VacationSection extends StatelessWidget {
  const _VacationSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GfsaSurface(
      radius: 22.r,
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 12.h),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: theme.brightness == Brightness.dark
                ? theme.colorScheme.outline.withValues(alpha: .12)
                : kGfsaBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              flex: 5,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: kColorsPrimary.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? theme.colorScheme.outline.withValues(alpha: .12)
              : kGfsaBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySectionHint extends StatelessWidget {
  const _EmptySectionHint({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: theme.brightness == Brightness.dark
              ? theme.colorScheme.outline.withValues(alpha: .12)
              : kGfsaBorder,
        ),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.textTheme.bodyMedium?.color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _VacationField {
  const _VacationField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

String _normalizeKey(String value) {
  return value.replaceAll(RegExp(r'[\s_\-]'), '').toLowerCase();
}

class _VacationSummaryGrid extends StatelessWidget {
  const _VacationSummaryGrid({required this.items});

  final List<_VacationSummaryItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 8.w) / 2;
        return Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: theme.brightness == Brightness.dark
                          ? theme.colorScheme.outline.withValues(alpha: .12)
                          : kGfsaBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 7.h),
                      Text(
                        item.value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _VacationSummaryItem {
  const _VacationSummaryItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

TableRow _vacationTableRow({
  required List<String> cells,
  required Color backgroundColor,
  required Color textColor,
  bool isHeader = false,
}) {
  return TableRow(
    decoration: BoxDecoration(color: backgroundColor),
    children: [
      for (final cell in cells)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          child: Text(
            cell,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: isHeader
                ? TextStyle(
                    fontWeight: FontWeight.w900,
                    color: textColor,
                    fontSize: 13.sp,
                  )
                : TextStyle(
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    fontSize: 12.5.sp,
                  ),
          ),
        ),
    ],
  );
}
