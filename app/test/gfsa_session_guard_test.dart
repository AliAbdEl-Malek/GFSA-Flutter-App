import 'package:flutter_test/flutter_test.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';

void main() {
  test('detects expired session from HTTP status', () {
    expect(isGfsaSessionExpired(statusCode: 401), isTrue);
    expect(isGfsaSessionExpired(statusCode: 403), isFalse);
    expect(isGfsaSessionExpired(statusCode: 200), isFalse);
  });

  test('detects ABP unauthorized payload with HTTP unauthorized status', () {
    expect(
      isGfsaSessionExpired(
        statusCode: 401,
        body: {
          'success': false,
          'unAuthorizedRequest': true,
          'error': null,
        },
      ),
      isTrue,
    );
  });

  test('does not logout for ABP permission denial without expired token signal',
      () {
    expect(
      isGfsaSessionExpired(
        statusCode: 200,
        body: {
          'success': false,
          'unAuthorizedRequest': true,
          'error': null,
        },
      ),
      isFalse,
    );
  });

  test('detects unauthorized JSON body text', () {
    expect(
      isGfsaSessionExpired(
        body: '{"success":false,"error":{"code":401,"message":"Unauthorized"}}',
      ),
      isTrue,
    );
  });

  test('detects protected API redirecting to login HTML', () {
    expect(
      isGfsaSessionExpired(
        statusCode: 200,
        body: '<html><body><form>Login</form></body></html>',
      ),
      isTrue,
    );
  });

  test('does not logout for valid empty result payloads', () {
    expect(
      isGfsaSessionExpired(
        statusCode: 200,
        body: {'result': [], 'success': true, 'unAuthorizedRequest': false},
      ),
      isFalse,
    );
  });

  test('displays employee profile failures as dashboard service', () {
    expect(
      gfsaSessionDisplayServiceName('employees/profile'),
      gfsaDashboardStatisticsServiceName,
    );
    expect(
      gfsaSessionDisplayServiceName(
        'https://api.example.test/api/v1/employees/profile',
      ),
      gfsaDashboardStatisticsServiceName,
    );
    expect(
      gfsaSessionDisplayServiceName('employees/calendar'),
      'employees/calendar',
    );
  });

  test('excludes dashboard service from session warning counter', () {
    expect(
      isGfsaSessionWarningExcludedService(
        'EssDashboard/GetDashboardStatisticsData',
      ),
      isTrue,
    );
    expect(
      isGfsaSessionWarningExcludedService(
        '/api/services/app/EssDashboard/GetDashboardStatisticsData',
      ),
      isTrue,
    );
    expect(
      isGfsaSessionWarningExcludedService('Direct_Ticket/Dashboard'),
      isFalse,
    );
  });
}
