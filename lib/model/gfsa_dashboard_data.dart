import 'package:logix_app/model/gfsa_locale_utils.dart';

class GfsaDashboardData {
  const GfsaDashboardData({
    required this.totalTravelDaysBal,
    required this.sections,
    required this.counters,
  });

  final String totalTravelDaysBal;
  final List<GfsaDashboardSection> sections;
  final List<GfsaDashboardCounter> counters;

  bool get hasContent => sections.isNotEmpty || counters.isNotEmpty;

  String? get vacationJoinDate {
    for (final section in sections) {
      if (_normalizeKey(section.key) != 'vacationdata') {
        continue;
      }
      for (final record in section.records) {
        for (final field in record.fields) {
          if (_normalizeKey(field.key) == 'joindt') {
            final value = field.value.trim();
            if (value.isNotEmpty && value.toLowerCase() != 'null') {
              return value;
            }
          }
        }
        for (final entry in record.raw.entries) {
          if (_normalizeKey(entry.key) == 'joindt') {
            final value = localizedGfsaText(entry.value).trim();
            if (value.isNotEmpty && value.toLowerCase() != 'null') {
              return value;
            }
          }
        }
      }
    }
    return null;
  }

  String? get todayEntryTime {
    return _todayAttendanceTimeValue('entrytime');
  }

  String? get todayExitTime {
    return _todayAttendanceTimeValue('exittime');
  }

  bool get hasTodayAttendanceTime =>
      todayEntryTime != null || todayExitTime != null;

  GfsaDashboardAttendanceTime? get todayAttendanceTime {
    final entryTime = todayEntryTime;
    final exitTime = todayExitTime;
    if (entryTime != null) {
      return GfsaDashboardAttendanceTime(
        labelKey: 'Entry time',
        value: entryTime,
      );
    }

    if (exitTime != null) {
      return GfsaDashboardAttendanceTime(
        labelKey: 'Exit time',
        value: exitTime,
      );
    }

    return null;
  }

  String? _todayAttendanceTimeValue(String fieldKey) {
    final normalizedFieldKey = _normalizeKey(fieldKey);
    for (final section in sections) {
      if (_normalizeKey(section.key) != 'attendancedata') {
        continue;
      }
      for (final record in section.records) {
        // Try fields first
        for (final field in record.fields) {
          if (_normalizeKey(field.key) == normalizedFieldKey) {
            final value = field.value.trim();
            if (value.isNotEmpty && value.toLowerCase() != 'null') {
              return value;
            }
          }
        }
        // Then try raw data
        for (final entry in record.raw.entries) {
          if (_normalizeKey(entry.key) == normalizedFieldKey) {
            final value = localizedGfsaText(entry.value).trim();
            if (value.isNotEmpty && value.toLowerCase() != 'null') {
              return value;
            }
          }
        }
      }
    }
    return null;
  }

  GfsaDashboardSection? get basicSection {
    for (final section in sections) {
      if (_normalizeKey(section.key) == 'basicdata') {
        return section;
      }
    }
    return sections.isNotEmpty ? sections.first : null;
  }

  String basicValueForKeys(Iterable<String> keys) {
    final section = basicSection;
    if (section == null || section.records.isEmpty) {
      return '';
    }

    final normalizedKeys = keys.map(_normalizeKey).toSet();
    for (final record in section.records) {
      for (final field in record.fields) {
        if (!normalizedKeys.contains(_normalizeKey(field.key))) {
          continue;
        }
        final value = field.value.trim();
        if (value.isNotEmpty && value.toLowerCase() != 'null') {
          return value;
        }
      }
      for (final entry in record.raw.entries) {
        if (!normalizedKeys.contains(_normalizeKey(entry.key))) {
          continue;
        }
        final value = localizedGfsaText(entry.value).trim();
        if (value.isNotEmpty && value.toLowerCase() != 'null') {
          return value;
        }
      }
    }
    return '';
  }

