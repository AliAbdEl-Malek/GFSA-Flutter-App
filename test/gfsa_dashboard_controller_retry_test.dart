import 'dart:io';
import 'dart:convert';

import 'package:Logix_app/Constants.dart';
import 'package:Logix_app/controller/gfsa_api_client.dart';
import 'package:Logix_app/controller/gfsa_dashboard_controller.dart';
import 'package:Logix_app/controller/gfsa_users_controller.dart';
import 'package:Logix_app/model/gfsa_user_extension.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';


class _FakeDashboardClient extends GfsaApiClient {
  _FakeDashboardClient({
    required this.failuresBeforeSuccess,
    this.response,
  });

  final int failuresBeforeSuccess;
  final Map<String, dynamic>? response;
  Map<String, String>? lastQuery;
  int attempts = 0;

  @override
  Future<Map<String, dynamic>?> getJson(
    String path, {
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    attempts++;
    lastQuery = query;
    if (attempts <= failuresBeforeSuccess) {
      throw const GfsaApiException(500, 'temporary failure');
    }

    return response ??
        {
          'result': {
            'totalTravelDaysBal': 0,
            'basicData': const [
              {
                'hrEmployeeId': 2314550,
                'userId': 1678,
                'employeeNumber': '1102605',
                'empName': 'Majed',
              },
            ],
            'vacationData': null,
            'attendanceData': const [],
            'travelData': const [],
          },
        };
  }
}

class _FakeUsersController extends GfsaUsersController {
  _FakeUsersController() {
    users.assignAll(
      const [
        GfsaUserExtension(
          userId: 1678,
          employeeId: 2314550,
          empCode: '1102605',
          arabicName: 'Majed',
          englishName: 'Majed',
        ),
      ],
    );
  }

  @override
  void loadCachedUsers() {}

  @override
  Future<void> refreshUsersCache() async {}
}

class _OfflineUsersController extends GfsaUsersController {
  @override
  void loadCachedUsers() {}

  @override
  Future<void> refreshUsersCache() async {
    throw const GfsaApiException(500, 'users offline');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('gfsa_dashboard_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      channel,
      (call) async => tempDir.path,
    );
    await GetStorage.init();
  });

  setUp(() async {
    await stg.erase();
    await storeAuthToken('token');
    await stg.write(usernameStg, '1102605');
  });

  tearDownAll(() async {
    // GetStorage may flush queued writes after a test body completes. Keep the
    // mocked path_provider channel alive for the isolate lifetime.
  });

  test('retries dashboard load before succeeding', () async {
    final client = _FakeDashboardClient(failuresBeforeSuccess: 2);
    final controller = GfsaDashboardController(
      client: client,
      usersController: _FakeUsersController(),
    );

    await controller.loadDashboard();

    expect(client.attempts, 3);
    expect(client.lastQuery?['EmployeeCode'], '1102605');
    expect(controller.errorMessage.value, isEmpty);
    expect(controller.dashboard.value, isNotNull);
    expect(controller.isLoading.value, isFalse);
  });

  test('reuses cached dashboard data without calling the service again',
      () async {
    final client = _FakeDashboardClient(failuresBeforeSuccess: 0);
    final controller = GfsaDashboardController(
      client: client,
      usersController: _FakeUsersController(),
    );

    await controller.loadDashboard();
    expect(client.attempts, 1);

    await controller.loadDashboard();

    expect(client.attempts, 1);
    expect(controller.errorMessage.value, isEmpty);
    expect(controller.dashboard.value, isNotNull);
    expect(controller.isLoading.value, isFalse);
  });

  test('uses cached dashboard after app restart before refreshing users',
      () async {
    await stg.write(
      gfsaDashboardCacheStg,
      jsonEncode({
        'result': {
          'totalTravelDaysBal': 0,
          'basicData': const [
            {
              'hrEmployeeId': 2314550,
              'userId': 1678,
              'empName': 'Majed',
            },
          ],
          'vacationData': null,
          'attendanceData': const [],
          'travelData': const [],
        },
      }),
    );
    await stg.write(gfsaDashboardCacheIdentityStg, '1102605|1678');

    final client = _FakeDashboardClient(failuresBeforeSuccess: 0);
    final controller = GfsaDashboardController(
      client: client,
      usersController: _OfflineUsersController(),
    );

    await controller.loadDashboard();

    expect(client.attempts, 0);
    expect(controller.errorMessage.value, isEmpty);
    expect(controller.dashboard.value, isNotNull);
    expect(stg.read('hrEmployeeId'), '2314550');
    expect(stg.read(gfsaUserIdStg), '1678');
  });

