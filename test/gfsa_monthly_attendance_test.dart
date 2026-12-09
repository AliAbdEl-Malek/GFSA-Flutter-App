import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_monthly_attendance.dart';

void main() {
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
    expect(headers['Referer'], '$gfsaErpOrigin/');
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

  test('hides empty and zero-value attendance fields', () {
    final record = GfsaMonthlyAttendanceRecord({
      'dayDateGregorian': '2026-05-01T00:00:00',
      'lateMinutes': 0,
      'earlyLeaveMinutes': '0',
      'absenceHours': 0.0,
      'timeIn': '2026-05-01T08:00:00',
    });

    expect(record.displayEntries.map((entry) => entry.key), [
      'dayDateGregorian',
      'timeIn',
    ]);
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
}
