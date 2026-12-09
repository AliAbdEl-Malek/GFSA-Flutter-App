import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_travel_lines.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

void main() {
  test('builds GFSA travel lines URI with employee year pagination params', () {
    final uri = buildGfsaTravelLinesUri(
      employeeId: 2314550,
      year: 2026,
      sorting: '',
      skipCount: 0,
      maxResultCount: 2000,
    );

    expect(uri.scheme, 'https');
    expect(uri.host, 'stg-erp.gfsa.gov.sa');
    expect(uri.path, gfsaTravelLinesPath);
    expect(uri.queryParameters['EmployeeId'], '2314550');
    expect(uri.queryParameters['Year'], '2026');
    expect(uri.queryParameters['Sorting'], '');
    expect(uri.queryParameters['SkipCount'], '0');
    expect(uri.queryParameters['MaxResultCount'], '2000');
  });

  test('builds curl-compatible travel headers', () {
    final headers = buildGfsaTravelAuthenticatedHeaders('abc123');

    expect(headers['.AspNetCore.Culture'], 'ar');
    expect(headers['Accept'], 'application/json');
    expect(headers['Accept-Language'], 'ar');
    expect(headers['Authorization'], 'Bearer abc123');
    expect(headers['Origin'], gfsaErpOrigin);
    expect(headers['Referer'], '$gfsaErpOrigin/');
    expect(headers['Sec-Fetch-Dest'], 'empty');
    expect(headers['Sec-Fetch-Mode'], 'cors');
    expect(headers['Sec-Fetch-Site'], 'same-site');
    expect(headers['X-Requested-With'], 'XMLHttpRequest');
    expect(headers['sec-ch-ua-platform'], '"Windows"');
  });

  test('parses travel total count from ABP result', () {
    final total = parseGfsaTravelLinesTotalCount('''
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

  test('parses employee travel lines with nested line details', () {
    final records = parseGfsaTravelLines('''
{
  "result": {
    "totalCount": 1,
    "items": [
      {
        "requestNumber": 12458,
        "qararNumber": "8614",
        "statusId": 10,
        "startDate": "2026-01-31T00:00:00",
        "endDate": "2026-02-07T00:00:00",
        "statusName": "[{\\"ar\\":\\"معتمد\\"},{\\"en\\":\\"Done\\"}]",
        "destinationName": "[{\\"ar\\":\\"بريطانيا\\"},{\\"en\\":\\"Britain\\"}]",
        "ticketOptionName": "[{\\"ar\\":\\"مؤمنة\\"},{\\"en\\":\\"Company\\"}]",
        "hrTravelTxlines": [
          {
            "tx_Id": 12458,
            "name": "المشاركة في البرنامج التنفيذي",
            "start_dt": "1/31/2026 12:00:00 AM",
            "end_dt": "2/7/2026 12:00:00 AM",
            "num_days": 8,
            "value": "22400.00"
          }
        ]
      }
    ]
  }
}
''');

    expect(records, hasLength(1));
    expect(records.first.requestNumber, '12458');
    expect(records.first.statusLabel('ar'), 'معتمد');
    expect(records.first.destinationLabel('ar'), 'بريطانيا');
    expect(records.first.lines, hasLength(1));
    expect(records.first.lines.first.title, 'المشاركة في البرنامج التنفيذي');
    expect(records.first.lines.first.displayEntries.map((entry) => entry.key), [
      'tx_Id',
      'name',
      'start_dt',
      'end_dt',
      'num_days',
      'value',
    ]);
  });

  test('prefers employee code for travel requests when profile code exists',
      () {
    expect(
      resolveGfsaTravelEmployeeId(
        profileEmpId: '2314550',
        fallbackEmployeeId: '1102605',
      ),
      2314550,
    );
  });

  test('hides internal travel employee and user ids from display rows', () {
    final record = GfsaTravelRecord.fromJson({
      'employeeId': '2314550',
      'userId': '1678',
      'requestNumber': '12458',
      'destinationName': '[{"ar":"بريطانيا"},{"en":"Britain"}]',
      'hrTravelTxlines': [
        {
          'hrEmployeeId': '2314550',
          'name': 'المشاركة في البرنامج التنفيذي',
        }
      ],
    });

    expect(
      record.displayEntries.map((entry) => entry.key),
      ['requestNumber', 'destinationName'],
    );
    expect(
      record.lines.first.displayEntries.map((entry) => entry.key),
      ['name'],
    );
  });

  test(
      'resolves travel employee id from GFSA users cache when profile is empty',
      () {
    expect(
      resolveGfsaTravelEmployeeId(
        profileEmpId: null,
        loginUserName: '1102605',
        users: const [
          GfsaUserExtension(
            userId: 1678,
            employeeId: 2314550,
            empCode: '1102605',
          ),
        ],
      ),
      2314550,
    );
  });

  test('ignores placeholder travel employee ids', () {
    expect(
      resolveGfsaTravelEmployeeId(
        profileEmpId: '0',
        fallbackEmployeeId: 'null',
      ),
      0,
    );
  });
}
