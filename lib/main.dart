import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'auth/auth_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'data/news.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Date formats for uz and ru, used by the news and matches screens.
  await initializeDateFormatting();
  runApp(const CsRenderApp());
}

/// CSRender brand accent, shared with the web app's `--ui-accent`.
const brandAccent = Color(0xFF7928B8);

// Dark palette taken from the web app (frontend/src/styles, index.css).
const _pageBackground = Color(0xFF070B10);
const _surface = Color(0xFF0B1017);
const _navBackground = Color(0xFF080D13);
const _border = Color(0xFF202833);
const _headerBorder = Color(0xFF1C2430);
const _text = Color(0xFFF5F7FB);
const _muted = Color(0xFF667283);
const _mutedText = Color(0xFF9198A7);
const _activeNav = Color(0xFFB34CFF);

ThemeData _buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: brandAccent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: _activeNav,
    onPrimary: Colors.white,
    surface: _surface,
    onSurface: _text,
    onSurfaceVariant: _mutedText,
    outline: _muted,
    outlineVariant: _border,
  );

  return ThemeData(
    useMaterial3: true,
    // The web app's font (frontend/src/index.css).
    fontFamily: 'Inter',
    colorScheme: scheme,
    scaffoldBackgroundColor: _pageBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: _pageBackground,
      foregroundColor: _text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 56,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: _text,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
      shape: Border(bottom: BorderSide(color: _headerBorder)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 75,
      backgroundColor: _navBackground,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            size: 23,
            color: states.contains(WidgetState.selected) ? _activeNav : _muted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 10,
            color: states.contains(WidgetState.selected) ? _activeNav : _muted,
          )),
    ),
  );
}

class CsRenderApp extends StatefulWidget {
  const CsRenderApp({super.key, this.newsSource, this.auth});

  /// Overrides the news API, used by tests.
  final NewsSource? newsSource;

  /// Overrides the sign-in controller, used by tests. Defaults to the live csrender.uz flow.
  final AuthController? auth;

  @override
  State<CsRenderApp> createState() => _CsRenderAppState();
}

class _CsRenderAppState extends State<CsRenderApp> {
  // Uzbek is the default, matching the web app; the user can switch in Profile.
  Locale _locale = const Locale('uz');
  late final AuthController _auth = widget.auth ?? AuthController.live();
  // Debug builds only: lets a developer see the app without signing in.
  bool _preview = false;

  @override
  void initState() {
    super.initState();
    _auth.restore();
  }

  @override
  void dispose() {
    if (widget.auth == null) _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: _buildTheme(),
      home: ListenableBuilder(
        listenable: _auth,
        builder: (context, _) {
          if (_auth.status == AuthStatus.restoring) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (_auth.status == AuthStatus.signedIn || _preview) {
            return HomeShell(
              auth: _auth,
              locale: _locale,
              onLocaleChanged: (locale) => setState(() => _locale = locale),
              newsSource: widget.newsSource,
            );
          }
          return LoginScreen(
            auth: _auth,
            locale: _locale,
            onLocaleChanged: (locale) => setState(() => _locale = locale),
            onPreview: kDebugMode ? () => setState(() => _preview = true) : null,
          );
        },
      ),
    );
  }
}
