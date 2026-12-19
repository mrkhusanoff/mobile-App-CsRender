import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/match.dart';
import '../data/match_source.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/match_widgets.dart';

/// Matches tab, laid out like the web matches page (MatchesPage in
/// frontend/src/features/matches/MediaPages.tsx): platform picker and the
/// matches grouped by date, newest first, at most 10 entries.
class MatchesTab extends StatefulWidget {
  const MatchesTab({super.key, required this.source});

  final MatchSource source;

  @override
  State<MatchesTab> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<MatchesTab> {
  static const _visibleMatches = 10;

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
        PlatformPicker(
          selected: _platform,
          onChanged: (value) => setState(() => _platform = value),
        ),
        const SizedBox(height: 16),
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
              return StatusCard(message: t.matchesError, onReload: _reload);
            }
            final matches = snapshot.data ?? const <Match>[];
            if (matches.isEmpty) {
              return StatusCard(message: t.matchesEmpty, onReload: _reload);
            }
            return _GroupedMatches(
              matches: matches.take(_visibleMatches).toList(),
            );
          },
        ),
      ],
    );
  }
}

/// Shows a date heading before the first match of each day.
class _GroupedMatches extends StatelessWidget {
  const _GroupedMatches({required this.matches});

  final List<Match> matches;

  @override
  Widget build(BuildContext context) {
    final headingStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          color: const Color(0xFF9198A7),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        );
    final children = <Widget>[];
    DateTime? previousDay;
    for (final match in matches) {
      final day = DateTime(match.date.year, match.date.month, match.date.day);
      if (day != previousDay) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(DateFormat('dd.MM.yyyy').format(day), style: headingStyle),
        ));
        previousDay = day;
      }
      children.add(MatchCard(match: match));
    }
    return Column(children: children);
  }
}
