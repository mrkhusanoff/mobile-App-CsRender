import 'package:flutter/material.dart';

import 'l10n/generated/app_localizations.dart';
import 'screens/home_shell.dart';

void main() {
  runApp(const CsRenderApp());
}

/// CSRender brand accent, shared with the web app's `--ui-accent`.
const brandAccent = Color(0xFF7928B8);

class CsRenderApp extends StatefulWidget {
  const CsRenderApp({super.key});

  @override
  State<CsRenderApp> createState() => _CsRenderAppState();
}

class _CsRenderAppState extends State<CsRenderApp> {
  // Uzbek is the default, matching the web app; the user can switch in Profile.
  Locale _locale = const Locale('uz');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandAccent,
          brightness: Brightness.dark,
        ),
      ),
      home: HomeShell(
        locale: _locale,
        onLocaleChanged: (locale) => setState(() => _locale = locale),
      ),
    );
  }
}
