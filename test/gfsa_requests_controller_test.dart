import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/controller/gfsa_requests_controller.dart';

void main() {
  test('parses GFSA HRMS lower camel case request fields', () {
    final item = GfsaRequestSummaryItem.fromJson({
      '@category': 'hrExemptionRequests',
      'id': 277881,
      'statusId': 31,
      'statusName': '[{"ar":"معلقة  "},{"en":"Pending"}]',
      'creationDate': '2026-05-19T00:00:00',
      'vacationEmployeeName':
          '[{"ar":"بندر بن صالح بن درويش الشهري"},{"en":"Bandar Al-Shahri"}]',
      'organizationUnitName':
          '[{"ar":"إدارة خدمات تقنية المعلومات"},{"en":"Information Technology Services"}]',
    });

    expect(item.title, 'طلب استئذان');
    expect(item.status, 'معلقة');
    expect(item.subtitle, 'بندر بن صالح بن درويش الشهري');
    expect(item.dateText, '19/05/2026');
    expect(item.referenceText, '277881');
  });

  test('keeps incoming pending HRMS requests in the pending bucket', () {
    final item = GfsaRequestSummaryItem.fromJson({
      '@category': 'ticketRequests',
      'id': 29163,
      'statusId': 37,
      'statusName': '[{"ar":"معلقة  "},{"en":"Pending"}]',
      'creationDate': '2026-05-20T00:00:00',
      'vacationEmployeeName':
          '[{"ar":"عبدالله بن عيسي عبدالله البشري"},{"en":"Abdallah Albshri"}]',
    });

    expect(item.matchesFilter(GfsaRequestStatusFilter.pending), isTrue);
    expect(item.matchesFilter(GfsaRequestStatusFilter.accepted), isFalse);
    expect(item.matchesFilter(GfsaRequestStatusFilter.refused), isFalse);
  });

  test('does not count signed done outgoing rows as pending', () {
    final item = GfsaRequestSummaryItem.fromJson({
      '@category': 'hrSignedOvertimeRequets',
      'id': 30476,
      'typeId': 0,
      'statusId': 10,
      'statusName': '[{"ar":"معتمد"},{"en":"Done"}]',
      'creationDate': '2025-12-18T00:00:00',
      'assignedTo': 1204,
    });

    expect(item.title, 'عمل إضافي');
    expect(item.status, 'معتمد');
    expect(item.matchesFilter(GfsaRequestStatusFilter.pending), isFalse);
    expect(item.matchesFilter(GfsaRequestStatusFilter.accepted), isTrue);
  });

  test('extracts vacation id for the vacation detail page', () {
    final item = GfsaRequestSummaryItem.fromJson({
      '@category': 'hrVacation_SauidRequets',
      'id': 497520,
      'statusId': 10,
      'statusName': '[{"ar":"معتمد"},{"en":"Done"}]',
      'creationDate': '2026-05-23T00:00:00',
      'vacationEmployeeName':
          '[{"ar":"ماجد بن عبدالله الحربي"},{"en":"Majed Al-Harbi"}]',
    });

    expect(item.vacationId, 497520);
    expect(item.canViewVacationDetails, isTrue);
  });

  test('marks exemption rows as viewable in the exemption detail page', () {
    final item = GfsaRequestSummaryItem.fromJson({
      '@category': 'hrExemptionRequests',
      'id': 277979,
      'statusId': 4,
      'statusName': '[{"ar":"موافقة"},{"en":"Accepted"}]',
      'creationDate': '2026-05-21T12:49:40',
      'vacationEmployeeName':
          '[{"ar":"بندر بن صالح بن درويش الشهري"},{"en":"Bandar Al-Shahri"}]',
    });

    expect(item.requestId, 277979);
    expect(item.isExemptionRequest, isTrue);
    expect(item.canViewExemptionDetails, isTrue);
  });
}
