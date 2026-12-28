import 'dart:io';

import 'package:Logix_app/model/gfsa_monthly_attendance.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    await GetStorage.init();
  });

  test('builds GFSA monthly attendance URI with encoded start date', () {
    final uri = buildGfsaMonthlyAttendanceUri(
      userName: '9997719',
      startDate: DateTime.utc(2026, 4, 30, 22, 38, 5, 89),
    );

    expect(uri.scheme, 'https');
    expect(uri.host, 'stg-erp.gfsa.gov.sa');
    expect(uri.path, gfsaMonthlyAttendancePath);
    expect(uri.queryParameters['UserName'], '9997719');
    expect(uri.queryParameters['StartDate'], '2026-04-30T22:38:05.089Z');
    expect(uri.queryParameters['isMonth'], '1');
  });

  test('builds GFSA authorization headers with bearer token', () {
    final headers = buildGfsaAuthenticatedHeaders('abc-token');

    expect(headers['Authorization'], 'Bearer abc-token');
    expect(headers['Origin'], gfsaErpOrigin);
    expect(headers['Referer'], 'https://stg-erp.gfsa.gov.sa/');
    expect(headers['X-Requested-With'], 'XMLHttpRequest');
  });

  test('prefers profile employee code for monthly attendance requests', () {
    expect(
      resolveGfsaMonthlyAttendanceUserName(
        profileEmpCode: '1102605',
        loginUserName: '9997719',
      ),
      '1102605',
    );
  });

  test('falls back to login user name when employee code is missing', () {
    expect(
      resolveGfsaMonthlyAttendanceUserName(
        profileEmpCode: '',
        loginUserName: '9997719',
      ),
      '9997719',
    );
  });

  test(
      'falls back to login user name when profile employee code is placeholder',
      () {
    expect(
      resolveGfsaMonthlyAttendanceUserName(
        profileEmpCode: '0',
        loginUserName: '1102605',
      ),
      '1102605',
    );
  });

  test('starts the monthly attendance request from the first day of month', () {
    expect(
      buildGfsaMonthlyAttendanceStartDate(
        DateTime(2026, 5, 12, 17, 45, 50, 939),
      ),
      DateTime(2026, 5, 1, 17, 45, 50, 939),
    );
  });

  test('sends month begin as ISO date without shifting the day', () {
    final uri = buildGfsaMonthlyAttendanceUri(
      userName: '1102605',
      startDate: DateTime(2026, 3, 1),
    );

    expect(uri.queryParameters['StartDate'], '2026-03-01T00:00:00.000');
  });

  test('parses monthly attendance records from ABP result list', () {
    final records = parseGfsaMonthlyAttendance('''
{
  "result": [
    {
      "gregDate": "5/1/2026 12:00:00 AM",
      "timeIn": "2026-05-01T08:00:00",
      "timeOut": "2026-05-01T16:00:00"
    }
  ],
  "success": true
}
''');

    expect(records, hasLength(1));
    expect(records.first.title, '5/1/2026 12:00:00 AM');
    expect(records.first.attendanceDate, DateTime(2026, 5, 1));
    expect(records.first.displayEntries.length, 2);
  });

  test('maps attendance field keys to friendly labels', () {
    final record = GfsaMonthlyAttendanceRecord({});

    expect(record.labelForKey('gregDate'), 'Attendance date');
    expect(record.labelForKey('entrytime'), 'Entry time');
    expect(record.labelForKey('shiftName'), 'Shift name');
  });

  test('translates attendance day values to the active locale', () {
    final records = parseGfsaMonthlyAttendance(
      '''
{
  "result": [
    {
      "gregDate": "5/4/2026 12:00:00 AM",
      "day": "Sunday"
    }
  ]
}
''',
      locale: 'ar',
    );

    expect(records, hasLength(1));
    expect(
        records.first.displayEntries.singleWhere((e) => e.key == 'day').value,
        'الأحد');
  });

  test('shows returned fields even when their value is empty or zero', () {
    final record = GfsaMonthlyAttendanceRecord({
      'dayDateGregorian': '2026-05-01T00:00:00',
      'lateMinutes': 0,
      'earlyLeaveMinutes': '0',
      'absenceHours': 0.0,
      'timeIn': '2026-05-01T08:00:00',
      'deductiontime': '',
    });

    expect(
      record.displayEntries.map((entry) => entry.key),
      unorderedEquals([
        'dayDateGregorian',
        'lateMinutes',
        'earlyLeaveMinutes',
        'absenceHours',
        'timeIn',
        'deductiontime',
      ]),
    );
    expect(
      Map.fromEntries(record.displayEntries)['deductiontime'],
      '',
    );
    expect(
      Map.fromEntries(record.displayEntries)['lateMinutes'],
      '0',
    );
  });

  test('hides internal attendance employee and user ids', () {
    final record = GfsaMonthlyAttendanceRecord({
      'employeeId': '2314550',
      'userId': '1678',
      'userName': '1102605',
      'day': 'Sunday',
    });

    expect(record.displayEntries.map((entry) => entry.key), ['day']);
  });

  test('detects attendance record for a specific day', () {
    final record = GfsaMonthlyAttendanceRecord({
      'gregDate': '5/8/2026 12:00:00 AM',
      'timeIn': '2026-05-08T08:00:00',
    });

    expect(record.isForDay(DateTime(2026, 5, 8, 14)), isTrue);
    expect(record.isForDay(DateTime(2026, 5, 9)), isFalse);
  });

  test('filters attendance records by date range and sorts newest first', () {
    final records = [
      GfsaMonthlyAttendanceRecord({
        'dayDateGregorian': '2026-05-01T00:00:00',
      }),
      GfsaMonthlyAttendanceRecord({
        'dayDateGregorian': '2026-05-11T00:00:00',
      }),
      GfsaMonthlyAttendanceRecord({
        'dayDateGregorian': '2026-04-30T00:00:00',
      }),
    ];

    final filtered = filterAndSortGfsaMonthlyAttendanceRecords(
      records,
      DateTime(2026, 5, 1),
      DateTime(2026, 5, 11),
    );

    expect(filtered.map((record) => record.attendanceDate?.day), [11, 1]);
  });

  test('gets the first day of the current month', () {
    expect(startOfMonth(DateTime(2026, 5, 11)), DateTime(2026, 5, 1));
  });

  test('gets the last day of the current month', () {
    expect(endOfMonth(DateTime(2026, 5, 11)), DateTime(2026, 5, 31));
  });

  test('computes present, late and absent totals from daily records', () {
    final records = [
      GfsaMonthlyAttendanceRecord({
        'gregDate': '5/1/2026 12:00:00 AM',
        'entrytime': '08:00',
      }),
      GfsaMonthlyAttendanceRecord({
        'gregDate': '5/2/2026 12:00:00 AM',
        'entrytime': '08:30',
        'deductiontime': '00:30',
      }),
      GfsaMonthlyAttendanceRecord({
        'gregDate': '5/3/2026 12:00:00 AM',
        'abdays': 1,
      }),
      GfsaMonthlyAttendanceRecord({
        'gregDate': '5/4/2026 12:00:00 AM',
        'vacation': '1',
      }),
    ];

    final totals = computeGfsaMonthlyAttendanceTotals(records);
    expect(totals.presentDays, 2);
    expect(totals.lateDays, 1);
    expect(totals.absentDays, 1);
    expect(totals.vacationDays, 1);
  });

  test('prefers explicit monthly totals returned by the API', () {
    final records = [
      GfsaMonthlyAttendanceRecord({
        'tPrsntDays': 20,
        'tLateDays': 3,
        'tAbsentDays': 2,
        'tVacations': 1,
      }),
    ];

    final totals = computeGfsaMonthlyAttendanceTotals(records);
    expect(totals.presentDays, 20);
    expect(totals.lateDays, 3);
    expect(totals.absentDays, 2);
    expect(totals.vacationDays, 1);
  });

  test('hides repeated monthly totals from per-day display entries', () {
    final record = GfsaMonthlyAttendanceRecord({
      'gregDate': '5/1/2026 12:00:00 AM',
      'entrytime': '08:00:00',
      'tPrsntDays': 20,
      'tLateDays': 3,
      'tAbsentDays': 2,
      'tVacations': 1,
      'tPrsntHours': 160,
      'tDedHours': 2,
      'tDays': 22,
      'abdays': 1,
    });

    expect(record.displayEntries.map((entry) => entry.key), ['entrytime']);
  });

  test('renders set flags as a check value and keeps unset flags empty', () {
    final record = GfsaMonthlyAttendanceRecord({
      'gregDate': '5/1/2026 12:00:00 AM',
      'vacation': '1',
      'travel': '0',
      'exemption': ' / مدارس',
      'holiday': true,
    });

    final entries = Map.fromEntries(record.displayEntries);
    expect(entries['vacation'], '1');
    expect(entries['holiday'], '1');
    expect(entries.containsKey('travel'), isTrue);
    expect(entries['travel'], '');
    expect(entries['exemption'], ' / مدارس');
  });

  test('keeps free-text exemption values from the portal payload', () {
    final record = GfsaMonthlyAttendanceRecord({
      'gregDate': '3/4/2026 12:00:00 AM',
      'entrytime': '09:06:17',
      'exemption': '  / مدارس',
      'vacation': 0,
      'holiday': 0,
      'deductiontime': '',
    });

    final entries = Map.fromEntries(record.displayEntries);
    expect(entries['exemption'], '  / مدارس');
    expect(entries.containsKey('vacation'), isTrue);
    expect(entries['vacation'], '');
    expect(entries.containsKey('holiday'), isTrue);
    expect(entries['holiday'], '');
    expect(entries.containsKey('deductiontime'), isTrue);
    expect(entries['deductiontime'], '');
  });

  test('hides jobTitle and vacationTypeId fields', () {
    final record = GfsaMonthlyAttendanceRecord({
      'gregDate': '3/1/2026 12:00:00 AM',
      'entrytime': '09:03:14',
      'vacationTypeId': '26',
      'jobTitle':
          '[{"ar":"مدير إدارة خدمات تقنية المعلومات"},{"en":"Director, IT Services"}]',
    });

    final entries = Map.fromEntries(record.displayEntries);
    expect(entries.containsKey('jobTitle'), isFalse);
    expect(entries.containsKey('vacationTypeId'), isFalse);
    expect(entries.containsKey('entrytime'), isTrue);
  });

  test('formats the gregorian date as dd-MM-yyyy without the time', () {
    final record = GfsaMonthlyAttendanceRecord({
      'gregDate': '3/1/2026 12:00:00 AM',
    });
    final isoRecord = GfsaMonthlyAttendanceRecord({
      'gregDate': '2026-05-01T00:00:00',
    });
    final dateOnlyRecord = GfsaMonthlyAttendanceRecord({
      'gregDate': '3/2/2026',
    });

    expect(record.dateLabel, '01-03-2026');
    expect(isoRecord.dateLabel, '01-05-2026');
    expect(dateOnlyRecord.dateLabel, '02-03-2026');
  });

  test('ignores error payloads that contain no attendance dates', () {
    expect(
      parseGfsaMonthlyAttendance('{"error":{"message":"boom"}}'),
      isEmpty,
    );
    expect(parseGfsaMonthlyAttendance('{"result":[]}'), isEmpty);
  });

  test('parses the full month payload exactly as returned', () {
    final records = parseGfsaMonthlyAttendance('''
{
  "result": [
    {
      "userName": 1102605,
      "gregDate": "3/1/2026 12:00:00 AM",
      "hijriDate": "1447/09/12",
      "day": "Sunday",
      "entrytime": "09:03:14",
      "exittime": "17:10:15",
      "vacation": 0,
      "holiday": 0,
      "tPrsntDays": 18,
      "tVacations": 1
    },
    {
      "userName": 1102605,
      "gregDate": "3/10/2026 12:00:00 AM",
      "vacation": 1,
      "vacationTypeId": "26"
    }
  ],
  "success": true
}
''');

    expect(records, hasLength(2));
    expect(records.first.attendanceDate, DateTime(2026, 3, 1));
    expect(records.last.isVacation, isTrue);
    // Repeated totals never appear on individual day rows.
    expect(
      records.first.displayEntries.any(
        (entry) => entry.key.startsWith('t'),
      ),
      isFalse,
    );
  });
}
