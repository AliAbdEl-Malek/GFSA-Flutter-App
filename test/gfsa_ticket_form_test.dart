import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_ticket_form.dart';

void main() {
  test('builds the category lookup uri for ticket types', () {
    final uri = buildGfsaTicketCategoryLookupUri(categoryTypeId: 1);

    expect(uri.scheme, 'https');
    expect(uri.host, 'stg-erp.gfsa.gov.sa');
    expect(uri.path, gfsaTicketCategoryLookupPath);
    expect(uri.queryParameters['CategoryTypeId'], '1');
  });

  test('builds the it service lookup uri by category id', () {
    final uri = buildGfsaTicketServicesLookupUri(typeId: 18);

    expect(uri.scheme, 'https');
    expect(uri.host, 'stg-erp.gfsa.gov.sa');
    expect(uri.path, gfsaTicketServicesLookupPath);
    expect(uri.queryParameters['typeId'], '18');
  });

  test('builds the ticket create body with the expected payload keys', () {
    final body = buildGfsaTicketCreateBody(
      ticketNumber: 1779558204,
      description: 'test',
      requestedFrom: 10497,
      requestedTo: 10043,
      workflowStatusId: 1,
      creatorUnitId: 10497,
      rootUnitId: 10037,
      priorityId: 5,
      categoryId: 18,
      itServiceId: 18,
    );

    expect(body, {
      'ticketNumber': 1779558204,
      'description': 'test',
      'requestedFrom': 10497,
      'requestedTo': 10043,
      'workflowStatusId': 1,
      'creatorUnitId': 10497,
      'rootUnitId': 10037,
      'priorityId': 5,
      'categoryId': 18,
      'itServiceId': 18,
      'referenceId': 2,
    });
  });

  test('parses ticket lookups from ABP result items', () {
    final items = parseGfsaTicketLookupItems(
      '''
{
  "result": {
    "items": [
      {
        "id": 18,
        "displayName": "[{\\"ar\\":\\"الحضور\\"},{\\"en\\":\\"Attendance\\"}]"
      },
      {
        "id": 19,
        "displayName": "[{\\"ar\\":\\"الصيانة\\"},{\\"en\\":\\"Maintenance\\"}]"
      }
    ]
  }
}
''',
      locale: 'ar',
    );

    expect(items, hasLength(2));
    expect(items.first.id, 18);
    expect(items.first.name, 'الحضور');
    expect(items.last.name, 'الصيانة');
  });

  test('extracts success text from create responses', () {
    final message = parseGfsaTicketCreateResultText({
      'result': {
        'message': 'Created successfully',
      },
    });

    expect(message, 'Created successfully');
  });
}
