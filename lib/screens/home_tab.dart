import 'package:flutter/material.dart';

import '../data/match.dart';
import '../data/match_source.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/match_widgets.dart';

/// Main tab, laid out like the web home page (frontend/src/features/matches/MediaPages.tsx):
/// MCoin banner, platform picker and the recent matches list.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.source});

  final MatchSource source;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const _visibleMatches = 6;

  late Future<List<Match>> _matches = widget.source.fetchMatches();
  String _platform = 'steam';

  void _reload() {
    setState(() => _matches = widget.source.fetchMatches());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const _McoinBanner(),
        const SizedBox(height: 16),
        PlatformPicker(
          selected: _platform,
          onChanged: (value) => setState(() => _platform = value),
        ),
        const SizedBox(height: 24),
        Text(
          t.recentMatches,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<Match>>(
          future: _matches,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return StatusCard(
                loading: true,
                message: t.matchesLoading,
                onReload: _reload,
              );
            }
            if (snapshot.hasError) {
              return StatusCard(
                message: t.matchesError,
                onReload: _reload,
              );
            }
            final matches = snapshot.data ?? const <Match>[];
            if (matches.isEmpty) {
              return StatusCard(
                message: t.matchesEmpty,
                onReload: _reload,
              );
            }
            return Column(
              children: [
                for (final match in matches.take(_visibleMatches))
                  MatchCard(match: match),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _McoinBanner extends StatelessWidget {
  const _McoinBanner();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Semantics(
      label: t.mcoinBannerLabel,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 2172 / 724,
          child: Image.asset(
            'assets/images/mcoin-banner-v3.webp',
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),
        ),
      ),
    );
  }
}

