import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logix_app/controller/gfsa_sign_in_token_auth.dart';

void main() {
  test('authenticates with sign-in token using the ERP endpoint body',
      () async {
    final service = const GfsaSignInTokenAuthService();
    final client = MockClient((request) async {
      expect(
        request.url.toString(),
        'https://stg-erp.gfsa.gov.sa/api/TokenAuth/AuthenticateBySignInToken',
      );
      expect(request.method, 'POST');
      expect(request.body, contains('"signInToken":"sign-in-token"'));
      expect(request.body, contains('"referenceBy":"MobileApp"'));
      return http.Response(
        '{"success":true,"result":{"accessToken":"access-token","userId":42}}',
        200,
      );
    });

    final response = await service.authenticate(
      'sign-in-token',
      client: client,
    );

    expect(response.accessToken, 'access-token');
    expect(response.userId, 42);
  });
}
