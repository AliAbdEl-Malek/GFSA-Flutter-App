import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logix_app/controller/gfsa_sign_in_token_auth.dart';

void main() {
  test('authenticates with sign-in token using query fallback', () async {
    var calls = 0;
    final service = const GfsaSignInTokenAuthService();
    final client = MockClient((request) async {
      calls++;
      if (calls == 1) {
        expect(request.url.queryParameters['signInToken'], isNull);
        return http.Response(
          '{"success":false,"error":{"message":"missing token"}}',
          400,
        );
      }

      expect(request.url.queryParameters['signInToken'], 'sign-in-token');
      return http.Response(
        '{"success":true,"result":{"accessToken":"access-token","userId":42}}',
        200,
      );
    });

    final response = await service.authenticate(
      'sign-in-token',
      client: client,
    );

    expect(calls, 2);
    expect(response.accessToken, 'access-token');
    expect(response.userId, 42);
  });
}
