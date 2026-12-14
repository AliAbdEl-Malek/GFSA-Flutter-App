import 'dart:io';

import 'package:Logix_app/Constants.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('logix_storage_test_');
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
  });

  tearDownAll(() async {
    // GetStorage may flush queued writes after a test body completes. Keep the
    // mocked path_provider channel alive for the isolate lifetime.
  });

  test('clearAuthToken keeps saved login data when biometrics is disabled',
      () async {
    await stg.write(token, 'access-token');
    await stg.write(usernameStg, '1102605');
    await stg.write(passwordStg, 'secret');
    await stg.write(signInTokenStg, 'sign-in-token');
    await stg.write(empNameStg, 'Old Name');
    await stg.write(saveId, '999');
    await stg.write(gfsaUsersCacheStg, '{"items":[]}');
    await stg.write(gfsaUserIdStg, '1678');
    await stg.write('hrEmployeeId', '2314550');
    await stg.write(
      gfsaDashboardCacheStg,
      '{"result":{"totalTravelDaysBal":0}}',
    );
    await stg.write(gfsaDashboardCacheAtStg, '2026-06-02T00:00:00.000Z');
    await stg.write(gfsaDashboardCacheIdentityStg, '2314550|1678');
    await stg.write(gfsaTicketsListCacheStg, '{"records":[]}');
    await stg.write(gfsaTicketsListCacheAtStg, '2026-06-02T00:00:00.000Z');
    await stg.write(gfsaTicketsListCacheIdentityStg, 'list|12345|12345');
    await stg.write(gfsaTicketsDashboardCacheStg, '{"result":[]}');
    await stg.write(
      gfsaTicketsDashboardCacheAtStg,
      '2026-06-02T00:00:00.000Z',
    );
    await stg.write(
      gfsaTicketsDashboardCacheIdentityStg,
      'dashboard|1102605|1102605',
    );

    await clearAuthToken();

    expect(stg.read(token), isNull);
    expect(stg.read(usernameStg), '1102605');
    expect(stg.read(passwordStg), 'secret');
    expect(stg.read(signInTokenStg), 'sign-in-token');
    expect(stg.read(empNameStg), isNull);
    expect(stg.read(saveId), '999');
    expect(stg.read(gfsaUsersCacheStg), '{"items":[]}');
    expect(stg.read(gfsaUserIdStg), '1678');
    expect(stg.read('hrEmployeeId'), '2314550');
    expect(stg.read(gfsaDashboardCacheStg), isNotNull);
    expect(stg.read(gfsaDashboardCacheAtStg), isNotNull);
    expect(stg.read(gfsaDashboardCacheIdentityStg), '2314550|1678');
    expect(stg.read(gfsaTicketsListCacheStg), isNull);
    expect(stg.read(gfsaTicketsListCacheAtStg), isNull);
    expect(stg.read(gfsaTicketsListCacheIdentityStg), isNull);
    expect(stg.read(gfsaTicketsDashboardCacheStg), isNull);
    expect(stg.read(gfsaTicketsDashboardCacheAtStg), isNull);
    expect(stg.read(gfsaTicketsDashboardCacheIdentityStg), isNull);
  });

  test('clearAuthToken keeps saved login data when biometrics is enabled',
      () async {
    await stg.write(biometrics, true);
    await stg.write(token, 'access-token');
    await stg.write(usernameStg, '1102605');
    await stg.write(passwordStg, 'secret');
    await stg.write(signInTokenStg, 'sign-in-token');
    await stg.write(empNameStg, 'Old Name');
    await stg.write(saveId, '999');
    await stg.write(gfsaUsersCacheStg, '{"items":[]}');
    await stg.write(gfsaUserIdStg, '1678');
    await stg.write('hrEmployeeId', '2314550');
    await stg.write(
      gfsaDashboardCacheStg,
      '{"result":{"totalTravelDaysBal":0}}',
    );
    await stg.write(gfsaDashboardCacheAtStg, '2026-06-02T00:00:00.000Z');
    await stg.write(gfsaDashboardCacheIdentityStg, '2314550|1678');
    await stg.write(gfsaTicketsListCacheStg, '{"records":[]}');
    await stg.write(gfsaTicketsListCacheAtStg, '2026-06-02T00:00:00.000Z');
    await stg.write(gfsaTicketsListCacheIdentityStg, 'list|12345|12345');
    await stg.write(gfsaTicketsDashboardCacheStg, '{"result":[]}');
    await stg.write(
      gfsaTicketsDashboardCacheAtStg,
      '2026-06-02T00:00:00.000Z',
    );
    await stg.write(
      gfsaTicketsDashboardCacheIdentityStg,
      'dashboard|1102605|1102605',
    );

    await clearAuthToken();

    expect(stg.read(token), isNull);
    expect(stg.read(biometrics), isTrue);
    expect(stg.read(usernameStg), '1102605');
    expect(stg.read(passwordStg), 'secret');
    expect(stg.read(signInTokenStg), 'sign-in-token');
    expect(stg.read(empNameStg), isNull);
    expect(stg.read(saveId), '999');
    expect(stg.read(gfsaUsersCacheStg), '{"items":[]}');
    expect(stg.read(gfsaUserIdStg), '1678');
    expect(stg.read('hrEmployeeId'), '2314550');
    expect(stg.read(gfsaDashboardCacheStg), isNotNull);
    expect(stg.read(gfsaDashboardCacheAtStg), isNotNull);
    expect(stg.read(gfsaDashboardCacheIdentityStg), '2314550|1678');
    expect(stg.read(gfsaTicketsListCacheStg), isNull);
    expect(stg.read(gfsaTicketsListCacheAtStg), isNull);
    expect(stg.read(gfsaTicketsListCacheIdentityStg), isNull);
    expect(stg.read(gfsaTicketsDashboardCacheStg), isNull);
    expect(stg.read(gfsaTicketsDashboardCacheAtStg), isNull);
    expect(stg.read(gfsaTicketsDashboardCacheIdentityStg), isNull);
  });

  test('clearUserSessionData preserves saved login when biometrics is enabled',
      () async {
    await stg.write(biometrics, true);
    await stg.write(usernameStg, '1102605');
    await stg.write(passwordStg, 'secret');
    await stg.write(signInTokenStg, 'sign-in-token');
    await stg.write(empNameStg, 'Old Name');

    await clearUserSessionData();

    expect(stg.read(usernameStg), '1102605');
    expect(stg.read(passwordStg), 'secret');
    expect(stg.read(signInTokenStg), 'sign-in-token');
    expect(stg.read(empNameStg), isNull);
  });

  test('auth session expires after one hour of inactivity', () async {
    final now = DateTime(2026, 6, 16, 10);
    await stg.write(token, 'access-token');
    await stg.write(
      authTokenLastUsedAtStg,
      now.subtract(const Duration(minutes: 59)).toIso8601String(),
    );

    expect(isAuthSessionIdleExpired(now: now), isFalse);

    await stg.write(
      authTokenLastUsedAtStg,
      now.subtract(const Duration(hours: 1)).toIso8601String(),
    );

    expect(isAuthSessionIdleExpired(now: now), isTrue);
  });
}
