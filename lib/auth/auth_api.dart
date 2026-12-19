import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'auth_models.dart';

/// HTTP calls for the mobile sign-in flow. Paths match `api/mobile_auth.py` and `api/steam_auth.py`.
class AuthApi {
  AuthApi({http.Client? client, this.baseUrl = 'https://csrender.uz'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _timeout = Duration(seconds: 15);

  Uri get _base => Uri.parse(baseUrl);

  /// The provider login page; the backend ends with `csrender://auth?code=...` or `?error=...`.
  Uri loginUrl(SignInProvider provider, String challenge) => _base.replace(
        path: '/api/auth/${provider.name}/login',
        queryParameters: {'challenge': challenge},
      );

  /// Trades the one-time code and the PKCE verifier for a bearer token.
  Future<String> exchange({required String code, required String verifier}) async {
    final response = await _send(() => _client.post(
          _base.replace(path: '/api/auth/mobile/exchange'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'code': code, 'code_verifier': verifier}),
        ));
    _check(response);
    final token = _json(response)['access_token'];
    if (token is! String || token.isEmpty) {
      throw const AuthException(AuthFailure.invalidRequest);
    }
    return token;
  }

  Future<Account> me(String token) async {
    final response = await _send(() => _client.get(
          _base.replace(path: '/api/auth/mobile/me'),
          headers: _auth(token),
        ));
    _check(response);
    return Account.fromJson(_json(response));
  }

  /// Best effort: the local session is cleared even if this call fails.
  Future<void> logout(String token) async {
    try {
      await _send(() => _client.post(
            _base.replace(path: '/api/auth/mobile/logout'),
            headers: _auth(token),
          ));
    } on AuthException {
      // Ignored on purpose; the token expires on the server anyway.
    }
  }

  /// Starts Telegram linking. The returned URL is only trusted on the site's own host.
  Future<Uri> telegramLinkUrl({required String token, required String challenge}) async {
    final response = await _send(() => _client.post(
          _base.replace(path: '/api/auth/mobile/telegram/link'),
          headers: {..._auth(token), 'Content-Type': 'application/json'},
          body: jsonEncode({'mobile_challenge': challenge}),
        ));
    _check(response);
    final raw = _json(response)['url'];
    final url = raw is String ? Uri.tryParse(raw) : null;
    if (url == null || url.scheme != 'https' || url.host != _base.host) {
      throw const AuthException(AuthFailure.invalidRequest);
    }
    return url;
  }

  Map<String, String> _auth(String token) => {'Authorization': 'Bearer $token'};

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw const AuthException(AuthFailure.network);
    } on TimeoutException {
      throw const AuthException(AuthFailure.network);
    } on http.ClientException {
      throw const AuthException(AuthFailure.network);
    }
  }

  void _check(http.Response response) {
    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      throw const AuthException(AuthFailure.sessionExpired);
    }
    if (response.statusCode >= 500) {
      throw const AuthException(AuthFailure.network);
    }
    throw const AuthException(AuthFailure.invalidRequest);
  }

  Map<String, dynamic> _json(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Fall through to the same error as a bad shape.
    }
    throw const AuthException(AuthFailure.invalidRequest);
  }
}
