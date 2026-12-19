import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/match.dart';
import '../l10n/generated/app_localizations.dart';

/// Widgets shared by the home and matches tabs. They follow the web app's
/// match cards and platform picker (frontend/src/features/matches/MediaPages.tsx).

class PlatformPicker extends StatelessWidget {
  const PlatformPicker({
    super.key,required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PlatformButton(
            label: 'STEAM',
            icon: Icons.videogame_asset,
            selected: selected == 'steam',
            onTap: () => onChanged('steam'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          // FACEIT is not enabled yet, as on the web app.
          child: _PlatformButton(
            label: 'FACEIT',
            icon: Icons.sports_esports,
            selected: false,
            onTap: null,
          ),
        ),
      ],
    );
  }
}

class _PlatformButton extends StatelessWidget {
  const _PlatformButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = onTap == null
        ? scheme.onSurfaceVariant.withValues(alpha: 0.5)
        : selected
            ? scheme.primary
            : scheme.onSurfaceVariant;
    return Material(
      color: selected ? const Color(0xFF1A1030) : const Color(0xFF0E1420),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : const Color(0xFF202833),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final color = _resultColor(match.result);
    final date = DateFormat('dd.MM.yyyy HH:mm').format(match.date);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0B1017), Color(0xFF111826)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.map ?? '—',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Text(
                date,
                style: const TextStyle(color: Color(0xFF9198A7), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                match.score,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Text(
                match.result ?? '--',
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          if (match.statsReady) ...[
            const SizedBox(height: 6),
            Text(
              'K ${match.kills ?? '-'}   D ${match.deaths ?? '-'}   A ${match.assists ?? '-'}',
              style: const TextStyle(color: Color(0xFF9198A7), fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  static Color _resultColor(String? result) {
    switch (result) {
      case 'WIN':
        return const Color(0xFF75E7B2);
      case 'LOSS':
        return const Color(0xFFFF8DA7);
      case 'DRAW':
        return const Color(0xFFFBBF24);
      default:
        return const Color(0xFF667283);
    }
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    this.loading = false,
    required this.message,
    required this.onReload,
  });

  final bool loading;
  final String message;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1420),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF202833)),
      ),
      child: Column(
        children: [
          if (loading)
            const CircularProgressIndicator()
          else
            const Icon(Icons.sports_esports_outlined,
                size: 30, color: Color(0xFF667283)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9198A7), height: 1.5),
          ),
          if (!loading) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onReload,
              child: Text(t.reload),
            ),
          ],
        ],
      ),
    );
  }
}
