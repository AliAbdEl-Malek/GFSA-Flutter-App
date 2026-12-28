import 'dart:convert';
import 'package:intl/intl.dart';
import '../Constants.dart';
import 'gfsa_locale_utils.dart';

const String gfsaErpOrigin = 'https://erp.gfsa.gov.sa';
const String gfsaErpApiHost = 'stg-erp.gfsa.gov.sa';
const String gfsaMonthlyAttendancePath =
    '/api/services/app/HREmployeeHelper/GetAttendanceMonthlyByEmpId';

String resolveGfsaMonthlyAttendanceUserName({
  String? profileEmpCode,
  String? loginUserName,
}) {
  final preferred = _normalizeGfsaUserName(profileEmpCode);
  if (preferred.isNotEmpty) {
    return preferred;
  }

  final fallback = _normalizeGfsaUserName(loginUserName);
  if (fallback.isNotEmpty) {
    return fallback;
  }

  return '';
}

String _normalizeGfsaUserName(String? value) {
  final normalized = value?.trim() ?? '';
  if (normalized.isEmpty ||
      normalized == '0' ||
      normalized.toLowerCase() == 'null') {
    return '';
  }
  return normalized;
}

DateTime buildGfsaMonthlyAttendanceStartDate(DateTime now) {
  return DateTime(
    now.year,
    now.month,
    1,
    now.hour,
    now.minute,
    now.second,
    now.millisecond,
    now.microsecond,
  );
}

Uri buildGfsaMonthlyAttendanceUri({
  required String userName,
  required DateTime startDate,
  bool isMonth = true,
}) {
  return Uri.https(gfsaErpApiHost, gfsaMonthlyAttendancePath, {
    'UserName': userName,
    // Proven portal format (verified in browser):
    // StartDate=2026-03-01T07:11:38.266Z — full ISO month-begin.
    // Sent without toUtc() so the local calendar date (the 1st of the month)
    // can never shift into the previous/next day.
    'StartDate': startDate.toIso8601String(),
    'isMonth': isMonth ? '1' : '0',
  });
}

Map<String, String> buildGfsaAuthenticatedHeaders(String accessToken) {
  final authHeaders = buildAuthHeaders(extraHeaders: {
    'Authorization': 'Bearer $accessToken',
  });
  final encToken = authHeaders['Encrypted-Auth-Token'];

  return {
    '.AspNetCore.Culture': 'ar',
    'Accept': 'application/json',
    'Accept-Language': 'ar',
    'Cache-Control': 'no-cache',
    'Connection': 'keep-alive',
    'Expires': 'Sat, 01 Jan 2000 00:00:00 GMT',
    'Origin': gfsaErpOrigin,
    'Pragma': 'no-cache',
    'Referer': '$gfsaErpOrigin/',
    'Sec-Fetch-Dest': 'empty',
    'Sec-Fetch-Mode': 'cors',
    'Sec-Fetch-Site': 'same-site',
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36 Edg/147.0.0.0',
    'X-Requested-With': 'XMLHttpRequest',
    'sec-ch-ua':
        '"Microsoft Edge";v="147", "Not.A/Brand";v="8", "Chromium";v="147"',
    'sec-ch-ua-mobile': '?0',
    'sec-ch-ua-platform': '"Windows"',
    if (encToken != null) 'Cookie': 'enc_auth_token=$encToken',
    ...authHeaders,
  };
}

class GfsaMonthlyAttendanceRecord {
  GfsaMonthlyAttendanceRecord(this.fields, {String? locale})
      : locale = resolveGfsaLocale(locale);

  final Map<String, dynamic> fields;
  final String locale;

  bool get isVacation => _isFlag('vacation');

  bool get isHoliday => _isFlag('holiday');

  bool get isAbsent {
    if (_isFlag('absent') || _isFlag('isAbsent')) return true;
    return _numberForAny(const ['abdays', 'absentDays']) > 0;
  }

  bool get isLate {
    if (_isFlag('late') || _isFlag('isLate')) return true;
    for (final key in const ['deductiontime', 'lateMinutes', 'late']) {
      if (_hasMeaningfulValue(fields[key])) return true;
    }
    return false;
  }

  static bool _hasMeaningfulValue(dynamic value) {
    if (value == null) return false;
    final text = value.toString().trim();
    if (text.isEmpty || text == '0' || text.toLowerCase() == 'null') {
      return false;
    }
    final number = num.tryParse(text);
    if (number != null) return number > 0;
    return RegExp(r'[1-9]').hasMatch(text);
  }

  bool _isFlag(String key) {
    final val = fields[key];
    if (val == null) return false;
    final text = val.toString().trim().toLowerCase();
    return text == '1' || text == 'true';
  }

