import 'package:Logix_app/model/gfsa_auth_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses successful GFSA auth token from ABP result', () {
    final response = GfsaAuthResponse.fromJson({
      'result': {
        'accessToken': 'abc-token',
        'encryptedAccessToken': 'encrypted-token',
        'signInToken': 'sign-in-token',
      },
      'success': true,
    });

    expect(response.accessToken, 'abc-token');
    expect(response.encryptedAccessToken, 'encrypted-token');
    expect(response.signInToken, 'sign-in-token');
    expect(response.hasSignInToken, isTrue);
    expect(response.requiresTwoFactorVerification, isFalse);
  });

  test('parses GFSA two factor requirement from ABP result', () {
    final response = GfsaAuthResponse.fromJson({
      'result': {
        'requiresTwoFactorVerification': true,
        'twoFactorAuthProviders': ['Phone'],
        'userId': 2018,
        'twoFactorRememberClientToken': 'remember-token',
      },
      'success': true,
    });

    expect(response.requiresTwoFactorVerification, isTrue);
    expect(response.twoFactorAuthProviders, ['Phone']);
    expect(response.userId, 2018);
    expect(response.twoFactorRememberClientToken, 'remember-token');
    expect(response.accessToken, isNull);
  });

  test('parses sign-in token from ABP returnUrl', () {
    final response = GfsaAuthResponse.fromJson({
      'result': {
        'accessToken': 'abc-token',
        'returnUrl':
            'https://erp.gfsa.gov.sa/account/login?ss=true&token=return-url-token&userId=42',
      },
      'success': true,
    });

    expect(response.accessToken, 'abc-token');
    expect(response.signInToken, 'return-url-token');
    expect(response.hasSignInToken, isTrue);
  });

  test('parses GFSA ABP error message', () {
    final response = GfsaAuthResponse.fromJson({
      'result': null,
      'success': false,
      'error': {
        'message': 'لم نتمكن من تسجيل الدخول!',
      },
    });

    expect(response.errorMessage, 'لم نتمكن من تسجيل الدخول!');
    expect(response.hasToken, isFalse);
    expect(response.requiresTwoFactorVerification, isFalse);
  });
}
