import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// PKCE pair (RFC 7636, S256) for one sign-in or link attempt.
///
/// Keep the verifier in memory only until the code exchange finishes.
class PkcePair {
  const PkcePair._(this.verifier, this.challenge);

  final String verifier;
  final String challenge;

  /// A new random pair: 64 random bytes give an 86-character verifier.
  factory PkcePair.create([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(64, (_) => rng.nextInt(256));
    return PkcePair.fromVerifier(_base64Url(bytes));
  }

  /// The challenge for a known verifier, used by the tests.
  factory PkcePair.fromVerifier(String verifier) {
    final digest = sha256.convert(utf8.encode(verifier)).bytes;
    return PkcePair._(verifier, _base64Url(digest));
  }
}

String _base64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
