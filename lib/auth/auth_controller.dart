import 'package:flutter/foundation.dart';

import 'auth_api.dart';
import 'auth_models.dart';
import 'pkce.dart';
import 'session_store.dart';
import 'web_authenticator.dart';

enum AuthStatus {
  /// Reading the saved session at app start.
  restoring,
  signedOut,
  signedIn,
}

/// Owns the mobile session: sign-in with Steam, optional Telegram linking, restore and sign-out.
class AuthController extends ChangeNotifier {
  AuthController({
    required this.api,
    required this.store,
    required this.web,
  });

  /// The production wiring: csrender.uz, secure storage and the platform auth session.
  factory AuthController.live() => AuthController(
        api: AuthApi(),
        store: SecureSessionStore(),
        web: FlutterWebAuthenticator(),
      );

  final AuthApi api;
  final SessionStore store;
  final WebAuthenticator web;

  AuthStatus _status = AuthStatus.restoring;
  Account? _account;
  String? _token;
  bool _busy = false;

  AuthStatus get status => _status;
  Account? get account => _account;
  bool get busy => _busy;

  /// Reads the saved session. A rejected token is cleared; a network error keeps the cached account.
  Future<void> restore() async {
    final stored = await store.read();
    if (stored == null) {
      _set(AuthStatus.signedOut);
      return;
    }
    _token = stored.token;
    _account = stored.account;
    if (_account != null) _set(AuthStatus.signedIn);
    try {
      final fresh = await api.me(stored.token);
      await _commit(stored.token, fresh);
    } on AuthException catch (error) {
      if (error.failure == AuthFailure.sessionExpired) {
        await _forget();
      } else if (_account == null) {
        _token = null;
        _set(AuthStatus.signedOut);
      }
    }
  }

  /// Steam or FACEIT sign-in. Returns null on success, or the reason it did not finish.
  Future<AuthFailure?> signInWith(SignInProvider provider) => _run(() async {
        final pkce = PkcePair.create();
        final callback = await web.authenticate(api.loginUrl(provider, pkce.challenge));
        final code = _codeFrom(callback);
        final token = await api.exchange(code: code, verifier: pkce.verifier);
        final account = await api.me(token);
        await _commit(token, account);
      });

  Future<AuthFailure?> signInWithSteam() => signInWith(SignInProvider.steam);
  Future<AuthFailure?> signInWithFaceit() => signInWith(SignInProvider.faceit);

  /// Optional Telegram linking for a signed-in account. The backend issues a new token on success.
  Future<AuthFailure?> linkTelegram() => _run(() async {
        final current = _token;
        if (current == null) throw const AuthException(AuthFailure.sessionExpired);
        final pkce = PkcePair.create();
        final url = await api.telegramLinkUrl(token: current, challenge: pkce.challenge);
        final callback = await web.authenticate(url);
        final code = _codeFrom(callback);
        final token = await api.exchange(code: code, verifier: pkce.verifier);
        final account = await api.me(token);
        await _commit(token, account);
      });

  Future<void> signOut() async {
    final current = _token;
    if (current != null) await api.logout(current);
    await _forget();
  }

  /// Runs one sign-in step, keeping `busy` set while it works.
  Future<AuthFailure?> _run(Future<void> Function() step) async {
    if (_busy) return null;
    _busy = true;
    notifyListeners();
    try {
      await step();
      return null;
    } on AuthException catch (error) {
      if (error.failure == AuthFailure.sessionExpired) await _forget();
      return error.failure;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Reads `code` from the redirect, or throws the backend's `error` as a failure.
  String _codeFrom(Uri callback) {
    final error = callback.queryParameters['error'];
    if (error != null) throw AuthException(failureFromCode(error));
    final code = callback.queryParameters['code'];
    if (code == null || code.isEmpty) throw const AuthException(AuthFailure.invalidRequest);
    return code;
  }

  Future<void> _commit(String token, Account account) async {
    _token = token;
    _account = account;
    await store.write(StoredSession(token: token, account: account));
    _set(AuthStatus.signedIn);
  }

  Future<void> _forget() async {
    _token = null;
    _account = null;
    await store.clear();
    _set(AuthStatus.signedOut);
  }

  void _set(AuthStatus status) {
    _status = status;
    notifyListeners();
  }
}
