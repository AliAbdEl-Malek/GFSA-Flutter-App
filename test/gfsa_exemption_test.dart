import 'package:flutter_test/flutter_test.dart';
import 'package:Logix_app/model/gfsa_exemption.dart';

void main() {
  test('builds GFSA exemption validation uri with date and time params', () {
    final uri = buildGfsaExemptionValidationUri(
      employeeCode: '1102418',
      startDate: DateTime(2026, 5, 5),
      endDate: DateTime(2026, 5, 5),
      startTime: '07:00',
      endTime: '09:04',
    );

    expect(uri.scheme, 'https');
    expect(uri.host, gfsaErpApiHost);
    expect(uri.path, gfsaExemptionValidationPath);
    expect(uri.queryParameters['empcd'], '1102418');
    expect(uri.queryParameters['sdate'], '2026/05/05');
    expect(uri.queryParameters['edate'], '2026/05/05');
    expect(uri.queryParameters['Stime'], '07:00');
    expect(uri.queryParameters['Etime'], '09:04');
  });

  test('builds GFSA exemption submit body with derived day count', () {
    final body = buildGfsaExemptionSubmitBody(
      requestorId: 1678,
      employeeCode: '1102418',
      orgUnitId: 10497,
      subjectId: 6,
      reason: 'test test',
      startDate: DateTime(2026, 5, 5),
      endDate: DateTime(2026, 5, 5),
      startTime: '07:00',
      endTime: '09:04',
      rootUnitId: 10037,
    );

    expect(body['requestorId'], 1678);
    expect(body['userId'], '1102418');
    expect(body['orgUnitId'], 10497);
    expect(body['subject'], 6);
    expect(body['reason'], 'test test');
    expect(body['sDate'], '2026/05/05');
    expect(body['eDate'], '2026/05/05');
    expect(body['sTime'], '07:00');
    expect(body['eTime'], '09:04');
    expect(body['noDays'], 1);
    expect(body['status'], 1);
    expect(body['creatorUnitId'], 10497);
    expect(body['rootUnitId'], 10037);
    expect(body['assignedTo'], 1678);
  });

  test('counts exemption days inclusively', () {
    expect(
      calculateGfsaExemptionDays(
        DateTime(2026, 5, 5),
        DateTime(2026, 5, 5),
      ),
      1,
    );
    expect(
      calculateGfsaExemptionDays(
        DateTime(2026, 5, 5),
        DateTime(2026, 5, 7),
      ),
      3,
    );
  });

  test('validates required fields, dates and working hours', () {
    expect(
      validateGfsaExemptionInput(
        subject: '6',
        reason: 'medical appointment',
        startDate: DateTime(2026, 5, 5),
        endDate: DateTime(2026, 5, 5),
        startMinutes: 7 * 60,
        endMinutes: 9 * 60 + 4,
      ),
      isNull,
    );

    expect(
      validateGfsaExemptionInput(
        subject: '6',
        reason: 'medical appointment',
        startDate: DateTime(2026, 5, 6),
        endDate: DateTime(2026, 5, 5),
        startMinutes: 7 * 60,
        endMinutes: 9 * 60 + 4,
      ),
      'End date must not be before start date',
    );

    expect(
      validateGfsaExemptionInput(
        subject: '6',
        reason: 'medical appointment',
        startDate: DateTime(2026, 5, 5),
        endDate: DateTime(2026, 5, 5),
        startMinutes: 10 * 60,
        endMinutes: 9 * 60,
      ),
      'End time must be after start time',
    );

    expect(
      validateGfsaExemptionInput(
        subject: '6',
        reason: 'medical appointment',
        startDate: DateTime(2026, 5, 5),
        endDate: DateTime(2026, 5, 5),
        startMinutes: 6 * 60,
        endMinutes: 9 * 60,
      ),
      'Exemption must be within working hours (07:00 - 18:00)',
    );

    expect(
      validateGfsaExemptionInput(
        subject: '6',
        reason: '   ',
        startDate: DateTime(2026, 5, 5),
        endDate: DateTime(2026, 5, 5),
        startMinutes: 7 * 60,
        endMinutes: 9 * 60 + 4,
      ),
      'Please complete required fields',
    );
  });
}
