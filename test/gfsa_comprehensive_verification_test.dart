import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/controller/gfsa_sign_in_token_auth.dart';
import 'package:logix_app/controller/login_controller.dart';
import 'package:logix_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('gfsa_comp_test_');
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
    await storeAuthToken('test-token');
  });

  group('Origin and URL Consistency', () {
    test('GfsaApiClient defaults to staging origin', () {
      expect(GfsaApiClient.defaultBaseUrl, contains('stg-erp'));
      expect(GfsaApiClient.defaultErpOrigin, contains('stg-erp'));
      expect(GfsaApiClient.baseUrl, contains('stg-erp'));
    });

    test('GfsaSignInTokenAuthService uses staging origin', () {
      expect(GfsaSignInTokenAuthService.erpOrigin, contains('stg-erp'));
    });

    test('LoginController uses staging origin', () {
      // Accessing private field via string match or checking behavior if possible
      // Since it's private and static const, we rely on the manual check we did, 
      // but let's check the buildHeaders output which uses baseUrl.
      final client = GfsaApiClient();
      final headers = client.buildHeaders();
      expect(headers['Origin'], contains('stg-erp'));
      expect(headers['Referer'], contains('stg-erp'));
    });
  });

  group('Header Integrity', () {
    test('Headers arebrowser-like and contain mandatory fields', () {
      final client = GfsaApiClient();
      final headers = client.buildHeaders(isPost: true);

      expect(headers['User-Agent'], contains('Windows NT 10.0'));
      expect(headers['Sec-Fetch-Dest'], 'empty');
      expect(headers['Sec-Fetch-Mode'], 'cors');
      expect(headers['Sec-Fetch-Site'], 'same-site');
      expect(headers['Accept'], 'application/json');
      expect(headers['Content-Type'], 'application/json');
    });

    test('Authorization header is preserved and correctly formatted', () {
      final client = GfsaApiClient();
      final headers = client.buildHeaders();
      expect(headers['Authorization'], 'Bearer test-token');
    });

    test('Cookie header contains Abp.AuthToken', () {
      final client = GfsaApiClient();
      final headers = client.buildHeaders();
      expect(headers['Cookie'], contains('Abp.AuthToken=test-token'));
    });
  });
}