  List<GfsaDashboardField> get employeeCardFields {
    final section = basicSection;
    if (section == null || section.records.isEmpty) {
      return const [];
    }

    final fields = section.records.first.fields;
    final selected = <GfsaDashboardField>[];
    for (final key in const [
      'employeenumber',
      'nationalid',
      'branchname',
      'department',
      'mobileno',
      'workemail',
    ]) {
      final field = _firstFieldWithKey(fields, key);
      if (field == null) {
        continue;
      }
      if (selected.any((item) => _normalizeKey(item.key) == key)) {
        continue;
      }
      selected.add(field);
    }

    if (selected.isNotEmpty) {
      return selected;
    }

    return fields.take(6).toList(growable: false);
  }

  factory GfsaDashboardData.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    final resolvedLocale = resolveGfsaLocale(locale);

    // Unbox ABP response structure: result -> result -> data
    final topLevel = _asMap(json['result']).isNotEmpty ? _asMap(json['result']) : json;
    final result = _asMap(topLevel['result']).isNotEmpty ? _asMap(topLevel['result']) : topLevel;

    final normalizedHandledKeys =
        _handledKeys.map((k) => _normalizeKey(k)).toSet();

    Object? findData(String key) {
      if (result.containsKey(key)) return result[key];
      final normalizedTarget = _normalizeKey(key);
      for (final entry in result.entries) {
        if (_normalizeKey(entry.key.toString()) == normalizedTarget) {
          return entry.value;
        }
      }
      // Deep search if not found at top level
      for (final value in result.values) {
        if (value is Map) {
          final map = _asMap(value);
          if (map.containsKey(key)) return map[key];
          for (final entry in map.entries) {
            if (_normalizeKey(entry.key.toString()) == normalizedTarget) {
              return entry.value;
            }
          }
        }
      }
      return null;
    }

    final sections = <GfsaDashboardSection>[];
    final totalTravelDaysBal =
        _displayValue(findData('totalTravelDaysBal'), resolvedLocale);
    final vacationJoinDate =
        _preferredJoinDateValue(findData('vacationData'), resolvedLocale);

    void addSection(String key, {String? joinDateOverride}) {
      final normalizedKey = _normalizeKey(key);
      if (sections.any((s) => _normalizeKey(s.key) == normalizedKey)) {
        return; // Prevent duplicates
      }

      final data = findData(key);
      if (data == null) return;

      if (data is Map) {
        _addMapSection(
          sections,
          data,
          key: key,
          locale: resolvedLocale,
          joinDateOverride: joinDateOverride,
        );
      } else if (data is List) {
        _addListSection(
          sections,
          data,
          key: key,
          locale: resolvedLocale,
          joinDateOverride: joinDateOverride,
        );
      }
    }

    // Add well-known sections first in preferred order
    addSection('basicData', joinDateOverride: vacationJoinDate);
    addSection('vacationData');
    addSection('attendanceData');
    addSection('travelData');

    // Add any other sections dynamically found in the result
    for (final entry in result.entries) {
      final key = entry.key.toString();
      final normalizedKey = _normalizeKey(key);

      if (normalizedHandledKeys.contains(normalizedKey)) {
        continue;
      }
      if (_isCounterKey(key)) {
        continue;
      }

      final value = entry.value;
      if (value is Map || value is List) {
        addSection(key);
      }
    }

    final counters = <GfsaDashboardCounter>[];
    for (final key in _counterKeys) {
      final value = result[key] ?? findData(key);
      if (value == null) continue;

      final text = _displayValue(value, resolvedLocale);
      if (text.trim().isEmpty) continue;

      counters.add(GfsaDashboardCounter(
        label: _counterLabel(key, resolvedLocale),
        value: text,
      ));
    }

    if (sections.isEmpty && counters.isEmpty && totalTravelDaysBal.isEmpty) {
      return const GfsaDashboardData(
        totalTravelDaysBal: '',
        sections: [],
        counters: [],
      );
    }

