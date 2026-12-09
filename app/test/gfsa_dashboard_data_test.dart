import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_dashboard_data.dart';

void main() {
  test('parses dashboard statistics data into readable sections', () {
    const payload = {
      'result': {
        'totalTravelDaysBal': 0,
        'basicData': [
          {
            'employeeId': '2314550',
            'employeeNumber': '1102605',
            'empName':
                '[{"ar":"ماجد بن عبدالله بن فلاح العمري الحربي"},{"en":"Majed bin Abdullah bin Falah Al-Omari Al-Harbi"}]',
            'branchName': '[{"ar":"الإدارة العامة"},{"en":"Head Quarters"}]',
            'department':
                '[{"ar":"إدارة خدمات تقنية المعلومات"},{"en":"Information Technology Services"}]',
            'mobileNo': '0534001688',
            'natcode': '11',
            'nationalId': '1083714855',
            'workEmail': 'm.alharbi@gfsa.gov.sa',
            'sectorName':
                '[{"ar":"الشؤون التقنية"},{"en":"Technical Affairs"}]',
            'jobTitle':
                '[{"ar":"مدير إدارة خدمات تقنية المعلومات"},{"en":"Director, IT Services"}]',
            'rank': '',
            'degree': 'B1-11',
            'bankName': '[{"ar":"بنك الجزيرة"},{"en":"Bank AlJazira"}]',
            'iban': 'SA1460100003082285893001',
            'roleName': '[{"ar":"المشرفين"},{"en":"Supervisors"}]',
            'joinDate': '2019-05-23T00:00:00',
            'salary': '15718.75',
            'transportation': '1571.88',
            'deduction': '',
            'otherAllowance': '3929.69',
            'insuranceAllowance': '',
            'totalSalary': '21220.31',
            'gosiRate': '9.75',
            'netSalary': '18604.6',
            'communicationAllowance': '300.00',
            'aD_DED_GOSI': '1915.72',
            'aD_DED_PensionDeduction': '0',
            'aD_DED_RealEstateFundDeduction': '0',
            'aD_DED_SaudiCreditSavingsBank': '1000',
          }
        ],
        'historyData': null,
        'qualificationData': null,
        'vacationData': {
          'id': null,
          'employeeCode': null,
          'emp_name': null,
          'join_dt': '2026-01-01',
          'department': null,
          'annualBalance': '19',
          'casualBlance': null,
          'newBalanceannual': null,
          'prvBalanceannual': null,
          'oneDayBalanceannual': null,
          'remainingShortVacationBalance': 8,
          'usedMedicalVacationDays': 0,
        },
        'attendanceData': [
          {
            'employeeNumber': '1102605',
            'dayName': 'Monday',
            'todaysDate': '2026-05-18T00:00:00',
            'entryTime': '',
            'exitTime': '',
            'lateHoursMonthly': '',
            'absentDaysCount': '',
          }
        ],
        'travelData': [
          {
            'employee_cd': 1102605,
            'traveltype': '[{"ar":"خارجي"},{"en":"Foreign"}]',
            'trDestination': '[{"ar":"بريطانيا"},{"en":"Britain"}]',
            'period': 8,
            'trvAllowance': '0',
            'trvTrans': '0',
            'trvTicketValue': '0',
            'travelByOption': 0,
            'startDate': '2026-01-31T00:00:00',
            'endDate': '2026-02-07T00:00:00',
            'internaltrv': 0,
            'externaltrv': 0,
            'trvbalance': 90,
          }
        ],
        'vacationStatusCount': null,
        'overtimeStatusCount': null,
        'travelStatusCount': null,
        'exemptionStatusCount': null,
        'delegationStatusCount': null,
        'deductionQararStatusCount': null,
        'ticketStatusCount': null,
        'resignationStatusCount': null,
        'jobOfferStatusCount': null,
        'salaryCertificateStatusCount': null,
      },
      'targetUrl': null,
      'success': true,
      'error': null,
      'unAuthorizedRequest': false,
      '__abp': true,
    };

    final dashboard = GfsaDashboardData.fromJson(
        payload as Map<String, dynamic>,
        locale: 'ar');

    expect(dashboard.totalTravelDaysBal, '0');
    expect(dashboard.counters, hasLength(10));
    expect(
      dashboard.counters
          .firstWhere((counter) => counter.label == 'طلبات الإجازة')
          .value,
      '0',
    );
    expect(
      dashboard.sections.map((section) => section.title),
      [
        'البيانات الأساسية',
        'الإجازات',
        'الحضور',
        'السفر',
      ],
    );

    final basic = dashboard.sections.first.records.first;
    expect(basic.title, contains('ماجد بن عبدالله بن فلاح العمري الحربي'));
    expect(dashboard.basicValueForKeys(const ['employeeId']), '2314550');
    expect(
      basic.fields.any((field) => field.key == 'employeeId'),
      isFalse,
    );
    expect(
      basic.fields.any((field) =>
          field.label == 'اسم البنك' && field.value == 'بنك الجزيرة'),
      isTrue,
    );
    expect(
      basic.fields.any(
        (field) =>
            field.label == 'تاريخ المباشرة' && field.value == '01/01/2026',
      ),
      isTrue,
    );
    expect(
      dashboard.employeeCardFields.map((field) => field.label),
      containsAll([
        'رقم الموظف',
        'رقم الهوية',
        'الفرع',
        'الإدارة',
        'رقم الجوال',
      ]),
    );
    expect(
      dashboard.employeeCardFields.any(
        (field) => field.key == 'nationalId' && field.value == '1083714855',
      ),
      isTrue,
    );
    expect(
      dashboard.employeeCardFields.any(
        (field) => field.key == 'mobileNo' && field.value == '0534001688',
      ),
      isTrue,
    );
    expect(
      dashboard.employeeCardFields.any(
        (field) =>
            field.label == 'البريد الإلكتروني' &&
            field.value == 'm.alharbi@gfsa.gov.sa',
      ),
      isTrue,
    );

    final vacation = dashboard.sections[1].records.first;
    expect(
      vacation.fields.any(
        (field) => field.label == 'رصيد الإجازة السنوية' && field.value == '19',
      ),
      isTrue,
    );

    final attendance = dashboard.sections[2].records.first;
    expect(attendance.title, contains('الاثنين'));

    final travel = dashboard.sections[3].records.first;
    expect(travel.title, contains('خارجي'));
    expect(travel.title, contains('بريطانيا'));
  });

  test('shows exit time when entry time is missing', () {
    const payload = {
      'result': {
        'totalTravelDaysBal': 0,
        'basicData': const [],
        'vacationData': null,
        'attendanceData': [
          {
            'employeeNumber': '1102605',
            'dayName': 'Saturday',
            'todaysDate': '2026-05-23T00:00:00',
            'entryTime': '',
            'exitTime': '2026-05-23T16:10:00',
            'lateHoursMonthly': '',
            'absentDaysCount': '',
          }
        ],
        'travelData': const [],
      },
    };

    final dashboard = GfsaDashboardData.fromJson(
      payload as Map<String, dynamic>,
      locale: 'en',
    );

    expect(dashboard.todayEntryTime, isNull);
    expect(dashboard.todayExitTime, '23/05/2026 • 16:10');
    expect(dashboard.todayAttendanceTime?.labelKey, 'Exit time');
    expect(dashboard.todayAttendanceTime?.value, '23/05/2026 • 16:10');
  });

  test('shows the home attendance chip only when both punches exist', () {
    const payload = {
      'result': {
        'totalTravelDaysBal': 0,
        'basicData': const [],
        'vacationData': null,
        'attendanceData': [
          {
            'employeeNumber': '1102605',
            'dayName': 'Saturday',
            'todaysDate': '2026-05-23T00:00:00',
            'entryTime': '2026-05-23T08:04:00',
            'exitTime': '2026-05-23T16:10:00',
            'lateHoursMonthly': '',
            'absentDaysCount': '',
          }
        ],
        'travelData': const [],
      },
    };

    final dashboard = GfsaDashboardData.fromJson(
      payload as Map<String, dynamic>,
      locale: 'en',
    );

    expect(dashboard.todayAttendanceTime?.labelKey, 'Entry time');
    expect(dashboard.todayAttendanceTime?.value, '23/05/2026 • 08:04');
  });
}