  double _numberForAny(List<String> keys) {
    for (final key in keys) {
      final number = _parseNumber(fields[key]);
      if (number != null && number > 0) {
        return number;
      }
    }
    return 0;
  }

  static const List<String> _displayOrder = [
    'hijriDate',
    'day',
    'entrytime',
    'exittime',
    'totaltime',
    'deductiontime',
    'pTime',
    'shiftName',
    'vacation',
    'holiday',
    'abdays',
    'tPrsntDays',
    'tVacations',
    'tLateDays',
    'tAbsentDays',
    'tPrsntHours',
    'tDedHours',
    'tDays',
    'vacationTypeId',
    'userName',
    'exemption',
    'travel',
  ];

  // Monthly totals are repeated on every day record — they belong in the
  // single summary shown at the bottom of the page, not on each card/row.
  static const List<String> _totalKeys = [
    'abdays',
    'tPrsntDays',
    'tVacations',
    'tLateDays',
    'tAbsentDays',
    'tPrsntHours',
    'tDedHours',
    'tDays',
  ];

  // Fields the portal report does not display.
  static const List<String> _excludedKeys = [
    'jobTitle',
    'vacationTypeId',
  ];

  // Boolean-style fields (vacation 1, holiday 1, travel 1, ...) render as a
  // check mark when set and stay empty otherwise. Free-text fields such as
  // `exemption` (" / مدارس") are NOT flags — their value is shown as returned.
  static const List<String> _flagKeys = [
    'vacation',
    'holiday',
    'travel',
    'absent',
    'isAbsent',
    'late',
    'isLate',
  ];

