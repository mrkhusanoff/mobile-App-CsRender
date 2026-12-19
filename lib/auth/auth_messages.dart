import '../l10n/generated/app_localizations.dart';
import 'auth_models.dart';

/// The localized text for a failed sign-in step. `cancelled` shows nothing.
String? authFailureMessage(AppLocalizations t, AuthFailure failure) => switch (failure) {
      AuthFailure.cancelled => null,
      AuthFailure.expired => t.authExpired,
      AuthFailure.providerFailed => t.authProviderFailed,
      AuthFailure.humanVerification => t.authHumanVerification,
      AuthFailure.accountConflict => t.authAccountConflict,
      AuthFailure.telegramConflict => t.authTelegramConflict,
      AuthFailure.network => t.authNetwork,
      AuthFailure.sessionExpired => t.authSessionExpired,
      AuthFailure.invalidRequest => t.authInvalidRequest,
    };