  test('uses legacy weak cache after app restart and normalizes identity',
      () async {
    await stg.write('hrEmployeeId', '2314550');
    await stg.write(gfsaUserIdStg, '1678');
    await stg.write(
      gfsaDashboardCacheStg,
      jsonEncode({
        'result': {
          'totalTravelDaysBal': 0,
          'basicData': const [
            {
              'hrEmployeeId': 2314550,
              'userId': 1678,
              'employeeNumber': '1102605',
              'empName': 'Majed',
            },
          ],
          'vacationData': null,
          'attendanceData': const [],
          'travelData': const [],
        },
      }),
    );
    await stg.write(gfsaDashboardCacheIdentityStg, '1102605|1678');

    final client = _FakeDashboardClient(failuresBeforeSuccess: 0);
    final controller = GfsaDashboardController(
      client: client,
      usersController: _OfflineUsersController(),
    );

    await controller.loadDashboard();

    expect(client.attempts, 0);
    expect(controller.errorMessage.value, isEmpty);
    expect(controller.dashboard.value, isNotNull);
    expect(stg.read(gfsaDashboardCacheIdentityStg), '1102605|1678');
  });

  test('stores dashboard cache with identifiers returned by the service',
      () async {
    final client = _FakeDashboardClient(
      failuresBeforeSuccess: 0,
      response: {
        'result': {
          'totalTravelDaysBal': 0,
          'basicData': const [
            {
              'hrEmployeeId': 2314550,
              'userId': 1678,
              'employeeNumber': '1102605',
              'empName': 'Majed',
            },
          ],
          'vacationData': null,
          'attendanceData': const [],
          'travelData': const [],
        },
      },
    );
    final controller = GfsaDashboardController(
      client: client,
      usersController: _OfflineUsersController(),
    );

    await controller.loadDashboard();

    expect(client.attempts, 1);
    expect(stg.read('hrEmployeeId'), '2314550');
    expect(stg.read(gfsaUserIdStg), '1678');
    expect(stg.read(saveId), '1102605');
    expect(stg.read(gfsaDashboardCacheIdentityStg), '1102605|1678');
  });

  test('does not overwrite cached dashboard with an empty service response',
      () async {
    await stg.write('hrEmployeeId', '2314550');
    await stg.write(gfsaUserIdStg, '1678');
    final cachedPayload = jsonEncode({
      'result': {
        'totalTravelDaysBal': 0,
        'basicData': const [
          {
            'hrEmployeeId': 2314550,
            'userId': 1678,
            'employeeNumber': '1102605',
            'empName': 'Majed',
          },
        ],
        'vacationData': null,
        'attendanceData': const [],
        'travelData': const [],
      },
    });
    await stg.write(gfsaDashboardCacheStg, cachedPayload);
    await stg.write(gfsaDashboardCacheIdentityStg, '2314550|1678');

    final client = _FakeDashboardClient(
      failuresBeforeSuccess: 0,
      response: {
        'result': {
          'totalTravelDaysBal': 0,
          'basicData': const [],
          'vacationData': null,
          'attendanceData': const [],
          'travelData': const [],
        },
      },
    );
    final controller = GfsaDashboardController(
      client: client,
      usersController: _OfflineUsersController(),
    );

    await controller.refreshDashboard();

    expect(client.attempts, 1);
    expect(controller.errorMessage.value, isEmpty);
    expect(controller.dashboard.value?.hasContent, isTrue);
    expect(stg.read(gfsaDashboardCacheStg), cachedPayload);
  });

  test('continues dashboard request when users refresh fails', () async {
    final client = _FakeDashboardClient(failuresBeforeSuccess: 0);
    final controller = GfsaDashboardController(
      client: client,
      usersController: _OfflineUsersController(),
    );

    await controller.loadDashboard();

    expect(client.attempts, 1);
    expect(controller.errorMessage.value, isEmpty);
    expect(controller.dashboard.value, isNotNull);
  });
}
