import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_ticket.dart';

void main() {
  test('builds GFSA tickets URI with pagination parameters', () {
    final uri = buildGfsaTicketsListUri(maxResultCount: 25, skipCount: 50);

    expect(uri.scheme, 'https');
    expect(uri.host, 'stg-erp.gfsa.gov.sa');
    expect(uri.path, gfsaTicketsListPath);
    expect(uri.queryParameters['maxResultCount'], '25');
    expect(uri.queryParameters['skipCount'], '50');
  });

  test('uses admin tickets endpoint only for org 10042', () {
    final normal = buildGfsaTicketsListUri(orgId: 10041);
    final admin = buildGfsaTicketsListUri(orgId: 10042);

    expect(normal.path, gfsaTicketsListPath);
    expect(admin.path, gfsaTicketsListAdminPath);
  });

  test('uses the dashboard endpoint for the special employee codes', () {
    expect(
      shouldUseGfsaTicketsDashboard(profileEmpCode: '1101190'),
      isTrue,
    );
    expect(
      shouldUseGfsaTicketsDashboard(loginUserName: '1102605'),
      isTrue,
    );
    expect(
      shouldUseGfsaTicketsDashboard(profileEmpCode: '9997719'),
      isTrue,
    );
    expect(
      shouldUseGfsaTicketsDashboard(profileEmpCode: '12345'),
      isFalse,
    );
  });

  test('builds the dashboard uri for the new tickets page', () {
    final uri = buildGfsaTicketsDashboardUri();

    expect(uri.scheme, 'https');
    expect(uri.host, 'stg-erp.gfsa.gov.sa');
    expect(uri.path, gfsaTicketsDashboardPath);
  });

  test('parses ticket records from ABP result items and hides zero values', () {
    final records = parseGfsaTickets('''
{
  "result": {
    "items": [
      {
        "ticketNo": "T-1001",
        "subject": "Printer issue",
        "status": "Open",
        "priority": 0,
        "requesterName": "Ali Salem"
      }
    ],
    "totalCount": 1
  },
  "success": true
}
''');

    expect(records, hasLength(1));
    expect(records.first.title, 'Printer issue');
    expect(records.first.statusLabel, 'Open');
    expect(records.first.displayEntries.map((entry) => entry.key), [
      'subject',
      'requesterName',
    ]);
  });

  test('prefers english localized ticket values when locale is en', () {
    final records = parseGfsaTickets(
      '''
{
  "result": {
    "items": [
      {
        "ticketNo": "T-3003",
        "subject": "خدمة الشبكة",
        "subject2": "Network service",
        "statusName": "مفتوح",
        "statusName2": "Open"
      }
    ],
    "totalCount": 1
  }
}
''',
      locale: 'en',
    );

    expect(records, hasLength(1));
    expect(records.first.title, 'Network service');
    expect(records.first.statusLabel, 'Open');
    expect(records.first.displayEntries.map((entry) => entry.key), [
      'subject2',
    ]);
  });

  test('prefers arabic localized ticket values when locale is ar', () {
    final records = parseGfsaTickets(
      '''
{
  "result": {
    "items": [
      {
        "ticketNo": "T-4004",
        "subject": "خدمة الشبكة",
        "subject2": "Network service",
        "statusName": "مفتوح",
        "statusName2": "Open"
      }
    ],
    "totalCount": 1
  }
}
''',
      locale: 'ar',
    );

    expect(records, hasLength(1));
    expect(records.first.title, 'خدمة الشبكة');
    expect(records.first.statusLabel, 'مفتوح');
    expect(records.first.displayEntries.map((entry) => entry.key), [
      'subject',
    ]);
  });

  test('formats ticket title and friendly labels for the card view', () {
    final record = GfsaTicketRecord({
      'ticketNumber': 1778493643,
      'requestedFromName':
          '[{"ar":"إدارة البنية المؤسسية"},{"en":"Institutional structure"}]',
      'itServiceName': '[{"en":"Issue"},{"ar":"اذكر السبب"}]',
    }, locale: 'ar');

    expect(record.title, 'تذكرة #1778493643');
    expect(record.ticketReferenceLabel, 'تذكرة #1778493643');
    expect(record.labelForKey('requestedFromName'), 'الجهة المحولة من');
    expect(record.labelForKey('itServiceName'), 'اسم الخدمة');
  });

  test('translates branch and user labels in Arabic ticket cards', () {
    final record = GfsaTicketRecord({}, locale: 'ar');

    expect(record.labelForKey('requestedBranchFromName'), 'الفرع المحول منه');
    expect(record.labelForKey('requestedBranchToName'), 'الفرع المحول إليه');
    expect(record.labelForKey('userName'), 'رقم المستخدم');
  });

  test('translates mixed-case ticket labels in Arabic ticket cards', () {
    final record = GfsaTicketRecord({}, locale: 'ar');

    expect(
      record.labelForKey('Requested Branch From Name'),
      'الفرع المحول منه',
    );
    expect(
      record.labelForKey('Requested Branch To Name'),
      'الفرع المحول إليه',
    );
  });

  test('hides deputy, user, and org metadata fields from ticket cards', () {
    final record = GfsaTicketRecord({
      'Requested Branch From Name': 'الإدارة العامة',
      'User Name': '1500273',
      'Deputy Id': '42',
      'User Id': '99',
      'Org Id': '11',
      'Org Type': 'Branch',
      'subject': 'Need support',
    });

    expect(
      record.displayEntries.map((entry) => entry.key),
      ['subject', 'Requested Branch From Name'],
    );
  });

  test('translates sent to employee status in Arabic ticket cards', () {
    final record = GfsaTicketRecord({
      'statusName': 'Sent to Employee',
    }, locale: 'ar');

    expect(record.statusLabel, 'مرسلة إلى الموظف');
  });

  test('parses ticket records from nested ABP result result items', () {
    final records = parseGfsaTickets('''
{
  "result": {
    "result": {
      "items": [
        {
          "ticketNo": "T-2002",
          "subject": "VPN access",
          "isClosed": false
        }
      ],
      "totalCount": 1
    }
  },
  "__abp": true
}
''');

    expect(records, hasLength(1));
    expect(records.first.title, 'VPN access');
    expect(records.first.fields['ticketNo'], 'T-2002');
  });

  test('parses ticket total count from nested ABP result result', () {
    final total = parseGfsaTicketsTotalCount('''
{
  "result": {
    "result": {
      "items": [],
      "totalCount": 37
    }
  },
  "__abp": true
}
''');

    expect(total, 37);
  });

  test('treats closed flag as closed ticket', () {
    final record = GfsaTicketRecord({
      'subject': 'Password reset',
      'isClosed': true,
    });

    expect(record.isClosed, isTrue);
    expect(record.statusLabel, 'Closed');
  });

  test('parses dashboard sections and metric labels from the new service', () {
    final sections = parseGfsaTicketsDashboard(
      '''
{
  "result": [
    {
      "totalCount": 15,
      "items": [
        {
          "assignedToName": "[{\\"ar\\":\\"ميرزا ابراهيم علي بيج\\"},{\\"en\\":\\"Mirza Ibrahim Ali Baig\\"}]",
          "referenceId": 6
        }
      ]
    },
    {
      "totalCount": 14318,
      "items": [
        {
          "categoryName": "[{\\"en\\":\\"Accessories\\"},{\\"ar\\":\\"مستلزمات\\"}]",
          "referenceId": 5914
        }
      ]
    }
  ]
}
''',
      locale: 'ar',
    );

    expect(sections, hasLength(2));
    expect(sections.first.totalCount, 15);
    expect(sections.first.isPeopleSection, isTrue);
    expect(sections.first.items.first.title, 'ميرزا ابراهيم علي بيج');
    expect(sections.first.items.first.dashboardMetricLabel, '6');
    expect(sections.last.totalCount, 14318);
    expect(sections.last.isCategorySection, isTrue);
    expect(sections.last.items.first.title, 'مستلزمات');
    expect(sections.last.items.first.dashboardMetricLabel, '5914');
  });

  test('does not fall back to Ticket #0 for sparse records', () {
    final record = GfsaTicketRecord({
      'ticketNumber': 0,
    });

    expect(record.title, 'Ticket');
  });
}
