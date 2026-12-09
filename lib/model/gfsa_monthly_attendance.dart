import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/model/gfsa_locale_utils.dart';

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
    'StartDate': startDate.toUtc().toIso8601String(),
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

  bool get isVacation {
    final val = fields['vacation'];
    if (val == null) return false;
    return val.toString().trim() == '1';
  }

  bool get isHoliday {
    final val = fields['holiday'];
    if (val == null) return false;
    return val.toString().trim() == '1';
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

  factory GfsaMonthlyAttendanceRecord.fromJson(
    Map<String, dynamic> json, {
    String? locale,
  }) {
    return GfsaMonthlyAttendanceRecord(json, locale: locale);
  }

  List<MapEntry<String, String>> get displayEntries {
    final entries = fields.entries
        .where((entry) => entry.key != 'gregDate')
        .where((entry) => !_isHiddenInternalField(entry.key))
        .where((entry) => entry.value != null)
        .where((entry) => entry.value is! Map && entry.value is! List)
        .where((entry) => !_isZeroValue(entry.value))
        .map(
          (entry) => MapEntry(
            entry.key,
            _displayValueForKey(entry.key, entry.value),
          ),
        )
        .where((entry) => entry.value.trim().isNotEmpty)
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

  static bool _isZeroValue(dynamic value) {
    if (value is num) {
      return value == 0;
    }
    final text = value.toString().trim();
    if (text.isEmpty) {
      return false;
    }
    final number = num.tryParse(text);
    return number == 0;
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
    return _displayValue(value);
  }

  String labelForKey(String key) {
    const labels = {
      'gregDate': 'Attendance date',
      'hijriDate': 'Hijri date',
      'day': 'Day',
      'entrytime': 'Entry time',
      'exittime': 'Exit time',
      'totaltime': 'Total time',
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
      .map((item) => GfsaMonthlyAttendanceRecord.fromJson(
            Map<String, dynamic>.from(item),
            locale: locale,
          ))
      .toList();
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
