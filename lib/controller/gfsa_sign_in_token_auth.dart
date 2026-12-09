import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:logix_app/model/gfsa_auth_response.dart';

class GfsaSignInTokenAuthService {
  static const String authUrl =
      'https://stg-erp.gfsa.gov.sa/api/TokenAuth/AuthenticateBySignInToken';
  static const String erpOrigin = 'https://stg-erp.gfsa.gov.sa';

  const GfsaSignInTokenAuthService();

  Future<GfsaAuthResponse> authenticate(
    String signInToken, {
    String? userName,
    String? referenceBy,
    http.Client? client,
  }) async {
    final token = signInToken.trim();
    if (token.isEmpty) {
      throw const GfsaSignInTokenAuthException('Missing sign-in token');
    }

    final httpClient = client ?? http.Client();
    final shouldCloseClient = client == null;
    try {
      final response = await httpClient
          .post(
            Uri.parse(authUrl),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'userName': userName ?? '',
              'signInToken': token,
              'referenceBy': referenceBy ?? 'MobileApp',
            }),
          )
          .timeout(const Duration(seconds: 25));

      final parsed = _parseResponse(response);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          parsed?.hasToken == true) {
        return parsed!;
      }

      throw GfsaSignInTokenAuthException(
        parsed?.errorMessage ??
            'Sign-in token login failed (${response.statusCode})',
      );
    } finally {
      if (shouldCloseClient) {
        httpClient.close();
      }
    }
  }

  GfsaAuthResponse? _parseResponse(http.Response response) {
    final text = response.body.trim();
    if (text.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        return GfsaAuthResponse.fromJson(decoded);
      }
      if (decoded is Map) {
        return GfsaAuthResponse.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Return null on parse error to trigger generic error message
    }
    return null;
  }
}

class GfsaSignInTokenAuthException implements Exception {
  const GfsaSignInTokenAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
