import 'package:Logix_app/router/app_start_route.dart';
import 'package:Logix_app/router/route_constants.dart';
import 'package:flutter_test/flutter_test.dart';


void main() {
  test('opens direct username password login when there is no saved token', () {
    expect(
      resolveAppStartRoute(
        hasSeenIntro: true,
        hasToken: false,
        hasBiometrics: false,
      ),
      loginRoute,
    );
  });

  test('opens login on first launch without a saved token', () {
    expect(
      resolveAppStartRoute(
        hasSeenIntro: false,
        hasToken: false,
        hasBiometrics: false,
      ),
      loginRoute,
    );
  });

  test('opens home when user has token and no biometrics', () {
    expect(
      resolveAppStartRoute(
        hasSeenIntro: true,
        hasToken: true,
        hasBiometrics: false,
      ),
      homeRoute,
    );
  });

  test('opens biometrics when user has token and biometrics is enabled', () {
    expect(
      resolveAppStartRoute(
        hasSeenIntro: true,
        hasToken: true,
        hasBiometrics: true,
        hasBiometricLoginData: true,
      ),
      biometricsRoute,
    );
  });

  test('opens biometrics with saved biometric login data even without token',
      () {
    expect(
      resolveAppStartRoute(
        hasSeenIntro: true,
        hasToken: false,
        hasBiometrics: true,
        hasBiometricLoginData: true,
      ),
      biometricsRoute,
    );
  });

  test('opens login when biometrics is enabled but no login token is saved',
      () {
    expect(
      resolveAppStartRoute(
        hasSeenIntro: true,
        hasToken: false,
        hasBiometrics: true,
        hasBiometricLoginData: false,
      ),
      loginRoute,
    );
  });
}
