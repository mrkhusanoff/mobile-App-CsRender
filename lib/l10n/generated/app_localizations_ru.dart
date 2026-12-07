// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'CSRender';

  @override
  String get navMain => 'Главная';

  @override
  String get navMatches => 'Матчи';

  @override
  String get navHighlights => 'Моменты';

  @override
  String get navProfile => 'Профиль';

  @override
  String get comingSoon => 'Этот раздел в разработке.';

  @override
  String get signInTitle => 'Вход в CSRender';

  @override
  String get signInWithTelegram => 'Войти через Telegram';

  @override
  String get language => 'Язык';
}
