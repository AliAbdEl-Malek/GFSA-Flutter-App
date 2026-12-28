import 'dart:convert';
import 'package:get/get.dart';

import 'gfsa_locale_utils.dart';

/// Start of the selected day, sent as UTC ISO — matches the portal request
/// (2026-12-27 00:00 +03:00 → 2026-12-26T21:00:00.000Z).
DateTime buildGfsaDailyAttendanceStartDate(DateTime date) =>
    DateTime(date.year, date.month, date.day).toUtc();

/// GET /HREmployeeHelper/GetAttendanceDailyTimesheetById?OrgUnitId=...&StartDate=...
Uri buildGfsaDailyAttendanceUri({
  required int orgUnitId,
  required DateTime startDate,
}) {
  return Uri.https(
    'stg-erp.gfsa.gov.sa',
    '/api/services/app/HREmployeeHelper/GetAttendanceDailyTimesheetById',
    {
      'OrgUnitId': orgUnitId.toString(),
      'StartDate': startDate.toIso8601String(),
    },
  );
}

class GfsaDailyAttendance {
  final String? userId;
  final String? userName;
  final String? entryTime;
  final String? exitTime;
  final String? presentTime;
  final String? deductionTime;
  final String? shiftName;
  final String? notes;
  final Map<String, dynamic> raw;

  GfsaDailyAttendance({
    this.userId,
    this.userName,
    this.entryTime,
    this.exitTime,
    this.presentTime,
    this.deductionTime,
    this.shiftName,
    this.notes,
    required this.raw,
  });

  factory GfsaDailyAttendance.fromJson(Map<String, dynamic> json) {
    final locale = Get.locale?.languageCode;

    String pick(List<String> keys, {bool raw = false}) {
      for (final key in keys) {
        final value = _valueForKey(json, key);
        if (value != null) {
          final text = raw
              ? value.toString().trim()
              : localizedGfsaText(value, locale: locale).trim();
          if (text.isNotEmpty && text.toLowerCase() != 'null') {
            return text;
          }
        }
      }
      return '';
    }

    final userId = pick([
      'userId',
      'userid',
      'employeeId',
      'employeeID',
      'empID',
      'id',
      'employeeNo',
      'empCode'
    ]);
    final userName = pick([
      'userName',
      'username',
      'name',
      'employeeName',
      'fullName',
      'empName',
      'displayName'
    ], raw: true);
    final entryTime = pick(
        ['entrytime', 'entryTime', 'firstInTime', 'firstEntryTime', 'inTime']);
    final exitTime = pick(
        ['exitTime', 'exittime', 'lastOutTime', 'lastExitTime', 'outTime']);
    final presentTime = pick(['presentTime', 'presenttime', 'attendanceTime']);
    final deductionTime = pick(['deductionTime', 'deductiontime', 'delayTime']);
    final shiftName = pick(['shiftName', 'shiftname', 'shift', 'shifts']);
    final notes = pick(['notes', 'remark', 'remarks']);

    return GfsaDailyAttendance(
      userId: userId.isEmpty ? null : userId,
      userName: userName.isEmpty ? null : userName,
      entryTime: entryTime.isEmpty ? null : entryTime,
      exitTime: exitTime.isEmpty ? null : exitTime,
      presentTime: presentTime.isEmpty ? null : presentTime,
      deductionTime: deductionTime.isEmpty ? null : deductionTime,
      shiftName: shiftName.isEmpty ? null : shiftName,
      notes: notes.isEmpty ? null : notes,
      raw: json,
    );
  }

  String getDisplayName(bool isArabic) {
    if (userName == null || userName!.isEmpty) return '';

    // If it's not a JSON-like string, return it as is
    if (!userName!.trim().startsWith('[') &&
        !userName!.trim().startsWith('{')) {
      return userName!;
    }

    try {
      final dynamic decoded = jsonDecode(userName!);
      if (decoded is List) {
        if (decoded.isEmpty) return userName!;
        final nameMap = decoded.firstWhere(
          (element) =>
              element is Map && element.containsKey(isArabic ? 'ar' : 'en'),
          orElse: () => decoded.first,
        );
        if (nameMap is Map) {
          return nameMap[isArabic ? 'ar' : 'en']?.toString() ??
              nameMap.values.first.toString();
        }
      } else if (decoded is Map) {
        return decoded[isArabic ? 'ar' : 'en']?.toString() ??
            decoded.values.first.toString();
      }
      return userName!;
    } catch (_) {
      return userName!;
    }
  }

  bool get hasRecordedTime =>
      (entryTime != null && entryTime!.isNotEmpty) ||
      (exitTime != null && exitTime!.isNotEmpty);

  bool get isPresent => hasRecordedTime;

  /// Late/deduction time can arrive as "00:30", "0:30:00" or "30".
  bool get isLate => deductionDisplay != null;

  String? get deductionDisplay {
    final raw = deductionTime?.trim() ?? '';
    if (raw.isEmpty || raw == '0' || raw.toLowerCase() == 'null') {
      return null;
    }
    final digitsOnly = raw.replaceAll(RegExp(r'[:.]'), '');
    if (num.tryParse(digitsOnly) == 0 || !RegExp(r'[1-9]').hasMatch(raw)) {
      return null;
    }
    return raw;
  }

  bool get isValid =>
      (userId != null && userId!.isNotEmpty) ||
      (userName != null && userName!.isNotEmpty);
}

class GfsaDailyAttendanceResponse {
  final List<GfsaDailyAttendance> result;
  final bool success;

  GfsaDailyAttendanceResponse({
    required this.result,
    required this.success,
  });

  factory GfsaDailyAttendanceResponse.fromJson(Map<String, dynamic> json) {
    final items = <dynamic>[];
    _collectListItems(json, items);

    return GfsaDailyAttendanceResponse(
      result: items
          .whereType<Map>()
          .map(
              (e) => GfsaDailyAttendance.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      success: json['success'] ?? (items.isNotEmpty),
    );
  }

  static void _collectListItems(dynamic value, List<dynamic> items) {
    if (value is List) {
      for (final item in value) {
        if (item is Map) {
          items.add(Map<String, dynamic>.from(item));
        } else {
          items.add(item);
        }
      }
      return;
    }

    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString().toLowerCase();
        final isGenericContainer = key == 'result' ||
            key == 'items' ||
            key == 'data' ||
            key == 'records' ||
            key == 'values' ||
            key == '__abp';

        if (isGenericContainer || entry.value is List || entry.value is Map) {
          _collectListItems(entry.value, items);
        }
      }
    }
  }
}

dynamic _valueForKey(Map<String, dynamic> json, String key) {
  if (json.containsKey(key)) return json[key];
  final normalizedKey = key.replaceAll(RegExp(r'[\s_\-]'), '').toLowerCase();
  for (final entry in json.entries) {
    final entryKey = entry.key.replaceAll(RegExp(r'[\s_\-]'), '').toLowerCase();
    if (entryKey == normalizedKey) return entry.value;
  }
  return null;
}
