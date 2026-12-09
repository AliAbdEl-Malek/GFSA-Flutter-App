import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:logix_app/Constants.dart';
import 'package:logix_app/controller/gfsa_session_guard.dart';

class GfsaApiClient {
  static const String baseUrl = 'https://stg-erp.gfsa.gov.sa';
  static const String erpOrigin = 'https://erp.gfsa.gov.sa';

  Map<String, String> get headers {
    final authHeaders = buildAuthHeaders();
    final origin = baseUrl;

    final headersMap = {
      '.AspNetCore.Culture': 'ar',
      'Accept': 'application/json',
      'Accept-Language': 'ar',
      'Cache-Control': 'no-cache',
      'Connection': 'keep-alive',
      'Content-Type': 'application/json',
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
      headersMap[key] = value;
    });
    return headersMap;
  }

  Future<Map<String, dynamic>?> postJson(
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
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(timeout);
    return _decodeMap(
      response,
      logoutOnSessionExpired: logoutOnSessionExpired,
      serviceName: path,
    );
  }

  Future<Map<String, dynamic>?> getJson(
    String path, {
    Map<String, String>? query,
    bool logoutOnSessionExpired = true,
    Duration timeout = const Duration(seconds: 35),
  }) async {
    if (await GfsaSessionGuard.logoutIfIdleExpired()) {
      throw const GfsaSessionExpiredException();
    }
    touchAuthSessionUsage();
    final response =
        await http.get(_uri(path, query), headers: headers).timeout(timeout);
    return _decodeMap(
      response,
      logoutOnSessionExpired: logoutOnSessionExpired,
      serviceName: path,
    );
  }

  Uri _uri(String path, Map<String, String>? query) {
    return Uri.parse('$baseUrl$path').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>?> _decodeMap(
    http.Response response, {
    required bool logoutOnSessionExpired,
    required String serviceName,
  }) async {
    if (isGfsaSessionExpired(
      statusCode: response.statusCode,
      body: response.body,
    )) {
      if (logoutOnSessionExpired) {
        await GfsaSessionGuard.logout(serviceName: serviceName);
      }
      throw const GfsaSessionExpiredException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GfsaApiException(response.statusCode, response.body);
    }
    final text = response.body.trim();
    if (text.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) {
      if (isGfsaSessionExpired(body: decoded)) {
        if (logoutOnSessionExpired) {
          await GfsaSessionGuard.logout(serviceName: serviceName);
        }
        throw const GfsaSessionExpiredException();
      }
      GfsaSessionGuard.resetWarnings();
      return decoded;
    }
    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      if (isGfsaSessionExpired(body: map)) {
        if (logoutOnSessionExpired) {
          await GfsaSessionGuard.logout(serviceName: serviceName);
        }
        throw const GfsaSessionExpiredException();
      }
      GfsaSessionGuard.resetWarnings();
      return map;
    }
    GfsaSessionGuard.resetWarnings();
    return {'result': decoded};
  }
}

class GfsaApiException implements Exception {
  const GfsaApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'GFSA API error $statusCode';
}
