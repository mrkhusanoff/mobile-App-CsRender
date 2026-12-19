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
  String get navNews => 'Новости';

  @override
  String get navStatistics => 'Статистика';

  @override
  String get navProfile => 'Профиль';

  @override
  String get comingSoon => 'Этот раздел в разработке.';

  @override
  String get signInTitle => 'Вход в CSRender';

  @override
  String get language => 'Язык';

  @override
  String get loginTitle => 'Развиваемся вместе';

  @override
  String get loginDescription =>
      'Подключите аккаунт, чтобы увидеть статистику и лучшие моменты.';

  @override
  String get loginSteam => 'Войти через Steam';

  @override
  String get loginFaceit => 'Войти через FACEIT';

  @override
  String get loginSoon => 'Скоро';

  @override
  String get loginNotice => 'Чтобы продолжить, подключите аккаунт Steam.';

  @override
  String get authExpired => 'Срок входа истёк. Попробуйте ещё раз.';

  @override
  String get authProviderFailed =>
      'Платформа не подтвердила вход. Попробуйте ещё раз.';

  @override
  String get authHumanVerification =>
      'Сначала пройдите проверку на сайте, затем попробуйте снова.';

  @override
  String get authAccountConflict =>
      'Этот аккаунт Steam уже привязан к другому профилю.';

  @override
  String get authTelegramConflict =>
      'Этот Telegram уже привязан к другому профилю. Профили не объединяются автоматически.';

  @override
  String get authNetwork =>
      'Проблема с сетью. Проверьте соединение и попробуйте снова.';

  @override
  String get authSessionExpired => 'Сессия завершилась. Войдите снова.';

  @override
  String get authInvalidRequest => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get profileAccount => 'Аккаунт';

  @override
  String get linkConnected => 'Подключено';

  @override
  String get linkNotConnected => 'Не подключено';

  @override
  String get profileLinkTelegram => 'Подключить Telegram';

  @override
  String get profileLinkTelegramHint =>
      'Необязательно. Привяжите аккаунт к Telegram.';

  @override
  String get profileSignOut => 'Выйти';

  @override
  String get telegramLinkedDone => 'Telegram подключён.';

  @override
  String get loginFoot => 'Безопасный вход через ваш аккаунт';

  @override
  String get loginPreview => 'Посмотреть приложение';

  @override
  String get privacyTitle => 'Политика конфиденциальности';

  @override
  String get privacyNote => 'Использование данных и безопасность';

  @override
  String get privacyP1 =>
      'CS RENDER использует ID пользователя Telegram, привязанный профиль Steam и статистику матчей для идентификации аккаунта и отображения статистики и лучших моментов. Вход в Steam выполняется на сайте Steam.';

  @override
  String get privacyP2 =>
      'Мы используем ваши данные только для предоставления сервиса и в целях, указанных в этой политике. Мы не совершаем действий в вашем аккаунте без вашего разрешения.';

  @override
  String get privacyP3 =>
      'Мы принимаем технические и организационные меры для защиты данных. Однако мы не можем гарантировать абсолютную безопасность. Эти условия не ограничивают нашу ответственность, установленную применимым законодательством.';

  @override
  String get termsTitle => 'Условия использования';

  @override
  String get termsBody =>
      'Если вы обнаружили уязвимость, сообщите нам, не используя её и не получая доступа к данным других пользователей. Нанесение вреда системе и несанкционированное получение данных запрещены.';

  @override
  String get privacyClose => 'Закрыть';

  @override
  String get recentMatches => 'Последние матчи';

  @override
  String get mcoinBannerLabel =>
      'CS RENDER — MCOIN: пакеты для премиум-рендеров';

  @override
  String get matchesEmpty => 'У вас пока нет матчей. Обновите страницу.';

  @override
  String get matchesError => 'Не удалось загрузить матчи. Попробуйте ещё раз.';

  @override
  String get matchesLoading => 'Загрузка матчей…';

  @override
  String get reload => 'Обновить';

  @override
  String get newsTitle => 'НОВОСТИ CS2';

  @override
  String get newsSubtitle => 'Официальные обновления от Valve';

  @override
  String get newsLoading => 'Загружаем новости…';

  @override
  String get newsError => 'Не удалось загрузить новости.';

  @override
  String get newsEmpty => 'Новости пока недоступны.';

  @override
  String get newsRetry => 'Повторить';

  @override
  String get newsShowMore => 'Показать ещё';

  @override
  String get newsArticleLoading => 'Загружаем текст новости…';

  @override
  String get newsBack => '← Назад';

  @override
  String get newsBy => 'автор';

  @override
  String get newsReadTime => 'мин чтения';
}
