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
  String get navHighlights => 'Highlights';

  @override
  String get navProfile => 'Profile';

  @override
  String get comingSoon => 'This section is under construction.';

  @override
  String get signInTitle => 'Sign in to CSRender';

  @override
  String get signInWithTelegram => 'Sign in with Telegram';

  @override
  String get language => 'Language';
}
