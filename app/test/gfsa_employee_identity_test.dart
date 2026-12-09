import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/model/gfsa_employee_identity.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

void main() {
  test('resolveGfsaEmployeeId returns the direct profile employee id first',
      () {
    final resolved = resolveGfsaEmployeeId(
      profileEmpId: '12345',
      loginUserName: 'any-login',
      users: const [],
    );

    expect(resolved, '12345');
  });

  test('resolveGfsaEmployeeId can prefer GFSA user employee mapping', () {
    final resolved = resolveGfsaEmployeeId(
      profileEmpId: '9997719',
      loginUserName: '9997719',
      users: const [
        GfsaUserExtension(
          userId: 2018,
          employeeId: 2314550,
          empCode: '9997719',
        ),
      ],
      preferUserMapping: true,
    );

    expect(resolved, '2314550');
  });

  test(
      'resolveGfsaEmployeeId uses fallback identifiers when profile id is empty',
      () {
    final resolved = resolveGfsaEmployeeId(
      profileEmpId: '',
      loginUserName: '',
      fallbackIdentifiers: const ['E123'],
      users: const [
        GfsaUserExtension(
          userId: 11,
          employeeId: 222,
          empCode: 'E123',
          arabicName: 'موظف',
          englishName: 'Employee',
        ),
      ],
    );

    expect(resolved, '222');
  });
}
