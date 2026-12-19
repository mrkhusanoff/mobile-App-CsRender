/// Why a sign-in or link attempt did not finish. The UI maps each value to a localized message.
enum AuthFailure {
  /// The user closed the browser. Not an error to show.
  cancelled,

  /// The backend link or code is too old. Start again.
  expired,

  /// Steam or FACEIT did not confirm the login. Retry.
  providerFailed,

  /// Internal or mismatched request. Retry.
  invalidRequest,

  /// The backend asks for the website human check first.
  humanVerification,

  /// The Steam or FACEIT account already belongs to another profile.
  accountConflict,

  /// This Telegram account already has its own profile; nothing is merged.
  telegramConflict,

  /// No connection, or the backend is unavailable.
  network,

  /// The bearer token is no longer valid. The user must sign in again.
  sessionExpired,
}

/// The platforms the app can sign in with. The name is also the backend path segment.
enum SignInProvider { steam, faceit }

/// Maps the backend's `error=` codes from the `csrender://auth` redirect.
AuthFailure failureFromCode(String code) => switch (code) {
      'cancelled' => AuthFailure.cancelled,
      'expired' => AuthFailure.expired,
      'steam_failed' ||
      'steam_auth_failed' ||
      'faceit_failed' ||
      'faceit_auth_failed' ||
      'token_exchange_failed' ||
      'profile_fetch_failed' =>
        AuthFailure.providerFailed,
      'human_verification_required' => AuthFailure.humanVerification,
      'steam_account_conflict' || 'faceit_account_conflict' => AuthFailure.accountConflict,
      'telegram_conflict' => AuthFailure.telegramConflict,
      _ => AuthFailure.invalidRequest,
    };

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}

/// The signed-in account as returned by `GET /api/auth/mobile/me`.
class Account {
  const Account({
    required this.id,
    required this.username,
    required this.telegramLinked,
    required this.steamLinked,
    required this.faceitLinked,
  });

  /// Negative until Telegram is linked. Opaque: keep it as an int.
  final int id;
  final String username;
  final bool telegramLinked;
  final bool steamLinked;
  final bool faceitLinked;

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: (json['id'] as num).toInt(),
        username: (json['username'] as String?) ?? '',
        telegramLinked: json['telegramLinked'] == true,
        steamLinked: json['steamLinked'] == true,
        faceitLinked: json['faceitLinked'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'telegramLinked': telegramLinked,
        'steamLinked': steamLinked,
        'faceitLinked': faceitLinked,
      };
}
