import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/login_controller.dart';
import 'package:logix_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('logix_login_test_');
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
    // Keep the mocked path_provider channel alive for any deferred flushes.
  });

  test('GfsaLoginController restores saved credentials for fingerprint login',
      () async {
    await stg.write(biometrics, true);
    await stg.write(usernameStg, '1102605');
    await stg.write(passwordStg, 'secret');
    await stg.write(signInTokenStg, 'sign-in-token');

    final controller = GfsaLoginController()..onInit();

    expect(controller.userNameController.text, '1102605');
    expect(controller.passwordController.text, 'secret');
    expect(controller.canUseFingerprintLogin.value, isTrue);

    controller.onClose();
  });

  test('LoginController restores saved credentials for fingerprint login',
      () async {
    await stg.write(biometrics, true);
    await stg.write(usernameStg, '1102605');
    await stg.write(passwordStg, 'secret');
    await stg.write(signInTokenStg, 'sign-in-token');

    final controller = LoginController()..onInit();

    expect(controller.userTextController.text, '1102605');
    expect(controller.passwordTextController.text, 'secret');
    expect(controller.canUseFingerprintLogin.value, isTrue);

    controller.onClose();
  });
}
