import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

/// App frame with the same four main sections as the csrender.uz bottom bar.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.locale,
    required this.onLocaleChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titles = [t.navMain, t.navMatches, t.navHighlights, t.navProfile];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: _index == 3
          ? _ProfilePlaceholder(
              locale: widget.locale,
              onLocaleChanged: widget.onLocaleChanged,
            )
          : _ComingSoon(text: t.comingSoon),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: t.navMain),
          NavigationDestination(
              icon: const Icon(Icons.sports_esports_outlined),
              selectedIcon: const Icon(Icons.sports_esports),
              label: t.navMatches),
          NavigationDestination(
              icon: const Icon(Icons.movie_outlined),
              selectedIcon: const Icon(Icons.movie),
              label: t.navHighlights),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: t.navProfile),
        ],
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
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder({
    required this.locale,
    required this.onLocaleChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(t.signInTitle, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        // Enabled once the backend offers a mobile sign-in flow.
        FilledButton.icon(
          onPressed: null,
          icon: const Icon(Icons.send),
          label: Text(t.signInWithTelegram),
        ),
        const SizedBox(height: 32),
        Text(t.language, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            // Language names are shown in their own language on purpose.
            ButtonSegment(value: 'uz', label: Text('O‘zbekcha')),
            ButtonSegment(value: 'ru', label: Text('Русский')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {locale.languageCode},
          onSelectionChanged: (value) => onLocaleChanged(Locale(value.first)),
        ),
      ],
    );
  }
}
