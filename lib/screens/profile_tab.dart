import 'package:flutter/material.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_models.dart';
import '../l10n/generated/app_localizations.dart';

/// Profile section: account status, optional Telegram linking, language and sign-out.
class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.auth,
    required this.locale,
    required this.onLocaleChanged,
  });

  final AuthController auth;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        final t = AppLocalizations.of(context);
        final theme = Theme.of(context);
        final account = auth.account;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (account == null) ...[
              Text(
                t.signInTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: auth.busy ? null : () => _signIn(context, SignInProvider.faceit),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: const Color(0xFF713312),
                  foregroundColor: const Color(0xFFFFF2E9),
                ),
                child: Text(t.loginFaceit),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: auth.busy ? null : () => _signIn(context, SignInProvider.steam),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: const Color(0xFF17354D),
                  foregroundColor: const Color(0xFFF5F9FF),
                ),
                child: Text(t.loginSteam),
              ),
            ] else ...[
              Text(
                t.profileAccount,
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                account.username.isEmpty ? t.appTitle : account.username,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              _LinkRow(label: 'Steam', linked: account.steamLinked),
              _LinkRow(label: 'FACEIT', linked: account.faceitLinked),
              _LinkRow(label: 'Telegram', linked: account.telegramLinked),
              if (!account.telegramLinked) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: auth.busy ? null : () => _linkTelegram(context),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(t.profileLinkTelegram),
                ),
                const SizedBox(height: 6),
                Text(
                  t.profileLinkTelegramHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: auth.busy ? null : () => auth.signOut(),
                child: Text(t.profileSignOut),
              ),
            ],
            const SizedBox(height: 24),
            Text(t.language, style: theme.textTheme.titleMedium),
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
      },
    );
  }

  Future<void> _signIn(BuildContext context, SignInProvider provider) async {
    final failure = await auth.signInWith(provider);
    if (!context.mounted || failure == null) return;
    _report(context, failure);
  }

  Future<void> _linkTelegram(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final failure = await auth.linkTelegram();
    if (!context.mounted) return;
    if (failure == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.telegramLinkedDone)));
      return;
    }
    _report(context, failure);
  }

  void _report(BuildContext context, AuthFailure failure) {
    final message = authFailureMessage(AppLocalizations.of(context), failure);
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.linked});

  final String label;
  final bool linked;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          Text(
            linked ? t.linkConnected : t.linkNotConnected,
            style: TextStyle(
              color: linked ? const Color(0xFF36D584) : theme.colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
