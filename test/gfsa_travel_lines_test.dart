import 'package:flutter_test/flutter_test.dart';
import 'package:Logix_app/controller/gfsa_api_urls.dart';
import 'package:Logix_app/model/gfsa_travel_lines.dart';
import 'package:Logix_app/model/gfsa_user_extension.dart';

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
    expect(uri.host, gfsaErpApiHost);
    expect(uri.path, gfsaTravelLinesPath);
    expect(uri.queryParameters['EmployeeId'], '2314550');
    expect(uri.queryParameters['Year'], '2026');
    expect(uri.queryParameters['Sorting'], '');
    expect(uri.queryParameters['SkipCount'], '0');
    expect(uri.queryParameters['MaxResultCount'], '2000');
  });

  test('builds the travel detail URI from the shared endpoint path', () {
    final uri = buildGfsaApiUri(
      gfsaTravelDetailPath,
      query: {'id': '12458'},
    );

    expect(uri.host, gfsaErpApiHost);
    expect(uri.path, '/api/services/app/HRTrvTxs/GetHRTrvTxForEdit');
    expect(uri.queryParameters['id'], '12458');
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
      'start_dt',
      'end_dt',
      'num_days',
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
      'statusName': '[{"ar":"معتمد"},{"en":"Done"}]',
      'destinationName': '[{"ar":"بريطانيا"},{"en":"Britain"}]',
      'hrTravelTxlines': [
        {
          'hrEmployeeId': '2314550',
          'userId': '1678',
          'name': 'المشاركة في البرنامج التنفيذي',
          'start_dt': '1/31/2026 12:00:00 AM',
        }
      ],
    });

    final recordKeys = record.displayEntries.map((entry) => entry.key).toList();
    final lineKeys =
        record.lines.first.displayEntries.map((entry) => entry.key).toList();

    expect(recordKeys, ['statusName']);
    expect(lineKeys, ['start_dt']);
    expect(recordKeys, isNot(contains('employeeId')));
    expect(recordKeys, isNot(contains('userId')));
    expect(lineKeys, isNot(contains('hrEmployeeId')));
    expect(lineKeys, isNot(contains('userId')));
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

  test('exposes the travel table fields from the portal payload', () {
    final records = parseGfsaTravelLines('''
{
  "result": {
    "totalCount": 1,
    "items": [
      {
        "hrTravelTxlines": [
          {
            "tx_Id": 12458,
            "start_dt": "1/31/2026 12:00:00 AM",
            "end_dt": "2/7/2026 12:00:00 AM",
            "num_days": 8,
            "istemaraPrinted": true,
            "notes": null
          }
        ],
        "requestNumber": 12458,
        "qararNumber": "8614",
        "creationTime": "2025-12-31T12:31:11.6763082",
        "statusName": "[{\\"ar\\":\\"معتمد\\"},{\\"en\\":\\"Done\\"}]",
        "isPrinted": true,
        "destinationName": "[{\\"ar\\":\\"بريطانيا\\"},{\\"en\\":\\"Britain\\"}]",
        "ticketOptionName": "[{\\"ar\\":\\"مؤمنة\\"},{\\"en\\":\\"Company\\"}]"
      }
    ]
  }
}
''');

    final record = records.single;
    expect(record.creationDateLabel, '2025-12-31');
    expect(record.istemaraPrinted, isTrue);
    expect(record.printStatus, isTrue);
    expect(record.statusLabel('ar'), 'معتمد');
    expect(record.destinationLabel('en'), 'Britain');

    final line = record.primaryLine!;
    expect(line.startDate, DateTime(2026, 1, 31));
    expect(line.endDate, DateTime(2026, 2, 7));
    expect(line.days, 8);
    expect(line.notes, '');
  });

  test('returns null table flags when the payload omits them', () {
    final records = parseGfsaTravelLines('''
{
  "result": {
    "totalCount": 1,
    "items": [
      {
        "hrTravelTxlines": [],
        "requestNumber": 9995,
        "creationTime": "2024-11-14T08:38:59.5325901"
      }
    ]
  }
}
''');

    final record = records.single;
    expect(record.primaryLine, isNull);
    expect(record.creationDateLabel, '2024-11-14');
    expect(record.istemaraPrinted, isNull);
    expect(record.printStatus, isNull);
  });
}