    return GfsaDashboardData(
      totalTravelDaysBal: totalTravelDaysBal,
      sections: sections,
      counters: counters,
    );
  }
}

class GfsaDashboardSection {
  const GfsaDashboardSection({
    required this.key,
    required this.title,
    required this.records,
    this.subtitle,
  });

  final String key;
  final String title;
  final String? subtitle;
  final List<GfsaDashboardRecord> records;
}

class GfsaDashboardRecord {
  const GfsaDashboardRecord({
    required this.fields,
    this.title,
    this.raw = const <String, dynamic>{},
  });

  final String? title;
  final List<GfsaDashboardField> fields;
  final Map<String, dynamic> raw;
}

class GfsaDashboardField {
  const GfsaDashboardField({
    required this.key,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String key;
  final String label;
  final String value;
  final bool highlight;
}

class GfsaDashboardCounter {
  const GfsaDashboardCounter({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class GfsaDashboardAttendanceTime {
  const GfsaDashboardAttendanceTime({
    required this.labelKey,
    required this.value,
  });

  final String labelKey;
  final String value;
}

const List<String> _handledKeys = [
  'totalTravelDaysBal',
  'basicData',
  'vacationData',
  'attendanceData',
  'travelData',
];

const List<String> _counterKeys = [
  'vacationStatusCount',
  'overtimeStatusCount',
  'travelStatusCount',
  'exemptionStatusCount',
  'delegationStatusCount',
  'deductionQararStatusCount',
  'ticketStatusCount',
  'resignationStatusCount',
  'jobOfferStatusCount',
  'salaryCertificateStatusCount',
];

void _addListSection(
  List<GfsaDashboardSection> sections,
  Object? value, {
  required String key,
  required String locale,
  String? joinDateOverride,
}) {
  if (value is! List || value.isEmpty) {
    return;
  }

  final records = value
      .whereType<Map>()
      .map(
        (item) => _recordFromMap(
          Map<String, dynamic>.from(item),
          locale: locale,
          sectionKey: key,
          joinDateOverride: joinDateOverride,
        ),
      )
      .where((record) => record.fields.isNotEmpty)
      .toList();

  if (records.isEmpty) {
    return;
  }

  sections.add(
    GfsaDashboardSection(
      key: key,
      title: _sectionTitle(key, locale),
      subtitle: _sectionSubtitle(key, records.length, locale),
      records: records,
    ),
  );
}

void _addMapSection(
  List<GfsaDashboardSection> sections,
  Object? value, {
  required String key,
  required String locale,
  String? joinDateOverride,
}) {
  final map = _asMap(value);
  if (map.isEmpty) {
    return;
  }

  final record = _recordFromMap(
    map,
    locale: locale,
    sectionKey: key,
    joinDateOverride: joinDateOverride,
  );
  if (record.fields.isEmpty) {
    return;
  }

  sections.add(
    GfsaDashboardSection(
      key: key,
      title: _sectionTitle(key, locale),
      subtitle: _sectionSubtitle(key, 1, locale),
      records: [record],
    ),
  );
}

GfsaDashboardRecord _recordFromMap(
  Map<String, dynamic> map, {
  required String locale,
  required String sectionKey,
  String? joinDateOverride,
}) {
  final fields = <GfsaDashboardField>[];
  for (final entry in map.entries) {
    final key = entry.key.toString();
    final value = entry.value;
    if (value == null) {
      continue;
    }
    if (_isHiddenDashboardField(key)) {
      continue;
    }
    var text = _displayFieldValue(key, value, locale);
    if (_normalizeKey(sectionKey) == 'basicdata' &&
        _normalizeKey(key) == 'joindate' &&
        (joinDateOverride?.trim().isNotEmpty ?? false)) {
      text = _displayDate(joinDateOverride, locale);
    }
    if (text.trim().isEmpty) {
      continue;
    }
    fields.add(
      GfsaDashboardField(
        key: key,
        label: _fieldLabel(key, locale: locale, sectionKey: sectionKey),
        value: text,
        highlight: _highlightField(key),
      ),
    );
  }

  return GfsaDashboardRecord(
    title: _recordTitle(map, locale: locale, sectionKey: sectionKey),
    fields: fields,
    raw: Map<String, dynamic>.unmodifiable(map),
  );
}

String? _preferredJoinDateValue(Object? value, String locale) {
  final map = _asMap(value);
  if (map.isEmpty) {
    return null;
  }

  for (final key in const ['join_dt', 'joindt', 'joinDate']) {
    final text = _displayDate(map[key], locale);
    if (text.trim().isNotEmpty) {
      return text;
    }
  }
  return null;
}

String _recordTitle(
  Map<String, dynamic> map, {
  required String locale,
  required String sectionKey,
}) {
  final titleKeys = switch (sectionKey) {
    'basicData' => const ['empName', 'employeeNumber'],
    'attendanceData' => const ['dayName', 'todaysDate', 'employeeNumber'],
    'travelData' => const ['traveltype', 'trDestination', 'startDate'],
    _ => const ['name', 'title', 'subject'],
  };

  final titleParts = <String>[];
  for (final key in titleKeys) {
    final value = map[key];
    final text = _displayFieldValue(key, value, locale);
    if (text.trim().isNotEmpty) {
      titleParts.add(text.trim());
    }
  }

  if (sectionKey == 'attendanceData') {
    final day = _displayFieldValue('dayName', map['dayName'], locale);
    final date = _displayDate(map['todaysDate'], locale);
    final joined =
        [day, date].where((value) => value.trim().isNotEmpty).join(' • ');
    if (joined.isNotEmpty) {
      return joined;
    }
  }

  if (sectionKey == 'travelData') {
    final travelType =
        _displayFieldValue('traveltype', map['traveltype'], locale);
    final destination =
        _displayFieldValue('trDestination', map['trDestination'], locale);
    final range = _travelRange(map, locale);
    final joined = [
      travelType,
      destination,
      range,
    ].where((value) => value.trim().isNotEmpty).join(' • ');
    if (joined.isNotEmpty) {
      return joined;
    }
  }

  if (titleParts.isNotEmpty) {
    return titleParts.join(' • ');
  }
  return '';
}

String _travelRange(Map<String, dynamic> map, String locale) {
  final start = _displayDate(map['startDate'], locale);
  final end = _displayDate(map['endDate'], locale);
  if (start.isEmpty && end.isEmpty) {
    return '';
  }
  if (start.isEmpty) return end;
  if (end.isEmpty) return start;
  return '$start - $end';
}

String _sectionTitle(String key, String locale) {
  final lower = key.toLowerCase();
  if (lower == 'basicdata') {
    return locale == gfsaArabicLocale ? 'البيانات الأساسية' : 'Basic data';
  }
  if (lower == 'vacationdata') {
    return locale == gfsaArabicLocale ? 'الإجازات' : 'Vacation data';
  }
  if (lower == 'attendancedata') {
    return locale == gfsaArabicLocale ? 'الحضور' : 'Attendance data';
  }
  if (lower == 'traveldata') {
    return locale == gfsaArabicLocale ? 'الانتداب' : 'Travel data';
  }
  if (lower == 'historydata') {
    return locale == gfsaArabicLocale ? 'السجل' : 'History data';
  }
  if (lower == 'qualificationdata') {
    return locale == gfsaArabicLocale ? 'المؤهلات' : 'Qualification data';
  }
  if (lower.endsWith('statuscount')) {
    return locale == gfsaArabicLocale ? 'مؤشرات الحالة' : 'Status counts';
  }
  return _fallbackLabel(key);
}

String _sectionSubtitle(String key, int count, String locale) {
  if (locale == gfsaArabicLocale) {
    return '$count سجل';
  }
  return count == 1 ? '1 record' : '$count records';
}

String _fieldLabel(
  String key, {
  required String locale,
  required String sectionKey,
}) {
  final normalized = _normalizeKey(key);

  if (sectionKey == 'basicData') {
    if (normalized == 'branchname') {
      return locale == gfsaArabicLocale ? 'مقر العمل' : 'Work location';
    }

    if (normalized == 'joindate' ||
        normalized == 'joindt' ||
        normalized == 'startdate') {
      return locale == gfsaArabicLocale
          ? 'تاريخ بداية التعين'
          : 'Employment start date';
    }
  }

  final exact = _fieldLabels[normalized];
  if (exact != null) {
    return locale == gfsaArabicLocale ? exact.ar : exact.en;
  }

  if (sectionKey == 'vacationData') {
    final vacationLabel = _vacationLabels[normalized];
    if (vacationLabel != null) {
      return locale == gfsaArabicLocale ? vacationLabel.ar : vacationLabel.en;
    }
  }

  if (sectionKey == 'attendanceData') {
    final attendanceLabel = _attendanceLabels[normalized];
    if (attendanceLabel != null) {
      return locale == gfsaArabicLocale
          ? attendanceLabel.ar
          : attendanceLabel.en;
    }
  }

  if (sectionKey == 'travelData') {
    final travelLabel = _travelLabels[normalized];
    if (travelLabel != null) {
      return locale == gfsaArabicLocale ? travelLabel.ar : travelLabel.en;
    }
  }

  final fallback = _fallbackLabel(key);
  if (locale == gfsaArabicLocale) {
    return _arabicWordFallback(fallback);
  }
  return fallback;
}

String _counterLabel(String key, String locale) {
  final normalized = _normalizeKey(key);
  final label = _counterLabels[normalized];
  if (label != null) {
    return locale == gfsaArabicLocale ? label.ar : label.en;
  }
  return _fallbackLabel(key);
}

bool _highlightField(String key) {
  final normalized = _normalizeKey(key);
  return [
    'employeenumber',
    'empname',
    'nationalid',
    'workemail',
    'jobtitle',
    'bankname',
    'iban',
    'salary',
    'netsalary',
    'annualbalance',
    'remainingshortvacationbalance',
    'usedmedicalvacationdays',
    'trvdestination',
    'trvbalance',
  ].contains(normalized);
}

bool _isHiddenDashboardField(String key) {
  final normalized = _normalizeKey(key);
  return normalized == 'employeeid' ||
      normalized == 'hremployeeid' ||
      normalized == 'userid';
}

String _displayFieldValue(String key, dynamic value, String locale) {
  final normalized = _normalizeKey(key);
  if (_identifierKeys.contains(normalized)) {
    return localizedGfsaText(value, locale: locale).trim();
  }
  final text = _displayValue(value, locale);
  if (normalized == 'dayname') {
    return _weekdayLabel(text, locale);
  }
  if (normalized == 'natcode') {
    if (text == '11') return 'سعودي';
    if (text == '12') return 'مصري';
    if (text == '13') return 'هندي';
  }
  return text;
}

const Set<String> _identifierKeys = {
  'employeeid',
  'employeenumber',
  'employeecode',
  'employeename',
  'empname',
  'nationalid',
  'mobileno',
  'phonenumber',
  'sector',
  'branch',
  'department',
  'nationality',
  'jobtitle',
  'rolename',
  'bankname',
  'traveltype',
  'trdestination',
};

String _displayValue(dynamic value, String locale) {
  if (value == null) {
    return '';
  }
  if (value is bool) {
    return locale == gfsaArabicLocale
        ? (value ? 'نعم' : 'لا')
        : (value ? 'Yes' : 'No');
  }
  if (value is num) {
    return formatGfsaNumber(value);
  }
  if (value is DateTime) {
    return _formatDate(value, locale);
  }

  final text = localizedGfsaText(value, locale: locale).trim();
  if (text.isEmpty) {
    return '';
  }

  // Check if it's a number string first to avoid unwanted date parsing for pure numbers
  if (RegExp(r'^-?\d*\.?\d+$').hasMatch(text)) {
    return formatGfsaNumber(text);
  }

  final parsedDate = DateTime.tryParse(text);
  if (parsedDate != null) {
    return _formatDate(parsedDate, locale);
  }
  return localizedGfsaText(text, locale: locale);
}

String _weekdayLabel(String value, String locale) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) {
    return value;
  }
  const weekdays = {
    'monday': 'الاثنين',
    'tuesday': 'الثلاثاء',
    'wednesday': 'الأربعاء',
    'thursday': 'الخميس',
    'friday': 'الجمعة',
    'saturday': 'السبت',
    'sunday': 'الأحد',
  };
  if (locale == gfsaArabicLocale) {
    return weekdays[normalized] ?? value;
  }
  return value[0].toUpperCase() + value.substring(1);
}

String _displayDate(dynamic value, String locale) {
  final text = _displayValue(value, locale);
  if (text.isEmpty) {
    return '';
  }
  final parsed = DateTime.tryParse(text);
  if (parsed != null) {
    return _formatDate(parsed, locale);
  }
  return text;
}

String _formatDate(DateTime value, String locale) {
  final local = value.toLocal();
  if (local.hour == 0 && local.minute == 0 && local.second == 0) {
    return locale == gfsaArabicLocale
        ? '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}'
        : '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
  return locale == gfsaArabicLocale
      ? '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year} • ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}'
      : '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year} • ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

GfsaDashboardField? _firstFieldWithKey(
  List<GfsaDashboardField> fields,
  String key,
) {
  final normalized = _normalizeKey(key);
  for (final field in fields) {
    if (_normalizeKey(field.key) == normalized) {
      return field;
    }
  }
  return null;
}

String _normalizeKey(String key) {
  return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}

String _fallbackLabel(String key) {
  final spaced = key
      .replaceAll('_', ' ')
      .replaceAllMapped(
        RegExp(r'([a-z0-9])([A-Z])'),
        (match) => '${match[1]} ${match[2]}',
      )
      .trim();
  if (spaced.isEmpty) {
    return key;
  }
  return spaced[0].toUpperCase() + spaced.substring(1);
}

String _arabicWordFallback(String value) {
  const words = {
    'Employee': 'الموظف',
    'Number': 'الرقم',
    'Name': 'الاسم',
    'Balance': 'الرصيد',
    'Days': 'أيام',
    'Date': 'التاريخ',
    'Time': 'الوقت',
    'Status': 'الحالة',
    'Count': 'العدد',
    'Salary': 'الراتب',
    'Travel': 'الانتداب',
    'Vacation': 'الإجازة',
    'Attendance': 'الحضور',
    'Department': 'الإدارة',
    'Branch': 'الفرع',
    'National': 'الوطني',
    'Mobile': 'الجوال',
    'Email': 'البريد الإلكتروني',
    'Iban': 'الآيبان',
    'Bank': 'البنك',
    'Job': 'الوظيفة',
    'Role': 'الدور',
    'Code': 'الرمز',
    'Type': 'النوع',
    'Allowance': 'البدل',
    'Deduction': 'الخصم',
    'Remaining': 'المتبقي',
    'Used': 'المستخدم',
    'Monthly': 'الشهري',
    'Today': 'اليوم',
  };

  final tokens = value.split(' ');
  final mapped = tokens.map((token) => words[token] ?? token).join(' ');
  return mapped.trim();
}

bool _isCounterKey(String key) {
  return _counterKeys.contains(key);
}

class _LocalizedLabel {
  const _LocalizedLabel(this.ar, this.en);

  final String ar;
  final String en;
}

const Map<String, _LocalizedLabel> _fieldLabels = {
  'employeeid': _LocalizedLabel('رقم الموظف', 'Employee ID'),
  'employeenumber': _LocalizedLabel('رقم الموظف', 'Employee number'),
  'employeecode': _LocalizedLabel('رقم الموظف', 'Employee code'),
  'empname': _LocalizedLabel('اسم الموظف', 'Employee name'),
  'employeename': _LocalizedLabel('اسم الموظف', 'Employee name'),
  'branchname': _LocalizedLabel('الفرع', 'Branch'),
  'branch': _LocalizedLabel('الفرع', 'Branch'),
  'department': _LocalizedLabel('الإدارة', 'Department'),
  'mobileno': _LocalizedLabel('رقم الجوال', 'Mobile number'),
  'phonenumber': _LocalizedLabel('رقم الجوال', 'Phone number'),
  'natcode': _LocalizedLabel('رمز الجنسية', 'Nationality code'),
  'nationality': _LocalizedLabel('الجنسية', 'Nationality'),
  'nationalid': _LocalizedLabel('رقم الهوية', 'National ID'),
  'workemail': _LocalizedLabel('البريد الإلكتروني', 'Work email'),
  'sectorname': _LocalizedLabel('القطاع', 'Sector'),
  'sector': _LocalizedLabel('القطاع', 'Sector'),
  'jobtitle': _LocalizedLabel('المسمى الوظيفي', 'Job title'),
  'rank': _LocalizedLabel('المرتبة', 'Rank'),
  'degree': _LocalizedLabel('الدرجة', 'Degree'),
  'bankname': _LocalizedLabel('اسم البنك', 'Bank name'),
  'iban': _LocalizedLabel('الآيبان', 'IBAN'),
  'rolename': _LocalizedLabel('الدور', 'Role'),
  'joindate': _LocalizedLabel('تاريخ المباشرة', 'Join date'),
  'salary': _LocalizedLabel('الراتب الأساسي', 'Salary'),
  'basicsalary': _LocalizedLabel('الراتب الأساسي', 'Basic salary'),
  'transportation': _LocalizedLabel('بدل النقل', 'Transportation'),
  'transportationallowance': _LocalizedLabel('بدل النقل', 'Transportation allowance'),
  'housingallowance': _LocalizedLabel('بدل السكن', 'Housing allowance'),
  'deduction': _LocalizedLabel('الخصم', 'Deduction'),
  'otherallowance': _LocalizedLabel('بدلات أخرى', 'Other allowance'),
  'insuranceallowance': _LocalizedLabel('بدل التأمين', 'Insurance allowance'),
  'totalsalary': _LocalizedLabel('إجمالي الراتب', 'Total salary'),
  'totalallowances': _LocalizedLabel('إجمالي البدلات', 'Total allowances'),
  'totaldeductions': _LocalizedLabel('إجمالي الخصومات', 'Total deductions'),
  'gosirate': _LocalizedLabel('نسبة التأمينات', 'GOSI rate'),
  'netsalary': _LocalizedLabel('صافي الراتب', 'Net salary'),
  'communicationallowance':
      _LocalizedLabel('بدل الاتصال', 'Communication allowance'),
  'addedgosi': _LocalizedLabel('خصم GOSI', 'GOSI deduction'),
  'addedpensiondeduction': _LocalizedLabel('خصم التقاعد', 'Pension deduction'),
  'addedrealestatefunddeduction': _LocalizedLabel(
      'خصم صندوق التنمية العقارية', 'Real estate fund deduction'),
  'addedsaudicreditsavingsbank': _LocalizedLabel(
      'خصم البنك السعودي للتسليف والادخار',
      'Saudi credit savings bank deduction'),
};

const Map<String, _LocalizedLabel> _vacationLabels = {
  'joindt': _LocalizedLabel('تاريخ المباشرة', 'Join date'),
  'annualbalance': _LocalizedLabel('رصيد الإجازة السنوية', 'Annual balance'),
  'casualblance': _LocalizedLabel('رصيد الإجازة العرضية', 'Casual balance'),
  'newbalanceannual':
      _LocalizedLabel('الرصيد السنوي الجديد', 'New annual balance'),
  'prvbalanceannual':
      _LocalizedLabel('الرصيد السنوي السابق', 'Previous annual balance'),
  'onedaybalanceannual':
      _LocalizedLabel('رصيد اليوم الواحد', 'One day annual balance'),
  'remainingshortvacationbalance': _LocalizedLabel(
      'رصيد الإجازة القصيرة المتبقي', 'Remaining short vacation balance'),
  'usedmedicalvacationdays': _LocalizedLabel(
      'أيام الإجازة المرضية المستخدمة', 'Used medical vacation days'),
};

const Map<String, _LocalizedLabel> _attendanceLabels = {
  'employeenumber': _LocalizedLabel('رقم الموظف', 'Employee number'),
  'dayname': _LocalizedLabel('اليوم', 'Day'),
  'todaysdate': _LocalizedLabel('تاريخ اليوم', 'Today date'),
  'entrytime': _LocalizedLabel('وقت الدخول', 'Entry time'),
  'exittime': _LocalizedLabel('وقت الخروج', 'Exit time'),
  'latehoursmonthly':
      _LocalizedLabel('ساعات التأخير الشهرية', 'Late hours monthly'),
  'absentdayscount': _LocalizedLabel('أيام الغياب', 'Absent days'),
};

const Map<String, _LocalizedLabel> _travelLabels = {
  'employeecd': _LocalizedLabel('رقم الموظف', 'Employee code'),
  'traveltype': _LocalizedLabel('نوع الانتداب', 'Travel type'),
  'trdestination': _LocalizedLabel('الوجهة', 'Destination'),
  'period': _LocalizedLabel('المدة', 'Period'),
  'trvallowance': _LocalizedLabel('بدل الانتداب', 'Travel allowance'),
  'trvtrans': _LocalizedLabel('بدل النقل', 'Transportation'),
  'trvticketvalue': _LocalizedLabel('قيمة التذكرة', 'Ticket value'),
  'travelbyoption': _LocalizedLabel('طريقة الانتداب', 'Travel option'),
  'startdate': _LocalizedLabel('تاريخ البداية', 'Start date'),
  'enddate': _LocalizedLabel('تاريخ النهاية', 'End date'),
  'internaltrv': _LocalizedLabel('داخلي', 'Internal'),
  'externaltrv': _LocalizedLabel('خارجي', 'External'),
  'trvbalance': _LocalizedLabel('رصيد الانتداب', 'Travel balance'),
};

const Map<String, _LocalizedLabel> _counterLabels = {
  'vacationstatuscount': _LocalizedLabel('طلبات الإجازة', 'Vacation requests'),
  'overtimestatuscount': _LocalizedLabel('العمل الإضافي', 'Overtime'),
  'travelstatuscount': _LocalizedLabel('الانتداب', 'Travel requests'),
  'exemptionstatuscount':
      _LocalizedLabel('استئذان الحضور', 'Attendance permission'),
  'delegationstatuscount': _LocalizedLabel('التفويض', 'Delegation'),
  'deductionqararstatuscount':
      _LocalizedLabel('قرار الخصم', 'Deduction decisions'),
  'ticketstatuscount': _LocalizedLabel('التذاكر', 'Tickets'),
  'resignationstatuscount': _LocalizedLabel('الاستقالة', 'Resignation'),
  'jobofferstatuscount': _LocalizedLabel('عرض وظيفي', 'Job offers'),
  'salarycertificatestatuscount':
      _LocalizedLabel('شهادة الراتب', 'Salary certificates'),
};
