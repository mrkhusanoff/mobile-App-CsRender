import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CSRender'**
  String get appTitle;

  /// No description provided for @navMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get navMain;

  /// No description provided for @navMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get navMatches;

  /// No description provided for @navNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get navNews;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This section is under construction.'**
  String get comingSoon;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to CSRender'**
  String get signInTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s grow together'**
  String get loginTitle;

  /// No description provided for @loginDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect your account to see your statistics and highlights.'**
  String get loginDescription;

  /// No description provided for @loginSteam.
  ///
  /// In en, this message translates to:
  /// **'Continue with Steam'**
  String get loginSteam;

  /// No description provided for @loginFaceit.
  ///
  /// In en, this message translates to:
  /// **'Continue with FACEIT'**
  String get loginFaceit;

  /// No description provided for @loginSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get loginSoon;

  /// No description provided for @loginNotice.
  ///
  /// In en, this message translates to:
  /// **'Connect your Steam account to continue.'**
  String get loginNotice;

  /// No description provided for @authExpired.
  ///
  /// In en, this message translates to:
  /// **'The sign-in link has expired. Try again.'**
  String get authExpired;

  /// No description provided for @authProviderFailed.
  ///
  /// In en, this message translates to:
  /// **'The platform did not confirm the sign-in. Try again.'**
  String get authProviderFailed;

  /// No description provided for @authHumanVerification.
  ///
  /// In en, this message translates to:
  /// **'Complete the verification on the website first, then try again.'**
  String get authHumanVerification;

  /// No description provided for @authAccountConflict.
  ///
  /// In en, this message translates to:
  /// **'This Steam account is already linked to another profile.'**
  String get authAccountConflict;

  /// No description provided for @authTelegramConflict.
  ///
  /// In en, this message translates to:
  /// **'This Telegram account already has its own profile. Profiles are not merged automatically.'**
  String get authTelegramConflict;

  /// No description provided for @authNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network problem. Check your connection and try again.'**
  String get authNetwork;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get authSessionExpired;

  /// No description provided for @authInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get authInvalidRequest;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @linkConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get linkConnected;

  /// No description provided for @linkNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get linkNotConnected;

  /// No description provided for @profileLinkTelegram.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram'**
  String get profileLinkTelegram;

  /// No description provided for @profileLinkTelegramHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Connect your account to Telegram.'**
  String get profileLinkTelegramHint;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @telegramLinkedDone.
  ///
  /// In en, this message translates to:
  /// **'Telegram connected.'**
  String get telegramLinkedDone;

  /// No description provided for @loginFoot.
  ///
  /// In en, this message translates to:
  /// **'Sign in securely with your account'**
  String get loginFoot;

  /// No description provided for @loginPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview the app'**
  String get loginPreview;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyTitle;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Data use and security'**
  String get privacyNote;

  /// No description provided for @privacyP1.
  ///
  /// In en, this message translates to:
  /// **'CS RENDER uses your Telegram user ID, linked Steam profile and match statistics to identify your account and display statistics and highlights. Steam sign-in takes place on Steam’s website.'**
  String get privacyP1;

  /// No description provided for @privacyP2.
  ///
  /// In en, this message translates to:
  /// **'We use your data only to provide the service and for the purposes described in this policy. We do not perform actions on your account without your authorization.'**
  String get privacyP2;

  /// No description provided for @privacyP3.
  ///
  /// In en, this message translates to:
  /// **'We take technical and organizational measures to protect your data. However, we cannot guarantee absolute security. These terms do not limit our liability under applicable law.'**
  String get privacyP3;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsTitle;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'If you discover a vulnerability, report it to us without exploiting it or accessing other users’ data. Damaging the system and obtaining data without authorization are prohibited.'**
  String get termsBody;

  /// No description provided for @privacyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get privacyClose;

  /// No description provided for @recentMatches.
  ///
  /// In en, this message translates to:
  /// **'Recent Matches'**
  String get recentMatches;

  /// No description provided for @mcoinBannerLabel.
  ///
  /// In en, this message translates to:
  /// **'CS RENDER — MCOIN: packages for premium renders'**
  String get mcoinBannerLabel;

  /// No description provided for @matchesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no matches yet. Refresh the page.'**
  String get matchesEmpty;

  /// No description provided for @matchesError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your matches. Please try again.'**
  String get matchesError;

  /// No description provided for @matchesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your matches…'**
  String get matchesLoading;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'CS2 NEWS'**
  String get newsTitle;

  /// No description provided for @newsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official updates from Valve'**
  String get newsSubtitle;

  /// No description provided for @newsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading latest news…'**
  String get newsLoading;

  /// No description provided for @newsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load news.'**
  String get newsError;

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No news available right now.'**
  String get newsEmpty;

  /// No description provided for @newsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get newsRetry;

  /// No description provided for @newsShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get newsShowMore;

  /// No description provided for @newsArticleLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the article…'**
  String get newsArticleLoading;

  /// No description provided for @newsBack.
  ///
  /// In en, this message translates to:
  /// **'← Back'**
  String get newsBack;

  /// No description provided for @newsBy.
  ///
  /// In en, this message translates to:
  /// **'by'**
  String get newsBy;

  /// No description provided for @newsReadTime.
  ///
  /// In en, this message translates to:
  /// **'min read'**
  String get newsReadTime;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
