import 'dart:convert';

import 'package:http/http.dart' as http;

import '../Constants.dart';
import 'gfsa_session_guard.dart';

class GfsaApiClient {
  static String get baseUrl => kErpBaseUrl;

  static String get erpOrigin => kErpBaseUrl;

  Map<String, String> buildHeaders({bool isPost = false}) {
    final authHeaders = buildAuthHeaders();
    final origin = baseUrl;

    final headers = {
      '.AspNetCore.Culture': 'ar',
      'Accept': 'application/json',
      'Accept-Language': 'ar',
      'Cache-Control': 'no-cache',
      'Connection': 'keep-alive',
      'Expires': 'Sat, 01 Jan 2000 00:00:00 GMT',
      'Origin': origin,
      'Pragma': 'no-cache',
      'Referer': '$origin/',
      'Sec-Fetch-Dest': 'empty',
      'Sec-Fetch-Mode': 'cors',
      'Sec-Fetch-Site': 'same-site',
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
      'X-Requested-With': 'XMLHttpRequest',
      'sec-ch-ua':
          '"Google Chrome";v="147", "Not.A/Brand";v="8", "Chromium";v="147"',
      'sec-ch-ua-mobile': '?0',
      'sec-ch-ua-platform': '"Windows"',
    };

    authHeaders.forEach((key, value) {
      if (key == 'User-Agent' || key == 'Accept' || key == 'Referer') return;
      headers[key] = value;
    });
    if (isPost) {
      headers['Content-Type'] = 'application/json';
    }
    return headers;
  }

  Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    if (await GfsaSessionGuard.logoutIfIdleExpired()) {
      throw const GfsaSessionExpiredException();
    }
    touchAuthSessionUsage();
    final response = await http
        .post(
          _uri(path, query),
          headers: buildHeaders(isPost: true),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(timeout);

    await _handleSessionExpired(response, logoutOnSessionExpired, path);
    _validateStatusCode(response);

    return response;
  }

  Future<http.Response> get(
    String path, {
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    if (await GfsaSessionGuard.logoutIfIdleExpired()) {
      throw const GfsaSessionExpiredException();
    }
    touchAuthSessionUsage();
    final response = await http
        .get(_uri(path, query), headers: buildHeaders(isPost: false))
        .timeout(timeout);

    await _handleSessionExpired(response, logoutOnSessionExpired, path);
    _validateStatusCode(response);

    return response;
  }

  Future<http.Response> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    if (await GfsaSessionGuard.logoutIfIdleExpired()) {
      throw const GfsaSessionExpiredException();
    }
    touchAuthSessionUsage();
    final response = await http
        .put(
          _uri(path, query),
          headers: buildHeaders(isPost: true),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(timeout);

    await _handleSessionExpired(response, logoutOnSessionExpired, path);
    _validateStatusCode(response);

    return response;
  }

  Future<http.Response> delete(
    String path, {
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    if (await GfsaSessionGuard.logoutIfIdleExpired()) {
      throw const GfsaSessionExpiredException();
    }
    touchAuthSessionUsage();
    final response = await http
        .delete(
          _uri(path, query),
          headers: buildHeaders(isPost: false),
        )
        .timeout(timeout);

    await _handleSessionExpired(response, logoutOnSessionExpired, path);
    _validateStatusCode(response);

    return response;
  }

  Uri _uri(String path, Map<String, String>? query) {
    return Uri.parse('$baseUrl$path').replace(queryParameters: query);
  }

  Future<void> _handleSessionExpired(
      http.Response response, bool logoutOnSessionExpired, String serviceName) async {
    if (isGfsaSessionExpired(
      statusCode: response.statusCode,
      body: response.body,
    )) {
      if (logoutOnSessionExpired) {
        await GfsaSessionGuard.logout(serviceName: serviceName);
      }
      throw const GfsaSessionExpiredException();
    }
  }

  void _validateStatusCode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GfsaApiException(response.statusCode, response.body);
    }
  }
}

class GfsaApiException implements Exception {
  const GfsaApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'GFSA API error $statusCode';
}