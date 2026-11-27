import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  List<Map<String, dynamic>> _invites = const [];
  bool _loadingInvites = false;
  bool _invitesLoaded = false;
  bool _working = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final house = ref.watch(houseProvider(widget.houseId)).value;
    final session = ref.watch(sessionControllerProvider).value;
    final members =
        ref.watch(membersProvider(widget.houseId)).value ?? const <Member>[];
    final isOwner = _isOwner(session, widget.houseId);
    final currentUserId = session?.user?.id;

    if (isOwner && !_invitesLoaded && !_loadingInvites) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadInvites());
    }

    final activeInvite = _activeInvite();
    final locale = house?.language == 'ar' ? 'ar' : 'en';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/house/${widget.houseId}/settings');
            }
          },
        ),
        title: Text(l10n.members),
        actions: [
          if (isOwner)
            IconButton(
              tooltip: l10n.refresh,
              onPressed: _loadingInvites
                  ? null
                  : () {
                      setState(() => _invitesLoaded = false);
                      unawaited(_loadInvites(force: true));
                    },
              icon: const Icon(Icons.refresh),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              if (isOwner) ...[
                _inviteCard(l10n, house?.name ?? '', activeInvite, locale),
                const SizedBox(height: 12),
              ],
              _membersCard(l10n, members, currentUserId, isOwner),
              const SizedBox(height: 12),
              if (isOwner)
                _SettingsCard(
                  title: l10n.transfer,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 16,
                        end: 16,
                        bottom: 12,
                      ),
                      child: Text(
                        l10n.ownerLeaveNote,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                )
              else
                _leaveCard(l10n, house?.name ?? '', currentUserId),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadInvites({bool force = false}) async {
    if (!mounted || _loadingInvites) return;
    final session = ref.read(sessionControllerProvider).value;
    if (!_isOwner(session, widget.houseId)) return;
    if (_invitesLoaded && !force) return;
    setState(() {
      _loadingInvites = true;
      _invitesLoaded = true;
    });
    try {
      final invites = await ref.read(apiClientProvider).invites(widget.houseId);
      if (!mounted) return;
      setState(() => _invites = invites);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (!e.isOffline) _snack(e.message, error: true);
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loadingInvites = false);
    }
  }

  Widget _inviteCard(
    AppLocalizations l10n,
    String houseName,
    Map<String, dynamic>? invite,
    String locale,
  ) {
    final code = invite == null ? null : _codeOf(invite);
    final link = code == null ? null : _inviteLink(code);
    final expires = invite == null ? null : _dateOf(invite['expiresAt']);
    final uses = invite == null ? null : (invite['uses'] as num?)?.toInt();
    final maxUses = invite == null
        ? null
        : (invite['maxUses'] as num?)?.toInt();

    return _SettingsCard(
      title: l10n.invite,
      trailing: _loadingInvites
          ? const Padding(
              padding: EdgeInsetsDirectional.only(end: 16),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : null,
      children: [
        if (_loadingInvites && invite == null)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: LinearProgressIndicator(),
          )
        else if (invite == null || code == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.inviteCodeBody,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _working ? null : _regenerateInvite,
                  icon: const Icon(Icons.person_add_alt_1),
                  label: Text(l10n.generateInviteCode),
                ),
              ],
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              l10n.inviteCode,
              style: Theme.of(context).textTheme.labelLarge,
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SelectableText(
              _formatCode(code),
              textAlign: TextAlign.center,
              textDirection: ui.TextDirection.ltr,
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 3),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: link!,
                version: QrVersions.auto,
                size: 176,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Colors.black,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              [
                if (expires != null) l10n.expiresOn(_dateText(expires, locale)),
                if (uses != null) '$uses/${maxUses ?? 10} uses',
              ].join(' · '),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: () => _copyCode(code),
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(l10n.copyCode),
                ),
                TextButton.icon(
                  onPressed: () => _shareInvite(houseName, link),
                  icon: const Icon(Icons.ios_share, size: 18),
                  label: Text(l10n.shareInvite),
                ),
                OutlinedButton.icon(
                  onPressed: _working ? null : _regenerateInvite,
                  icon: const Icon(Icons.autorenew, size: 18),
                  label: Text(l10n.regenerate),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              bottom: 8,
            ),
            child: Text(
              l10n.codeAnyone,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ],
    );
  }

  Widget _membersCard(
    AppLocalizations l10n,
    List<Member> members,
    String? currentUserId,
    bool isOwner,
  ) {
    return _SettingsCard(
      title: l10n.members,
      children: [
        if (members.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(l10n.noMembers),
          ),
        for (final member in members)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: _hexColor(member.color),
              child: Text(
                _initial(member.displayName),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            title: Row(
              children: [
                Flexible(child: Text(member.displayName)),
                if (member.userId == currentUserId) ...[
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(l10n.youLabel),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ],
            ),
            subtitle: Text(member.role == 'owner' ? l10n.owner : l10n.member),
            trailing: isOwner && !_working && member.userId != currentUserId
                ? PopupMenuButton<_MemberAction>(
                    tooltip: l10n.settings,
                    onSelected: (action) {
                      switch (action) {
                        case _MemberAction.remove:
                          unawaited(_removeMember(member));
                        case _MemberAction.transfer:
                          unawaited(_transferOwnership(member));
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _MemberAction.remove,
                        child: Text(l10n.remove),
                      ),
                      if (member.role != 'owner')
                        PopupMenuItem(
                          value: _MemberAction.transfer,
                          child: Text(l10n.transfer),
                        ),
                    ],
                  )
                : null,
          ),
      ],
    );
  }

  Widget _leaveCard(
    AppLocalizations l10n,
    String houseName,
    String? currentUserId,
  ) {
    return _SettingsCard(
      title: l10n.leaveHouse,
      children: [
        ListTile(
          leading: Icon(
            Icons.logout,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(
            l10n.leaveHouse,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          subtitle: Text(
            'Leave $houseName. You keep your account and can rejoin with a new code.',
          ),
          onTap: currentUserId == null
              ? null
              : () => _leaveHouse(currentUserId),
        ),
      ],
    );
  }

  Future<void> _regenerateInvite() async {
    final l10n = AppLocalizations.of(context);
    final active = _activeInvite();
    if (active != null) {
      final confirmed = await _confirm(
        title: l10n.regenerate,
        message: 'The current code stops working immediately. Share the new one instead.',
        confirmLabel: l10n.regenerate,
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _working = true);
    try {
      final result = await ref
          .read(apiClientProvider)
          .regenerateInvite(widget.houseId);
      if (!mounted) return;
      setState(() {
        _invites = [result];
        _invitesLoaded = true;
      });
      _snack('New invite code created.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Creating an invite needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _removeMember(Member member) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: 'Remove ${member.displayName}?',
      message: 'They lose access to the house immediately. Their own account and data stay intact.',
      confirmLabel: l10n.remove,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _working = true);
    try {
      await ref
          .read(apiClientProvider)
          .removeMember(widget.houseId, member.userId);
      try {
        await ref.read(syncEngineProvider).syncNow();
      } catch (_) {
        // The next sync pulls the updated member list.
      }
      if (!mounted) return;
      _snack('${member.displayName} removed.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Removing a member needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _transferOwnership(Member member) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: 'Make ${member.displayName} the owner?',
      message: 'You will become a regular member and lose owner-only controls. This can be reversed only by the new owner.',
      confirmLabel: l10n.transfer,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _working = true);
    try {
      await ref
          .read(apiClientProvider)
          .transferOwnership(widget.houseId, member.userId);
      try {
        await ref.read(sessionControllerProvider.notifier).refresh();
      } catch (_) {
        ref.invalidate(sessionControllerProvider);
      }
      try {
        await ref.read(syncEngineProvider).syncNow();
      } catch (_) {
        // The next sync pulls the updated member roles.
      }
      if (!mounted) return;
      _snack('${member.displayName} is now the owner.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Transferring ownership needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _leaveHouse(String userId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.leaveHouse,
      message: 'Leave this house? Your own account stays active.',
      confirmLabel: l10n.leaveHouse,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _working = true);
    try {
      await ref.read(apiClientProvider).removeMember(widget.houseId, userId);
      try {
        await ref.read(sessionControllerProvider.notifier).refresh();
      } catch (_) {
        ref.invalidate(sessionControllerProvider);
      }
      await ref.read(activeHouseIdProvider.notifier).clear();
      if (!mounted) return;
      context.go('/onboarding');
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline
            ? 'Leaving a house needs a connection. ${e.message}'
            : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _copyCode(String code) {
    final formatted = _formatCode(code);
    Clipboard.setData(ClipboardData(text: formatted));
    _snack('Invite code $formatted copied.');
  }

  Future<void> _shareInvite(String houseName, String link) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Join $houseName on Cartwise: $link',
          subject: 'Join $houseName on Cartwise',
        ),
      );
    } catch (e) {
      if (mounted) _snack(errorMessage(e), error: true);
    }
  }

  Map<String, dynamic>? _activeInvite() {
    final now = DateTime.now().millisecondsSinceEpoch;
    Map<String, dynamic>? best;
    for (final invite in _invites) {
      if (_codeOf(invite) == null) continue;
      if (invite['revokedAt'] != null) continue;
      final expires = _dateOf(invite['expiresAt']);
      if (expires != null && expires.millisecondsSinceEpoch <= now) continue;
      best ??= invite;
    }
    return best;
  }

  String _inviteLink(String code) {
    final api = ref.read(apiClientProvider);
    String origin = api.baseUrl;
    try {
      origin = Uri.parse(api.baseUrl).origin;
    } catch (_) {
      // Keep the raw base URL if it cannot be parsed.
    }
    return '$origin/join/${_formatCode(code)}';
  }

  String _formatCode(String raw) {
    final clean = raw.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
    if (clean.length == 8) {
      return '${clean.substring(0, 4)}-${clean.substring(4)}';
    }
    return clean.isEmpty ? raw : clean;
  }

  String? _codeOf(Map<String, dynamic> invite) {
    for (final key in const ['code', 'inviteCode', 'codeFormatted']) {
      final value = invite[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    final nested = invite['invite'];
    if (nested is Map) return _codeOf(nested.cast<String, dynamic>());
    return null;
  }

  String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.characters.first.toUpperCase();
  }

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

enum _MemberAction { remove, transfer }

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

bool _isOwner(SessionState? session, String houseId) {
  if (session == null) return false;
  for (final house in session.houses) {
    if (house.id == houseId) return house.role == 'owner';
  }
  return false;
}

Color _hexColor(String? value) {
  if (value == null || value.isEmpty) return kSeed;
  try {
    return Color(int.parse(value.replaceFirst('#', '0xFF')));
  } catch (_) {
    return kSeed;
  }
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