  factory GfsaMonthlyAttendanceRecord.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    return GfsaMonthlyAttendanceRecord(json, locale: locale);
  }

  List<MapEntry<String, String>> get displayEntries {
    // Every field the API returned is kept — even empty or zero values —
    // so the cards and table always show the full payload. Only internal
    // ids and the repeated monthly totals are excluded (totals live in the
    // single summary at the bottom of the page).
    final entries = fields.entries
        .where((entry) => entry.key != 'gregDate')
        .where((entry) => !_isHiddenInternalField(entry.key))
        .where((entry) => !_totalKeys.contains(entry.key))
        .where((entry) => !_excludedKeys.contains(entry.key))
        .where((entry) => entry.value != null)
        .where((entry) => entry.value is! Map && entry.value is! List)
        .map(
          (entry) => MapEntry(
            entry.key,
            _displayValueForKey(entry.key, entry.value),
          ),
        )
        .toList();

    entries.sort((a, b) {
      final aIndex = _displayOrder.indexOf(a.key);
      final bIndex = _displayOrder.indexOf(b.key);
      if (aIndex != -1 || bIndex != -1) {
        final safeA = aIndex == -1 ? _displayOrder.length : aIndex;
        final safeB = bIndex == -1 ? _displayOrder.length : bIndex;
        if (safeA != safeB) {
          return safeA.compareTo(safeB);
        }
      }
      return a.key.compareTo(b.key);
    });

    return entries;
  }

  String get title {
    const titleKeys = [
      'gregDate',
      'dayDate',
      'dayDateGregorian',
      'date',
      'attendanceDate',
      'timeTableName',
      'employeeName',
    ];
    for (final key in titleKeys) {
      final value = fields[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return _displayValue(value);
      }
    }
    return 'Attendance';
  }

  /// Gregorian date as returned by the API, formatted dd-MM-yyyy
  /// (e.g. "3/1/2026 12:00:00 AM" → "01-03-2026").
  String get dateLabel {
    const dateKeys = [
      'gregDate',
      'dayDateGregorian',
      'dayDate',
      'todaysDate',
      'date',
      'attendanceDate',
    ];
    for (final key in dateKeys) {
      final value = fields[key];
      if (value == null || value.toString().trim().isEmpty) {
        continue;
      }
      final raw = value.toString().trim();
      final stripped = _stripTimeFromDate(raw);
      final parsed = _parseDateOnly(stripped) ?? _parseGfsaDate(raw);
      if (parsed != null) {
        return DateFormat('dd-MM-yyyy').format(parsed);
      }
      return stripped;
    }
    return title;
  }

  static DateTime? _parseDateOnly(String text) {
    final iso = DateTime.tryParse(text);
    if (iso != null) {
      return iso;
    }
    for (final format in const [
      'M/d/yyyy',
      'd/M/yyyy',
      'dd-MM-yyyy',
      'MM-dd-yyyy',
    ]) {
      try {
        return DateFormat(format).parseStrict(text);
      } catch (_) {}
    }
    return null;
  }

  static String _stripTimeFromDate(String value) {
    final text = value.trim();
    if (text.isEmpty) {
      return text;
    }
    if (text.contains('T')) {
      // ISO value such as 2026-05-01T00:00:00
      return text.split('T').first;
    }
    final spaceIndex = text.indexOf(' ');
    if (spaceIndex > 0 && text.substring(spaceIndex).contains(':')) {
      // "3/1/2026 12:00:00 AM" -> "3/1/2026"
      return text.substring(0, spaceIndex);
    }
    return text;
  }

  DateTime? get attendanceDate {
    const dateKeys = [
      'gregDate',
      'dayDateGregorian',
      'dayDate',
      'todaysDate',
      'date',
      'attendanceDate',
    ];
    for (final key in dateKeys) {
      final value = fields[key];
      if (value == null || value.toString().trim().isEmpty) {
        continue;
      }
      final parsed = _parseGfsaDate(value.toString());
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }

  bool isForDay(DateTime day) {
    final date = attendanceDate;
    if (date == null) {
      return false;
    }
    return date.year == day.year &&
        date.month == day.month &&
        date.day == day.day;
  }

  static String _displayValue(dynamic value) {
    if (value is DateTime) {
      return value.toIso8601String();
    }
    return value.toString();
  }

  String _displayValueForKey(String key, dynamic value) {
    if (key == 'day') {
      return _translateDayValue(value.toString());
    }
    if (_flagKeys.contains(key)) {
      return _isTruthyFlag(value) ? '1' : '';
    }
    // Localised JSON values such as jobTitle
    // ([{"ar":"..."},{"en":"..."}]) are presented in the active language.
    if (value is String) {
      final text = value.trim();
      if ((text.startsWith('{') && text.endsWith('}')) ||
          (text.startsWith('[') && text.endsWith(']'))) {
        final decoded = localizedGfsaText(value, locale: locale).trim();
        if (decoded.isNotEmpty) {
          return decoded;
        }
      }
    }
    return _displayValue(value);
  }

  static bool _isTruthyFlag(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value > 0;
    final text = value.toString().trim().toLowerCase();
    return text == '1' || text == 'true';
  }

  String labelForKey(String key) {
    const labels = {
      'gregDate': 'Attendance date',
      'hijriDate': 'Hijri date',
      'day': 'Day',
      'entrytime': 'Entry time',
      'exittime': 'Exit time',
      'timeIn': 'Entry time',
      'timeOut': 'Exit time',
      'totaltime': 'Total time',
      'lateMinutes': 'Late minutes',
      'earlyLeaveMinutes': 'Early leave minutes',
      'absenceHours': 'Absence hours',
      'deductiontime': 'Deduction time',
      'exemption': 'Permission',
      'travel': 'Travel',
      'vacation': 'Vacation',
      'holiday': 'Holiday',
      'abdays': 'Absent days',
      'pTime': 'Present time',
      'shiftName': 'Shift name',
      'tPrsntDays': 'Present days',
      'tVacations': 'Vacation days',
      'tLateDays': 'Late days',
      'tAbsentDays': 'Absent days',
      'tPrsntHours': 'Present hours',
      'tDedHours': 'Deduction hours',
      'tDays': 'Total days',
      'vacationTypeId': 'Vacation type',
    };

    return labels[key] ?? _humanizeKey(key);
  }

  static String _humanizeKey(String key) {
    final spaced = key.replaceAllMapped(
      RegExp(r'([a-z0-9])([A-Z])'),
      (match) => '${match[1]} ${match[2]}',
    );
    if (spaced.isEmpty) {
      return key;
    }
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  String _translateDayValue(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) {
      return value;
    }

    const englishToArabic = {
      'sunday': 'الأحد',
      'monday': 'الاثنين',
      'tuesday': 'الثلاثاء',
      'wednesday': 'الأربعاء',
      'thursday': 'الخميس',
      'friday': 'الجمعة',
      'saturday': 'السبت',
    };

    const arabicToEnglish = {
      'الأحد': 'Sunday',
      'الاثنين': 'Monday',
      'الثلاثاء': 'Tuesday',
      'الأربعاء': 'Wednesday',
      'الخميس': 'Thursday',
      'الجمعة': 'Friday',
      'السبت': 'Saturday',
    };

    if (locale == gfsaEnglishLocale) {
      return arabicToEnglish[value.trim()] ?? value;
    }
    return englishToArabic[normalized] ?? value;
  }

  static bool _isHiddenInternalField(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return normalized == 'userid' ||
        normalized == 'username' ||
        normalized == 'employeeid' ||
        normalized == 'hremployeeid';
  }

  static DateTime? _parseGfsaDate(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return null;
    }

    final isoParsed = DateTime.tryParse(normalized);
    if (isoParsed != null) {
      return isoParsed;
    }

    for (final format in [
      'M/d/yyyy h:mm:ss a',
      'd/M/yyyy h:mm:ss a',
      'dd/MM/yyyy',
      'MM/dd/yyyy',
      'yyyy-MM-dd',
    ]) {
      try {
        return DateFormat(format).parse(normalized);
      } catch (_) {}
    }

    return null;
  }
}

DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month, 1);

DateTime endOfMonth(DateTime date) => DateTime(date.year, date.month + 1, 0);

DateTime endOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

List<GfsaMonthlyAttendanceRecord> filterAndSortGfsaMonthlyAttendanceRecords(
  Iterable<GfsaMonthlyAttendanceRecord> records,
  DateTime from,
  DateTime to,
) {
  final normalizedFrom = DateTime(from.year, from.month, from.day);
  final normalizedTo = endOfDay(to);

  final filtered = records.where((record) {
    final date = record.attendanceDate;
    if (date == null) {
      return false;
    }
    return !date.isBefore(normalizedFrom) && !date.isAfter(normalizedTo);
  }).toList();

  filtered.sort((a, b) {
    final aDate = a.attendanceDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bDate = b.attendanceDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bDate.compareTo(aDate);
  });

  return filtered;
}

class GfsaMonthlyAttendanceTotals {
  const GfsaMonthlyAttendanceTotals({
    required this.presentDays,
    required this.lateDays,
    required this.absentDays,
    required this.vacationDays,
  });

  final int presentDays;
  final int lateDays;
  final int absentDays;
  final int vacationDays;
}

double? _parseNumber(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return num.tryParse(value.toString().trim())?.toDouble();
}

double _maxField(
    Iterable<GfsaMonthlyAttendanceRecord> records, List<String> keys) {
  var maxValue = 0.0;
  for (final record in records) {
    for (final key in keys) {
      final value = _parseNumber(record.fields[key]) ?? 0;
      if (value > maxValue) maxValue = value;
    }
  }
  return maxValue;
}

GfsaMonthlyAttendanceTotals computeGfsaMonthlyAttendanceTotals(
  Iterable<GfsaMonthlyAttendanceRecord> records,
) {
  final list = records.toList();
  bool hasEntryTime(GfsaMonthlyAttendanceRecord record) {
    final value = record.fields['entrytime'] ?? record.fields['timeIn'];
    if (value == null) return false;
    final text = value.toString().trim();
    return text.isNotEmpty && text != '0' && text.toLowerCase() != 'null';
  }

  final derivedPresent = list
      .where((r) => hasEntryTime(r) && !r.isVacation && !r.isHoliday)
      .length;
  final derivedLate = list.where((r) => r.isLate).length;
  final derivedAbsent = list.where((r) => r.isAbsent).length;
  final derivedVacation = list.where((r) => r.isVacation).length;

  final present = _maxField(list, const ['tPrsntDays', 'presentDays']);
  final late = _maxField(list, const ['tLateDays', 'lateDays']);
  final absent = _maxField(list, const ['tAbsentDays', 'absentDays']);
  final vacation = _maxField(list, const ['tVacations', 'vacationDays']);

  return GfsaMonthlyAttendanceTotals(
    presentDays: present > derivedPresent ? present.round() : derivedPresent,
    lateDays: late > derivedLate ? late.round() : derivedLate,
    absentDays: absent > derivedAbsent ? absent.round() : derivedAbsent,
    vacationDays:
        vacation > derivedVacation ? vacation.round() : derivedVacation,
  );
}

List<GfsaMonthlyAttendanceRecord> parseGfsaMonthlyAttendance(
  String body, {
  String? locale,
}) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final payload = decoded['result'] ?? decoded;
  final items = _extractItems(payload);
  return items
      .whereType<Map>()
      // Only real attendance rows: every row of the month payload carries a
      // date field. Error/empty bodies must not surface as blank records.
      .where((item) => _hasDateField(item))
      .map((item) => GfsaMonthlyAttendanceRecord.fromJson(
            Map<String, dynamic>.from(item),
            locale: locale,
          ))
      .toList();
}

bool _hasDateField(Map item) {
  const dateKeys = [
    'gregDate',
    'dayDateGregorian',
    'dayDate',
    'todaysDate',
    'date',
    'attendanceDate',
  ];
  for (final key in dateKeys) {
    final value = item[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return true;
    }
  }
  return false;
}

List<dynamic> _extractItems(dynamic payload) {
  if (payload is List) {
    return payload;
  }
  if (payload is Map) {
    for (final key in ['items', 'data', 'records', 'result']) {
      final value = payload[key];
      if (value is List) {
        return value;
      }
    }
    return [payload];
  }
  return [];
}
