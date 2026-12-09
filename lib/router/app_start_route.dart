import 'package:logix_app/router/route_constants.dart';

String resolveAppStartRoute({
  required bool hasSeenIntro,
  required bool hasToken,
  required bool hasBiometrics,
  bool hasBiometricLoginData = false,
}) {
  if (!hasToken) {
    return hasBiometrics && hasBiometricLoginData
        ? biometricsRoute
        : loginRoute;
  }

  return hasBiometrics && (hasBiometricLoginData || hasToken)
      ? biometricsRoute
      : homeRoute;
}
