import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_overtime.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

void main() {
  test('builds GFSA overtime URI with employee paging params', () {
    final uri = buildGfsaOvertimeListUri(
      employeeId: '2314550',
      maxResultCount: 10,
      skipCount: 0,
    );

    expect(uri.scheme, 'https');
    expect(uri.host, gfsaErpApiHost);
    expect(uri.path, gfsaOvertimeListPath);
    expect(uri.queryParameters['EmployeeId'], '2314550');
    expect(uri.queryParameters['SkipCount'], '0');
    expect(uri.queryParameters['MaxResultCount'], '10');
  });

  test(
      'resolves overtime employee id from GFSA users cache when profile is empty',
      () {
    final employeeId = resolveGfsaOvertimeEmployeeId(
      profileEmpId: null,
      loginUserName: '1102605',
      users: const [
        GfsaUserExtension(
          userId: 1678,
          employeeId: 2314550,
          empCode: '1102605',
        ),
      ],
    );

    expect(employeeId, '2314550');
  });

  test(
      'prefers GFSA users cache for overtime employee id when profile has login code',
      () {
    final employeeId = resolveGfsaOvertimeEmployeeId(
      profileEmpId: '9997719',
      loginUserName: '9997719',
      users: const [
        GfsaUserExtension(
          userId: 2018,
          employeeId: 2314550,
          empCode: '9997719',
        ),
      ],
    );

    expect(employeeId, '2314550');
  });

  test('ignores placeholder overtime employee ids', () {
    final employeeId = resolveGfsaOvertimeEmployeeId(
      profileEmpId: '0',
      loginUserName: 'null',
    );

    expect(employeeId, '');
  });

  test('builds curl-compatible overtime headers', () {
    final headers = buildGfsaOvertimeAuthenticatedHeaders('abc123');

    expect(headers['.AspNetCore.Culture'], 'ar');
    expect(headers['Accept'], 'application/json');
    expect(headers['Accept-Language'], 'ar');
    expect(headers['Authorization'], 'Bearer abc123');
    expect(headers['Origin'], gfsaErpOrigin);
    expect(headers['Referer'], '$gfsaErpOrigin/');
    expect(headers['Sec-Fetch-Site'], 'same-site');
    expect(headers['X-Requested-With'], 'XMLHttpRequest');
    expect(headers['sec-ch-ua-platform'], '"Windows"');
  });

  test('parses overtime total count from ABP result', () {
    final total = parseGfsaOvertimeTotalCount('''
{
  "result": {
    "totalCount": 92,
    "items": []
  },
  "success": true,
  "__abp": true
}
''');

    expect(total, 92);
  });

  test('parses nested overtime pay lines and keeps top level records', () {
    final records = parseGfsaOvertimeLines('''
{
  "result": {
    "totalCount": 1,
    "items": [
      {
        "requestNumber": 30476,
        "qararNumber": "22660",
        "statusId": 10,
        "startDate": "2025-09-10T00:00:00",
        "endDate": "2025-10-26T00:00:00",
        "statusName": "[{\\"ar\\":\\"معتمد\\"},{\\"en\\":\\"Done\\"}]",
        "hrOvertimePayTxlines": [
          {
            "tx_Id": 30476,
            "salary": "12120.00",
            "transportation": "700.00",
            "start_dt": "9/10/2025 12:00:00 AM",
            "end_dt": "10/26/2025 12:00:00 AM",
            "ndays": 29,
            "nHours": "86",
            "hdays": 2,
            "hHours": "14",
            "total_days": 31,
            "total_Hours": "100",
            "value": "8542.68817204301",
            "notes": "عضو في لجنة جرد الأصول بفرع حائل لعام 2025",
            "actual_value": "0"
          }
        ]
      }
    ]
  }
}
''');

    expect(records, hasLength(1));
    expect(records.first.requestNumber, '30476');
    expect(records.first.statusLabel, 'معتمد');
    expect(records.first.lines, hasLength(1));
    expect(records.first.lines.first.title,
        'عضو في لجنة جرد الأصول بفرع حائل لعام 2025');
    expect(records.first.lines.first.displayEntries.map((entry) => entry.key), [
      'tx_Id',
      'salary',
      'transportation',
      'start_dt',
      'end_dt',
      'ndays',
      'nHours',
      'hdays',
      'hHours',
      'total_days',
      'total_Hours',
      'value',
      'notes',
    ]);
  });

  test('hides internal overtime employee and user ids from display rows', () {
    final record = GfsaOvertimeLineRecord({
      'employeeId': '2314550',
      'userId': '1678',
      'requestNumber': '30476',
      'notes': 'عضو في لجنة جرد الأصول',
    });

    expect(
      record.displayEntries.map((entry) => entry.key),
      ['requestNumber', 'notes'],
    );
  });
}
