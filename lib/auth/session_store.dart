import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_models.dart';

/// The saved bearer token and the last known account. The token lasts 7 days on the server.
class StoredSession {
  const StoredSession({required this.token, this.account});

  final String token;
  final Account? account;
}

abstract class SessionStore {
  Future<StoredSession?> read();
  Future<void> write(StoredSession session);
  Future<void> clear();
}

/// Keeps the session in the platform keychain or keystore.
class SecureSessionStore implements SessionStore {
  SecureSessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'session.token';
  static const _accountKey = 'session.account';

  @override
  Future<StoredSession?> read() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return null;
    Account? account;
    final raw = await _storage.read(key: _accountKey);
    if (raw != null) {
      try {
        account = Account.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } on Object {
        // A damaged cache is dropped; /me refreshes it.
        account = null;
      }
    }
    return StoredSession(token: token, account: account);
  }

  @override
  Future<void> write(StoredSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    if (session.account == null) {
      await _storage.delete(key: _accountKey);
    } else {
      await _storage.write(key: _accountKey, value: jsonEncode(session.account!.toJson()));
    }
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _accountKey);
  }
}

/// In-memory store for tests.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this._session]);

  StoredSession? _session;

  @override
  Future<StoredSession?> read() async => _session;

  @override
  Future<void> write(StoredSession session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}
