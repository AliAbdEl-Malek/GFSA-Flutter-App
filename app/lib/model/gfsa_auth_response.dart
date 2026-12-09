class GfsaAuthResponse {
  GfsaAuthResponse({
    required this.requiresTwoFactorVerification,
    this.accessToken,
    this.encryptedAccessToken,
    this.signInToken,
    this.userId,
    this.twoFactorAuthProviders = const [],
    this.twoFactorRememberClientToken,
    this.errorMessage,
  });

  final bool requiresTwoFactorVerification;
  final String? accessToken;
  final String? encryptedAccessToken;
  final String? signInToken;
  final int? userId;
  final List<String> twoFactorAuthProviders;
  final String? twoFactorRememberClientToken;
  final String? errorMessage;

  factory GfsaAuthResponse.fromJson(Map<String, dynamic> json) {
    final result = _asMap(json['result']) ?? json;
    final error = _asMap(json['error']);

    return GfsaAuthResponse(
      requiresTwoFactorVerification:
          result['requiresTwoFactorVerification'] == true,
      accessToken: _asString(result['accessToken']) ??
          _asString(result['token']) ??
          _asString(json['accessToken']) ??
          _asString(json['token']),
      encryptedAccessToken: _asString(result['encryptedAccessToken']),
      signInToken: _asString(result['signInToken']) ??
          _asString(result['SignInToken']) ??
          _asString(json['signInToken']) ??
          _asString(json['SignInToken']) ??
          _signInTokenFromReturnUrl(
            _asString(result['returnUrl']) ?? _asString(json['returnUrl']),
          ),
      userId: _asInt(result['userId']),
      twoFactorAuthProviders: _asStringList(result['twoFactorAuthProviders']),
      twoFactorRememberClientToken:
          _asString(result['twoFactorRememberClientToken']),
      errorMessage: _asString(error?['message']) ??
          _asString(error?['details']) ??
          _asString(json['message']) ??
          _asString(json['Message']),
    );
  }

  bool get hasToken => accessToken != null && accessToken!.isNotEmpty;
  bool get hasSignInToken => signInToken != null && signInToken!.isNotEmpty;

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  static String? _asString(Object? value) {
    if (value == null) {
      return null;
    }
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  static int? _asInt(Object? value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '');
  }

  static List<String> _asStringList(Object? value) {
    if (value is List) {
      return value
          .map((item) => item?.toString())
          .whereType<String>()
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static String? _signInTokenFromReturnUrl(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(raw);
    if (uri == null) {
      return null;
    }
    for (final key in const ['signInToken', 'SignInToken', 'token', 'Token']) {
      final token = _asString(uri.queryParameters[key]);
      if (token != null) {
        return token;
      }
    }
    return null;
  }
}
