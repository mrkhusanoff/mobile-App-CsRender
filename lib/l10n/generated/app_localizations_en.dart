// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CSRender';

  @override
  String get navMain => 'Main';

  @override
  String get navMatches => 'Matches';

  @override
  String get navNews => 'News';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navProfile => 'Profile';

  @override
  String get comingSoon => 'This section is under construction.';

  @override
  String get signInTitle => 'Sign in to CSRender';

  @override
  String get language => 'Language';

  @override
  String get loginTitle => 'Let’s grow together';

  @override
  String get loginDescription =>
      'Connect your account to see your statistics and highlights.';

  @override
  String get loginSteam => 'Continue with Steam';

  @override
  String get loginFaceit => 'Continue with FACEIT';

  @override
  String get loginSoon => 'Coming soon';

  @override
  String get loginNotice => 'Connect your Steam account to continue.';

  @override
  String get authExpired => 'The sign-in link has expired. Try again.';

  @override
  String get authProviderFailed =>
      'The platform did not confirm the sign-in. Try again.';

  @override
  String get authHumanVerification =>
      'Complete the verification on the website first, then try again.';

  @override
  String get authAccountConflict =>
      'This Steam account is already linked to another profile.';

  @override
  String get authTelegramConflict =>
      'This Telegram account already has its own profile. Profiles are not merged automatically.';

  @override
  String get authNetwork =>
      'Network problem. Check your connection and try again.';

  @override
  String get authSessionExpired =>
      'Your session has ended. Please sign in again.';

  @override
  String get authInvalidRequest => 'Sign-in failed. Please try again.';

  @override
  String get profileAccount => 'Account';

  @override
  String get linkConnected => 'Connected';

  @override
  String get linkNotConnected => 'Not connected';

  @override
  String get profileLinkTelegram => 'Link Telegram';

  @override
  String get profileLinkTelegramHint =>
      'Optional. Connect your account to Telegram.';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get telegramLinkedDone => 'Telegram connected.';

  @override
  String get loginFoot => 'Sign in securely with your account';

  @override
  String get loginPreview => 'Preview the app';

  @override
  String get privacyTitle => 'Privacy Policy';

  @override
  String get privacyNote => 'Data use and security';

  @override
  String get privacyP1 =>
      'CS RENDER uses your Telegram user ID, linked Steam profile and match statistics to identify your account and display statistics and highlights. Steam sign-in takes place on Steam’s website.';

  @override
  String get privacyP2 =>
      'We use your data only to provide the service and for the purposes described in this policy. We do not perform actions on your account without your authorization.';

  @override
  String get privacyP3 =>
      'We take technical and organizational measures to protect your data. However, we cannot guarantee absolute security. These terms do not limit our liability under applicable law.';

  @override
  String get termsTitle => 'Terms of Use';

  @override
  String get termsBody =>
      'If you discover a vulnerability, report it to us without exploiting it or accessing other users’ data. Damaging the system and obtaining data without authorization are prohibited.';

  @override
  String get privacyClose => 'Close';

  @override
  String get recentMatches => 'Recent Matches';

  @override
  String get mcoinBannerLabel =>
      'CS RENDER — MCOIN: packages for premium renders';

  @override
  String get matchesEmpty => 'You have no matches yet. Refresh the page.';

  @override
  String get matchesError => 'Unable to load your matches. Please try again.';

  @override
  String get matchesLoading => 'Loading your matches…';

  @override
  String get reload => 'Reload';

  @override
  String get newsTitle => 'CS2 NEWS';

  @override
  String get newsSubtitle => 'Official updates from Valve';

  @override
  String get newsLoading => 'Loading latest news…';

  @override
  String get newsError => 'Could not load news.';

  @override
  String get newsEmpty => 'No news available right now.';

  @override
  String get newsRetry => 'Retry';

  @override
  String get newsShowMore => 'Show more';

  @override
  String get newsArticleLoading => 'Loading the article…';

  @override
  String get newsBack => '← Back';

  @override
  String get newsBy => 'by';

  @override
  String get newsReadTime => 'min read';
}
