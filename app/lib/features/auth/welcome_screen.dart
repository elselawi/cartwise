import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/models.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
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
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pitch = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: kSeed,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.shopping_basket,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.appName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          l10n.welcomeTitle,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.welcomeBody,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        for (final line in [
          l10n.welcomeBullet1,
          l10n.welcomeBullet2,
          l10n.welcomeBullet3,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(line, style: theme.textTheme.bodyLarge)),
              ],
            ),
          ),
      ],
    );

    final form = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.signIn,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.googleOnlyNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            if (_busy) ...[
              const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.waitingForGoogle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.googleWindowHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: _cancel, child: Text(l10n.cancel)),
            ] else ...[
              FilledButton(
                onPressed: _googleSignIn,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1F1F1F),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4285F4),
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'G',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(l10n.continueWithGoogle),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error, height: 1.4),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                l10n.googlePrivacyNote,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: pitch,
                          ),
                        ),
                        Expanded(flex: 4, child: form),
                      ],
                    )
                  : Column(children: [pitch, const SizedBox(height: 32), form]),
            ),
          ),
        ),
      ),
    );
  }
}
