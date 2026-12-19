import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../auth/auth_controller.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_models.dart';
import '../l10n/generated/app_localizations.dart';

/// Entry screen that mirrors the web app's login page (frontend/src/LoginScreen.tsx).
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.auth,
    required this.locale,
    required this.onLocaleChanged,
    this.onPreview,
  });

  final AuthController auth;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  /// Debug builds only: enters the app without signing in. The web shows the same button in dev.
  final VoidCallback? onPreview;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const _languages = [
    ('uz', '🇺🇿', 'O‘zbekcha'),
    ('ru', '🇷🇺', 'Русский'),
    ('en', '🇬🇧', 'English'),
  ];

  // The provider whose sign-in is running; the other buttons wait.
  SignInProvider? _busyProvider;
  AuthFailure? _failure;

  // Same motion as the web logo (login-logo-float): 3.2 s up and down, 10 px.
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _float.repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
      _float.value = 0;
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Future<void> _signIn(SignInProvider provider) async {
    if (_busyProvider != null) return;
    setState(() {
      _busyProvider = provider;
      _failure = null;
    });
    final failure = await widget.auth.signInWith(provider);
    // On success the app swaps this screen out, so only report failures.
    if (!mounted) return;
    setState(() {
      _busyProvider = null;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final selected = _languages.firstWhere(
      (l) => l.$1 == widget.locale.languageCode,
      orElse: () => _languages.first,
    );
    final failure = _failure;
    final failureText = failure == null ? null : authFailureMessage(t, failure);

    return Scaffold(
      backgroundColor: const Color(0xFF080D13),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 0.9,
            colors: [Color(0x77351550), Colors.transparent],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              Row(
                children: [
                  const Text(
                    'CS RENDER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: t.language,
                    onSelected: (code) => widget.onLocaleChanged(Locale(code)),
                    itemBuilder: (_) => [
                      for (final l in _languages)
                        PopupMenuItem<String>(
                          value: l.$1,
                          child: Text('${l.$2}  ${l.$3}'),
                        ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171021),
                        border: Border.all(color: const Color(0xFF49305C)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${selected.$2} ${selected.$1.toUpperCase()}',
                            style: const TextStyle(
                              color: Color(0xFFD9C4EF),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.expand_more,
                            size: 16,
                            color: Color(0xFF9198A7),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: AnimatedBuilder(
                    animation: _float,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(
                        0,
                        -10 * Curves.easeInOut.transform(_float.value),
                      ),
                      child: child,
                    ),
                    child: Image.asset(
                      'assets/images/cs-render-logo-v2.webp',
                      fit: BoxFit.contain,
                      semanticLabel: 'CS Render',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                t.loginTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFF7F3FF),
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                t.loginDescription,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF9198A7),
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 28),
              // Same order as the web: FACEIT, then Steam. Telegram is linked later from the profile.
              _ProviderButton(
                art: 'assets/images/login-faceit.svg',
                mark: 'assets/images/faceit-mark.svg',
                label: t.loginFaceit,
                soonLabel: null,
                border: const Color(0xFF955029),
                scrim: const Color(0xFF301A12),
                base: const [Color(0xFF713312), Color(0xFFB85420)],
                foreground: const Color(0xFFFFF2E9),
                onTap: _busyProvider == null ? () => _signIn(SignInProvider.faceit) : null,
                busy: _busyProvider == SignInProvider.faceit,
              ),
              const SizedBox(height: 12),
              _ProviderButton(
                art: 'assets/images/login-steam.svg',
                mark: 'assets/images/steam-mark.svg',
                label: t.loginSteam,
                soonLabel: null,
                border: const Color(0xFF346485),
                scrim: const Color(0xFF102434),
                base: const [Color(0xFF17354D), Color(0xFF235B78)],
                foreground: const Color(0xFFF5F9FF),
                onTap: _busyProvider == null ? () => _signIn(SignInProvider.steam) : null,
                busy: _busyProvider == SignInProvider.steam,
              ),
              const SizedBox(height: 20),
              Semantics(
                liveRegion: failureText != null,
                child: Text(
                  failureText ?? t.loginNotice,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: failureText == null
                        ? const Color(0xFFCBB4DE)
                        : const Color(0xFFFFB4B4),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: Color(0xFF77828F),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      t.loginFoot,
                      style: const TextStyle(
                        color: Color(0xFF77828F),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => _showPrivacy(context),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFA68CBB),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: Text(t.privacyTitle),
                ),
              ),
              if (kDebugMode && widget.onPreview != null)
                Center(
                  child: TextButton(
                    onPressed: widget.onPreview,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFAC8ACB),
                      textStyle: const TextStyle(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    child: Text(t.loginPreview),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    final t = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFF11101B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF49305C)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.privacyTitle,
                  style: const TextStyle(
                    color: Color(0xFFF0E9F6),
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.privacyNote,
                  style: const TextStyle(
                    color: Color(0xFFBF93DF),
                    fontSize: 12,
                  ),
                ),
                for (final paragraph in [t.privacyP1, t.privacyP2, t.privacyP3])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      paragraph,
                      style: const TextStyle(
                        color: Color(0xFFA9A4B5),
                        fontSize: 13,
                        height: 1.7,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  t.termsTitle,
                  style: const TextStyle(
                    color: Color(0xFFF0E9F6),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    t.termsBody,
                    style: const TextStyle(
                      color: Color(0xFFA9A4B5),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(t.privacyClose),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A provider sign-in button styled like the web login (frontend/src/LoginScreen.css):
/// a gradient base, the platform artwork behind a dark scrim, and the platform mark.
/// With no [onTap] it is dimmed and inert.
class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.art,
    required this.mark,
    required this.label,
    required this.soonLabel,
    required this.border,
    required this.scrim,
    required this.base,
    required this.foreground,
    required this.onTap,
    required this.busy,
  });

  final String art;
  final String mark;
  final String label;

  /// Shown on the right while the provider is unavailable; null hides it.
  final String? soonLabel;
  final Color border;
  final Color scrim;
  final List<Color> base;
  final Color foreground;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.8,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 60,
              // Clip the artwork and scrim to the rounded shape, and paint the border above them.
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: base,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SvgPicture.asset(art, fit: BoxFit.fitHeight),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            scrim,
                            scrim.withAlpha(0xC9),
                            scrim.withAlpha(0x8C),
                          ],
                          stops: const [0.12, 0.6, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            mark,
                            width: 27,
                            height: 27,
                            colorFilter: ColorFilter.mode(
                              foreground,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(
                                color: foreground,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (busy)
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: foreground,
                              ),
                            )
                          else if (soonLabel != null)
                            Text(
                              soonLabel!,
                              style: TextStyle(color: foreground, fontSize: 11),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
