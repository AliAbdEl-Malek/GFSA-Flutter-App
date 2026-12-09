import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

void main() {
  test('parses FindUsersExtenstion users from nested ABP result', () {
    final users = parseGfsaUserExtensions({
      'result': {
        'result': {
          'items': [
            {
              'id': 1678,
              'hrEmployeeId': 2314550,
              'userName': '1102605',
              'name': 'محمد الحربي',
              'name2': 'Mohammed Alharbi',
            }
          ],
          'totalCount': 1,
        },
      },
      '__abp': true,
    });

    expect(users, hasLength(1));
    expect(users.first.userId, 1678);
    expect(users.first.employeeId, 2314550);
    expect(users.first.empCode, '1102605');
    expect(users.first.arabicName, 'محمد الحربي');
    expect(users.first.englishName, 'Mohammed Alharbi');
    expect(users.first.displayName(true), 'محمد الحربي');
    expect(users.first.displayName(false), 'Mohammed Alharbi');
  });

  test('parses FindUsersExtenstion users from data result', () {
    final users = parseGfsaUserExtensions({
      'result': {
        'data': [
          {
            'UserId': 1649,
            'EmployeeId': '2314551',
            'EmployeeCode': '1102606',
          }
        ],
      },
    });

    expect(users, hasLength(1));
    expect(users.first.userId, 1649);
    expect(users.first.employeeId, 2314551);
    expect(users.first.empCode, '1102606');
  });

  test('parses organization, username and email from user payload', () {
    final users = parseGfsaUserExtensions({
      'result': {
        'items': [
          {
            'OrganizationName': 'Information Technology',
            'userName': 'it.user',
            'Email': 'it@example.com',
          }
        ],
      },
    });

    expect(users, hasLength(1));
    expect(users.first.organizationName, 'Information Technology');
    expect(users.first.username, 'it.user');
    expect(users.first.email, 'it@example.com');
  });

  test('localizes json encoded organization values', () {
    final users = parseGfsaUserExtensions({
      'result': {
        'items': [
          {
            'OrganizationName':
                '[{"en":"Institutional resources"},{"ar":"قطاع الموارد المؤسسية"}]',
            'DepartmentName':
                '[{"en":"Technical Affairs"},{"ar":"قطاع الشؤون التقنية"}]',
            'Email': 'it@example.com',
          }
        ],
      },
    });

    expect(users, hasLength(1));
    expect(users.first.organizationName, 'قطاع الموارد المؤسسية');
    expect(users.first.departmentName, 'قطاع الشؤون التقنية');
  });

  test('does not use internal user id as display name fallback', () {
    const user = GfsaUserExtension(userId: 1678, employeeId: 2314550);

    expect(user.displayName(true), '');
    expect(user.displayName(false), '');
  });
}
