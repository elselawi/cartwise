import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api/models.dart';
import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

class MeScreen extends ConsumerStatefulWidget {
  const MeScreen({super.key});

  @override
  ConsumerState<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends ConsumerState<MeScreen> {
  List<Map<String, dynamic>> _sessions = const [];
  bool _loadingSessions = false;
  bool _sessionsLoaded = false;
  String? _sessionsError;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sessionAsync = ref.watch(sessionControllerProvider);
    final session = sessionAsync.value;
    final user = session?.user;
    final settings =
        ref.watch(localSettingsProvider).value ?? const LocalSettings();
    final locale = user?.locale == 'ar' ? 'ar' : 'en';

    if (user == null) {
      return Scaffold(
        appBar: AppBar(leading: _backButton(), title: Text(l10n.profile)),
        body: sessionAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'You are signed out.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
      );
    }

    if (!_sessionsLoaded && !_loadingSessions) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadSessions());
    }

    return Scaffold(
      appBar: AppBar(leading: _backButton(), title: Text(l10n.profile)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _profileCard(l10n, user),
              const SizedBox(height: 12),
              _appearanceCard(l10n, settings),
              const SizedBox(height: 12),
              _sessionsCard(l10n, locale),
              const SizedBox(height: 12),
              _securityCard(l10n),
              const SizedBox(height: 12),
              _dataCard(l10n),
              const SizedBox(height: 12),
              _deleteCard(l10n),
              const SizedBox(height: 12),
              _signOutTile(l10n),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Cartwise ${AppConfig.appVersion}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────── profile ─────────

  Widget _profileCard(AppLocalizations l10n, AuthUser user) {
    return _SettingsCard(
      title: l10n.profile,
      children: [
        ListTile(
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: _hexColor(user.color),
            child: Text(
              _initial(user.displayName),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            user.displayName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(user.email),
          trailing: IconButton(
            tooltip: l10n.save,
            onPressed: _busy ? null : () => _editDisplayName(user),
            icon: const Icon(Icons.edit_outlined),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.alternate_email),
          title: Text(l10n.emailLabel),
          subtitle: Text(
            user.emailVerified
                ? '${user.email} · ${l10n.verified}'
                : '${user.email} · ${l10n.notVerified}',
          ),
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l10n.language),
          subtitle: Text(user.locale == 'ar' ? 'العربية' : 'English'),
          trailing: PopupMenuButton<String>(
            tooltip: l10n.language,
            initialValue: user.locale,
            onSelected: (value) => _setLocale(value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'ar', child: Text('العربية')),
            ],
          ),
        ),
        if (!user.emailVerified)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              bottom: 8,
            ),
            child: Text(
              AppLocalizations.of(context).emailVerifyNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Future<void> _editDisplayName(AuthUser user) async {
    final l10n = AppLocalizations.of(context);
    final name = await _askText(
      title: l10n.displayName,
      label: l10n.displayName,
      initial: user.displayName,
      maxLength: 80,
    );
    if (name == null || name.isEmpty || name == user.displayName || !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).patchMe(displayName: name);
      await ref.read(sessionControllerProvider.notifier).refresh();
      if (mounted) _snack('Profile updated.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Changing your profile needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setLocale(String locale) async {
    if (locale.isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).patchMe(locale: locale);
      await ref.read(sessionControllerProvider.notifier).refresh();
      if (mounted) _snack('Language preference saved.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Changing language needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ───────── appearance ─────────

  Widget _appearanceCard(AppLocalizations l10n, LocalSettings settings) {
    return _SettingsCard(
      title: l10n.appearance,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.theme, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.system),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.light),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.dark),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (selection) {
                    if (selection.isEmpty) return;
                    unawaited(
                      ref
                          .read(localSettingsProvider.notifier)
                          .setTheme(selection.first),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: Text(l10n.openKeyboard),
          subtitle: Text(AppLocalizations.of(context).focusAddField),
          value: settings.openKeyboard,
          onChanged: (value) => unawaited(
            ref.read(localSettingsProvider.notifier).setOpenKeyboard(value),
          ),
        ),
        SwitchListTile(
          title: Text(l10n.haptics),
          subtitle: Text(AppLocalizations.of(context).hapticsDesc),
          value: settings.haptics,
          onChanged: (value) => unawaited(
            ref.read(localSettingsProvider.notifier).setHaptics(value),
          ),
        ),
      ],
    );
  }

  // ───────── sessions ─────────

  Widget _sessionsCard(AppLocalizations l10n, String locale) {
    return _SettingsCard(
      title: l10n.sessions,
      trailing: IconButton(
        tooltip: 'Refresh',
        onPressed: _loadingSessions
            ? null
            : () => unawaited(_loadSessions(force: true)),
        icon: _loadingSessions
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.refresh),
      ),
      children: [
        if (_sessionsError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              _sessionsError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (_loadingSessions && _sessions.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: LinearProgressIndicator(),
          )
        else if (_sessions.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              _sessionsError == null
                  ? 'No active sessions.'
                  : 'Sessions could not be loaded.',
            ),
          )
        else
          for (final session in _sessions) _sessionTile(session, locale),
      ],
    );
  }

  Widget _sessionTile(Map<String, dynamic> session, String locale) {
    final id = session['id']?.toString();
    final current = session['current'] == true || session['isCurrent'] == true;
    final device = session['deviceLabel']?.toString();
    final platform = session['platform']?.toString();
    final lastUsed = _dateOf(session['lastUsedAt'] ?? session['createdAt']);
    final title = device == null || device.isEmpty
        ? (platform ?? AppLocalizations.of(context).device)
        : device;
    final l10n = AppLocalizations.of(context);
    final details = [
      if (platform != null && platform.isNotEmpty) platform,
      if (lastUsed != null) l10n.lastUsedOn(_dateText(lastUsed, locale)),
    ].join(' · ');
    return ListTile(
      leading: const Icon(Icons.devices_outlined),
      title: Text(title),
      subtitle: Text(details.isEmpty ? l10n.signedIn : details),
      trailing: current
          ? Chip(
              label: Text(l10n.thisDevice),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            )
          : id == null
          ? null
          : IconButton(
              tooltip: l10n.signOut,
              onPressed: _busy ? null : () => _revokeSession(session),
              icon: const Icon(Icons.logout),
            ),
    );
  }

  Future<void> _loadSessions({bool force = false}) async {
    if (!mounted || _loadingSessions) return;
    if (_sessionsLoaded && !force && _sessions.isNotEmpty) return;
    setState(() {
      _loadingSessions = true;
      _sessionsLoaded = true;
      _sessionsError = null;
    });
    try {
      final sessions = await ref.read(apiClientProvider).sessions();
      if (!mounted) return;
      setState(() => _sessions = sessions);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _sessionsError = e.isOffline
            ? 'Sessions need a connection to refresh.'
            : e.message;
      });
    } catch (e) {
      if (mounted) setState(() => _sessionsError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loadingSessions = false);
    }
  }

  Future<void> _revokeSession(Map<String, dynamic> session) async {
    final l10n = AppLocalizations.of(context);
    final id = session['id']?.toString();
    if (id == null) return;
    final label = session['deviceLabel']?.toString() ?? 'this session';
    final confirmed = await _confirm(
      title: 'Sign out $label?',
      message: 'That device will need to sign in again.',
      confirmLabel: l10n.signOut,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).revokeSession(id);
      if (!mounted) return;
      setState(
        () => _sessions = _sessions
            .where((s) => s['id']?.toString() != id)
            .toList(),
      );
      _snack('Session signed out.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Signing out a session needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ───────── security / data ─────────

  Widget _securityCard(AppLocalizations l10n) {
    return _SettingsCard(
      title: l10n.changePassword,
      children: [
        ListTile(
          leading: const Icon(Icons.lock_reset),
          title: Text(l10n.changePassword),
          subtitle: Text(l10n.atLeast10Chars),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : _changePassword,
        ),
      ],
    );
  }

  Future<void> _changePassword() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _ChangePasswordDialog(
        onSubmit: (current, next) =>
            ref.read(apiClientProvider).changePassword(current, next),
      ),
    );
    if (changed == true && mounted) {
      _snack('Password changed.');
      // Keep the list of sessions honest if the server rotates them.
      unawaited(_loadSessions(force: true));
    }
  }

  Widget _dataCard(AppLocalizations l10n) {
    final privacyUrl = _privacyUrl();
    return _SettingsCard(
      title: l10n.exportData,
      children: [
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: Text(l10n.exportData),
          subtitle: const Text(
            'Download your profile, houses, items, trips and history as JSON',
          ),
          trailing: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.ios_share),
          onTap: _busy ? null : _exportMe,
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(l10n.privacy),
          subtitle: Text(privacyUrl),
          trailing: IconButton(
            tooltip: 'Share',
            onPressed: () => _sharePrivacy(privacyUrl),
            icon: const Icon(Icons.ios_share),
          ),
          onTap: () => _copyPrivacy(privacyUrl),
        ),
      ],
    );
  }

  Future<void> _exportMe() async {
    setState(() => _busy = true);
    try {
      final bytes = await ref.read(apiClientProvider).exportMe();
      if (!mounted) return;
      if (bytes.isEmpty) {
        _snack('The export came back empty. Try again.', error: true);
        return;
      }
      const fileName = 'cartwise-account.json';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, mimeType: 'application/json', name: fileName),
          ],
          fileNameOverrides: const [fileName],
          subject: 'My Cartwise data',
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isOffline) {
        _snack(
          'Exporting your data needs a connection. ${e.message}',
          error: true,
        );
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _deleteCard(AppLocalizations l10n) {
    return _SettingsCard(
      title: 'Danger zone',
      children: [
        ListTile(
          leading: Icon(
            Icons.person_off_outlined,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(
            l10n.deleteAccount,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          subtitle: const Text(
            'Deletes your account and removes you from every house. Owned houses must be transferred or emptied first.',
          ),
          onTap: _busy ? null : _deleteAccount,
        ),
      ],
    );
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    var typed = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.deleteAccount),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This permanently deletes your account. Your display name and email are anonymized, sessions are revoked and you are removed from every house. This cannot be undone.',
              ),
              const SizedBox(height: 8),
              Text(
                'If you own a house with other members, transfer ownership first.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                autocorrect: false,
                onChanged: (value) => setDialogState(() => typed = value),
                decoration: const InputDecoration(
                  labelText: 'Type DELETE to confirm',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: typed.trim() == 'DELETE'
                  ? () => Navigator.pop(dialogContext, true)
                  : null,
              child: Text(l10n.deleteAccount),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(sessionControllerProvider.notifier).deleteAccount();
      if (!mounted) return;
      _snack('Your account has been deleted.');
      context.go('/welcome');
    } on ApiException catch (e) {
      if (!mounted) return;
      final tokenCleared =
          await ref.read(apiClientProvider).tokens.read() == null;
      if (tokenCleared) {
        // The account was deleted; the follow-up logout failed because the
        // server had already revoked the session.
        await _clearLocalSession();
        if (!mounted) return;
        _snack('Your account has been deleted.');
        context.go('/welcome');
        return;
      }
      if (e.statusCode == 409) {
        _snack(e.message, error: true);
      } else if (e.isOffline) {
        _snack(
          'Deleting your account needs a connection. ${e.message}',
          error: true,
        );
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearLocalSession() async {
    try {
      await ref.read(apiClientProvider).tokens.clear();
    } catch (_) {
      // The token is also held in memory by the API client.
    }
    final db = ref.read(databaseProvider);
    await db.deleteSetting('session.user');
    await db.deleteSetting('session.houses');
    await db.deleteSetting('activeHouseId');
    ref.invalidate(sessionControllerProvider);
    ref.invalidate(activeHouseIdProvider);
  }

  Widget _signOutTile(AppLocalizations l10n) {
    return _SettingsCard(
      title: l10n.signOut,
      children: [
        ListTile(
          leading: const Icon(Icons.logout),
          title: Text(l10n.signOut),
          onTap: _busy ? null : _signOut,
        ),
      ],
    );
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.signOut,
      message: AppLocalizations.of(context).signOutQuestion,
      confirmLabel: l10n.signOut,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(sessionControllerProvider.notifier).logout();
      if (!mounted) return;
      context.go('/welcome');
    } catch (e) {
      // ApiClient clears the local token even when the server call fails.
      ref.invalidate(sessionControllerProvider);
      if (!mounted) return;
      _snack('Signed out on this device. ${errorMessage(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ───────── privacy ─────────

  String _privacyUrl() {
    try {
      return '${Uri.parse(AppConfig.apiOrigin).origin}/privacy';
    } catch (_) {
      return '${AppConfig.apiOrigin}/privacy';
    }
  }

  void _copyPrivacy(String url) {
    Clipboard.setData(ClipboardData(text: url));
    _snack('Privacy policy link copied.');
  }

  Future<void> _sharePrivacy(String url) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Cartwise privacy policy: $url',
          subject: 'Cartwise privacy policy',
        ),
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    }
  }

  // ───────── helpers ─────────

  Widget _backButton() => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      if (context.canPop()) {
        context.pop();
        return;
      }
      final active = ref.read(activeHouseIdProvider).value;
      final session = ref.read(sessionControllerProvider).value;
      final houseId =
          active ??
          (session != null && session.houses.isNotEmpty
              ? session.houses.first.id
              : null);
      if (houseId != null) {
        context.go('/house/$houseId/lists');
      } else {
        context.go('/welcome');
      }
    },
  );

  void _snack(String message, {bool error = false}) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? scheme.errorContainer : null,
        showCloseIcon: error,
      ),
    );
  }

  Future<String?> _askText({
    required String title,
    required String label,
    String initial = '',
    int? maxLength,
  }) async {
    final l10n = AppLocalizations.of(context);
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          maxLength: maxLength,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: label),
          onChanged: (text) => value = text,
          onFieldSubmitted: (text) => Navigator.pop(dialogContext, text.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, value.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    String confirmLabel = 'OK',
  }) async {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.onSubmit});
  final Future<void> Function(String current, String next) onSubmit;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_next.text.length < 10) {
      setState(() => _error = 'The new password needs at least 10 characters.');
      return;
    }
    if (_next.text != _confirm.text) {
      setState(() => _error = 'The new passwords do not match.');
      return;
    }
    if (_current.text.isEmpty) {
      setState(() => _error = 'Enter your current password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_current.text, _next.text);
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.isOffline
            ? 'Changing the password needs a connection.'
            : e.message,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '${l10n.error}: ${errorMessage(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.changePassword),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _current,
              autofocus: true,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _next,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                helperText: 'At least 10 characters',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirm,
              obscureText: true,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Repeat new password',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.children,
    this.trailing,
  });
  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 8,
                bottom: 4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

Color _hexColor(String? value) {
  if (value == null || value.isEmpty) return kSeed;
  try {
    return Color(int.parse(value.replaceFirst('#', '0xFF')));
  } catch (_) {
    return kSeed;
  }
}

String _initial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed.characters.first.toUpperCase();
}

DateTime? _dateOf(dynamic value) {
  if (value == null) return null;
  if (value is num) {
    final raw = value.toInt();
    final ms = raw > 0 && raw < 100000000000 ? raw * 1000 : raw;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }
  return DateTime.tryParse(value.toString());
}

String _dateText(DateTime date, String locale) {
  final local = date.toLocal();
  try {
    return DateFormat.yMMMd(locale).add_jm().format(local);
  } catch (_) {
    return DateFormat.yMMMd().add_jm().format(local);
  }
}
