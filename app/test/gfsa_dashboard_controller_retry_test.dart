import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_dashboard_controller.dart';
import 'package:logix_app/controller/gfsa_users_controller.dart';
import 'package:logix_app/model/gfsa_user_extension.dart';

class _FakeDashboardClient extends GfsaApiClient {
  _FakeDashboardClient({required this.failuresBeforeSuccess});

  final int failuresBeforeSuccess;
  int attempts = 0;

  @override
  Future<Map<String, dynamic>?> getJson(
    String path, {
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    attempts++;
    if (attempts <= failuresBeforeSuccess) {
      throw const GfsaApiException(500, 'temporary failure');
    }

    return {
      'result': {
        'totalTravelDaysBal': 0,
        'basicData': const [],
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
}
