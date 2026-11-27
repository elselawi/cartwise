import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/models.dart';
import '../../core/haptics.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../widgets/brand_widgets.dart';
import '../../l10n/app_localizations.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _busy = false;
  String? _error;
  int _attempt = 0;

  @override
  void dispose() {
    _attempt++;
    super.dispose();
  }

  Future<void> _googleSignIn() async {
    AppHaptics.tap();
    final l10n = AppLocalizations.of(context);
    final api = ref.read(apiClientProvider);
    final controller = ref.read(sessionControllerProvider.notifier);
    final attempt = ++_attempt;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final start = await api.googleStart();
      final url = start['url'] as String?;
      final state = start['state'] as String?;
      if (url == null || state == null) {
        throw ApiException(null, 'google_auth_failed', l10n.googleSignInFailed);
      }
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw ApiException(null, 'launch_failed', l10n.googleSignInFailed);
      }

      final deadline = DateTime.now().add(const Duration(minutes: 6));
      while (mounted &&
          _attempt == attempt &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted || _attempt != attempt) return;
        try {
          final result = await api.googlePoll(state);
          if (result['status'] != 'ok') continue;
          final session = result['session'];
          final token = session is Map ? session['token'] as String? : null;
          if (token == null) {
            throw ApiException(
              null,
              'google_auth_failed',
              l10n.googleSignInFailed,
            );
          }
          await controller.completeGoogleLogin(token);
          if (mounted && _attempt == attempt) {
            setState(() => _busy = false);
          }
          return;
        } on ApiException catch (e) {
          if (e.code == 'google_login_expired' ||
              e.code == 'google_auth_failed' ||
              e.code == 'google_not_configured') {
            rethrow;
          }
          // A transient network/tunnel problem; keep waiting for the browser.
        }
      }
      if (mounted && _attempt == attempt) {
        throw ApiException(
          null,
          'google_login_timeout',
          l10n.googleSignInTimeout,
        );
      }
    } on ApiException catch (e) {
      if (!mounted || _attempt != attempt) return;
      setState(() {
        _error = e.code == 'google_not_configured'
            ? l10n.googleNotConfigured
            : e.message;
      });
    } catch (_) {
      if (!mounted || _attempt != attempt) return;
      setState(() => _error = l10n.googleSignInFailed);
    } finally {
      if (mounted && _attempt == attempt) {
        setState(() => _busy = false);
      }
    }
  }

  void _cancel() {
    _attempt++;
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 940;

    final pitch = _pitch(l10n, theme);
    final form = _signInCard(l10n, theme);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackdrop(
        dark: theme.brightness == Brightness.dark,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final contentWidth = constraints.maxWidth - 40 > 1100
                  ? 1100.0
                  : constraints.maxWidth - 40;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
                child: Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 6,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 36,
                                  ),
                                  child: pitch,
                                ),
                              ),
                              SizedBox(width: 410, child: form),
                            ],
                          )
                        : Column(
                            children: [
                              pitch,
                              const SizedBox(height: 30),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 430,
                                ),
                                child: form,
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _pitch(AppLocalizations l10n, ThemeData theme) {
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppGradients.hero,
                borderRadius: BorderRadius.circular(17),
                boxShadow: AppShadows.glow(AppColors.forest),
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: AppColors.lime,
                size: 27,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.appName.toLowerCase(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.7,
              ),
            ),
            const SizedBox(width: 9),
            const SparkleBadge(label: 'AI'),
          ],
        ),
        const SizedBox(height: 34),
        Eyebrow(l10n.yourKitchenInSync),
        const SizedBox(height: 10),
        Text(
          l10n.welcomeTitle,
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: MediaQuery.sizeOf(context).width >= 940 ? 62 : 40,
            height: 0.98,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 570),
          child: Text(
            l10n.welcomeBody,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _benefit(
              icon: Icons.auto_awesome_rounded,
              text: l10n.welcomeBullet1,
              color: AppColors.mint,
              delay: 220,
            ),
            _benefit(
              icon: Icons.savings_outlined,
              text: l10n.welcomeBullet2,
              color: AppColors.citrus,
              delay: 280,
            ),
            _benefit(
              icon: Icons.wifi_off_rounded,
              text: l10n.welcomeBullet3,
              color: AppColors.coral,
              delay: 340,
            ),
          ],
        ),
      ],
    );
  }

  Widget _benefit({
    required IconData icon,
    required String text,
    required Color color,
    required int delay,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow
            .withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signInCard(AppLocalizations l10n, ThemeData theme) {
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: (dark ? AppColors.nightRaised : Colors.white).withValues(
            alpha: 0.92,
          ),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
          boxShadow: AppShadows.soft(theme.brightness),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppGradients.ai,
                shape: BoxShape.circle,
                boxShadow: AppShadows.glow(AppColors.mint),
              ),
              child: const Icon(
                Icons.eco_rounded,
                color: AppColors.forest,
                size: 30,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.signIn,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.googleOnlyNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            if (_busy) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Column(
                  children: [
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      l10n.waitingForGoogle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.googleWindowHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    TextButton(onPressed: _cancel, child: Text(l10n.cancel)),
                  ],
                ),
              ),
            ] else ...[
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.brightness == Brightness.light
                      ? AppColors.forest
                      : AppColors.lime,
                  foregroundColor: theme.brightness == Brightness.light
                      ? Colors.white
                      : AppColors.forest,
                  minimumSize: const Size(0, 58),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                onPressed: _googleSignIn,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 25,
                      height: 25,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'G',
                        style: TextStyle(
                          color: Color(0xFF4285F4),
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        l10n.continueWithGoogle,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: scheme.onErrorContainer,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                l10n.googlePrivacyNote,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
