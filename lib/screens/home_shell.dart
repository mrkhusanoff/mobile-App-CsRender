import 'package:flutter/material.dart';

import '../auth/auth_controller.dart';
import '../data/match_source.dart';
import '../data/news.dart';
import '../l10n/generated/app_localizations.dart';
import 'home_tab.dart';
import 'matches_tab.dart';
import 'news_tab.dart';
import 'profile_tab.dart';

/// App frame with the same five sections as the csrender.uz bottom bar.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.auth,
    required this.locale,
    required this.onLocaleChanged,
    this.newsSource,
  });

  final AuthController auth;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  /// Defaults to the live csrender.uz news API.
  final NewsSource? newsSource;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _profileIndex = 4;

  int _index = 0;
  late final NewsSource _news = widget.newsSource ?? HttpNewsSource();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titles = [
      t.navMain,
      t.navMatches,
      t.navNews,
      t.navStatistics,
      t.navProfile,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: switch (_index) {
        0 => const HomeTab(source: SampleMatchSource()),
        1 => const MatchesTab(source: SampleMatchSource()),
        2 => NewsTab(source: _news),
        _profileIndex => ProfileTab(
            auth: widget.auth,
            locale: widget.locale,
            onLocaleChanged: widget.onLocaleChanged,
          ),
        _ => _ComingSoon(text: t.comingSoon),
      },
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF202833))),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_outlined),
                label: t.navMain),
            NavigationDestination(
                icon: const Icon(Icons.sports_esports_outlined),
                selectedIcon: const Icon(Icons.sports_esports_outlined),
                label: t.navMatches),
            NavigationDestination(
                icon: const Icon(Icons.newspaper_outlined),
                selectedIcon: const Icon(Icons.newspaper_outlined),
                label: t.navNews),
            NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart_outlined),
                label: t.navStatistics),
            NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person_outline),
                label: t.navProfile),
          ],
        ),
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
