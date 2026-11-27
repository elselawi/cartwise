import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  final _keyController = TextEditingController();
  bool _pasting = false;
  bool _savingKey = false;
  bool _savingBudget = false;
  double? _budget;
  Map<String, dynamic>? _lastKeyInfo;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final house = ref.watch(houseProvider(widget.houseId)).value;
    final session = ref.watch(sessionControllerProvider).value;
    final isOwner = _isOwner(session, widget.houseId);
    final statusAsync = ref.watch(aiStatusProvider(widget.houseId));
    final status = statusAsync.value;

    if (house == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(leading: _backButton(), title: Text(l10n.aiSettings)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!isOwner) {
      return _memberView(l10n, house, status, statusAsync);
    }

    final state =
        status?.state ?? (house.aiState.isEmpty ? 'no_key' : house.aiState);
    final byFeature = status?.byFeature ?? const <AiFeatureSpend>[];
    final spend = status?.spendMonthUsd ?? 0;
    final budget =
        _budget ?? status?.budgetUsd ?? microsToUsd(house.aiBudgetUsdMicros);
    final pct = budget <= 0 ? 1.0 : spend / budget;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: _backButton(),
        title: Text(l10n.aiSettings),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: () => unawaited(_refresh()),
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _stateBanner(l10n, state, pct),
                if (statusAsync.hasError) ...[
                  const SizedBox(height: 12),
                  _statusErrorCard(l10n, statusAsync.error),
                ],
                const SizedBox(height: 12),
                _keyCard(l10n, status, state),
                const SizedBox(height: 12),
                _budgetCard(l10n, status, state, spend, budget, pct),
                const SizedBox(height: 12),
                _togglesCard(l10n, house),
                const SizedBox(height: 12),
                _spendCard(l10n, byFeature),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.aiDisclosure,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _memberView(
    AppLocalizations l10n,
    House house,
    AiStatus? status,
    AsyncValue<AiStatus> statusAsync,
  ) {
    final state = status?.state ?? house.aiState;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(leading: _backButton(), title: Text(l10n.aiSettings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lock_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.aiManagedByOwner,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(l10n.aiOwnerOnlyBody),
                      const SizedBox(height: 16),
                      Chip(
                        avatar: Icon(
                          state == 'ok'
                              ? Icons.check_circle
                              : Icons.info_outline,
                          size: 18,
                        ),
                        label: Text(aiStateLabel(l10n, state, isOwner: false)),
                      ),
                      if (statusAsync.hasError) ...[
                        const SizedBox(height: 12),
                        Text(
                          l10n.aiStatusUnavailableShort,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stateBanner(AppLocalizations l10n, String state, double pct) {
    final scheme = Theme.of(context).colorScheme;
    late final Color background;
    late final Color foreground;
    late final IconData icon;
    late final String title;
    late final String body;

    if (state == 'key_error') {
      background = scheme.errorContainer;
      foreground = scheme.onErrorContainer;
      icon = Icons.key_off;
      title = l10n.aiKeyProblem;
      body = l10n.aiKeyProblemBody;
    } else if (state == 'paused_budget') {
      background = scheme.tertiaryContainer;
      foreground = scheme.onTertiaryContainer;
      icon = Icons.pause_circle_outline;
      title = l10n.aiPaused;
      body = l10n.aiBudgetPausedBody;
    } else if (state == 'no_key') {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
      icon = Icons.vpn_key_off_outlined;
      title = l10n.noKeyOwner;
      body = l10n.aiNoKeyBody;
    } else if (pct >= 0.9) {
      background = scheme.tertiaryContainer;
      foreground = scheme.onTertiaryContainer;
      icon = Icons.warning_amber_outlined;
      title = l10n.aiNearlyUsed;
      body = l10n.aiNearlyUsedBody;
    } else if (pct >= 0.8) {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
      icon = Icons.account_balance_wallet_outlined;
      title = l10n.budgetWarning;
      body = l10n.aiLimitsBody;
    } else {
      background = scheme.primaryContainer;
      foreground = scheme.onPrimaryContainer;
      icon = Icons.check_circle_outline;
      title = l10n.aiIsOn;
      body = l10n.aiIsOnBody;
    }

    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: TextStyle(color: foreground)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusErrorCard(AppLocalizations l10n, Object? error) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_off),
        title: Text(l10n.aiStatusUnavailableShort),
        subtitle: Text(
          error is ApiException && error.isOffline
              ? l10n.offlineKeyRefresh
              : errorMessage(error ?? l10n.error),
        ),
        trailing: TextButton(
          onPressed: () => unawaited(_refresh()),
          child: Text(l10n.retry),
        ),
      ),
    );
  }

  Widget _keyCard(AppLocalizations l10n, AiStatus? status, String state) {
    final hasKey =
        status?.hasKey ??
        (_lastKeyInfo != null ||
            state == 'ok' ||
            state == 'key_error' ||
            state == 'paused_budget');
    final last4 = status?.last4 ?? _lastKeyInfo?['last4']?.toString();
    final rawLabel = status?.label ?? _lastKeyInfo?['label']?.toString();
    final label = rawLabel != null && rawLabel.startsWith('sk-or-')
        ? null
        : rawLabel;
    final credit =
        status?.limitRemainingUsd ??
        (_lastKeyInfo?['limitRemainingUsd'] as num?)?.toDouble();
    final lowCredit = credit != null && credit < 0.05;

    return _SettingsCard(
      title: l10n.aiKey,
      children: [
        if (hasKey) ...[
          ListTile(
            leading: const Icon(Icons.vpn_key_outlined),
            title: Text(l10n.aiKeySet),
            subtitle: Text(
              [
                if (label != null && label.isNotEmpty) label,
                if (last4 != null && last4.isNotEmpty) '•••• $last4',
              ].join(' · '),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: Text(l10n.creditRemaining),
            subtitle: Text(
              credit == null ? l10n.notReportedByOpenRouter : _usd(credit),
            ),
          ),
          if (lowCredit)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.keyLow(_usd(credit)),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _savingKey
                      ? null
                      : () {
                          setState(() => _pasting = !_pasting);
                          _keyController.clear();
                        },
                  icon: const Icon(Icons.sync_alt),
                  label: Text(l10n.replace),
                ),
                TextButton.icon(
                  onPressed: _savingKey ? null : _removeKey,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.removeKey),
                ),
              ],
            ),
          ),
          if (_pasting) ...[
            const SizedBox(height: 8),
            _keyEntry(
              l10n,
              hint: l10n.pasteReplacementKey,
              onCancel: () {
                setState(() {
                  _pasting = false;
                  _keyController.clear();
                });
              },
            ),
          ],
        ] else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(l10n.aiSetupBody),
          ),
          _keyEntry(l10n, hint: 'sk-or-v1-…'),
          const SizedBox(height: 4),
        ],
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 8,
          ),
          child: Text(
            l10n.keyStoredNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _keyEntry(
    AppLocalizations l10n, {
    required String hint,
    VoidCallback? onCancel,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _keyController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.none,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.aiKey,
              hintText: hint,
              prefixIcon: const Icon(Icons.key),
            ),
            onSubmitted: (_) => _saveKey(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (onCancel != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _savingKey ? null : onCancel,
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: _savingKey ? null : _saveKey,
                  icon: _savingKey
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.verified_outlined),
                  label: Text(l10n.verify),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.openRouterHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _budgetCard(
    AppLocalizations l10n,
    AiStatus? status,
    String state,
    double spend,
    double budget,
    double pct,
  ) {
    final ratio = budget <= 0 ? 1.0 : (spend / budget).clamp(0.0, 1.0);
    final wording = state == 'paused_budget' || pct >= 1
        ? l10n.aiPaused
        : pct >= 0.9
        ? l10n.aiNearlyUsedBody
        : pct >= 0.8
        ? l10n.budgetWarning
        : l10n.pauseAtCap;

    return _SettingsCard(
      title: l10n.monthlyBudget,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.spendThisMonthOf(_usd(spend), _usd(budget)),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                '${(ratio * 100).round()}%',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: ratio >= 0.9
                  ? Theme.of(context).colorScheme.error
                  : ratio >= 0.8
                  ? Theme.of(context).colorScheme.tertiary
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(wording, style: Theme.of(context).textTheme.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: budget.clamp(0.0, 50.0).toDouble(),
                  min: 0,
                  max: 50,
                  divisions: 50,
                  label: _usd(budget, digits: 0),
                  onChanged: _savingBudget
                      ? null
                      : (value) =>
                            setState(() => _budget = value.roundToDouble()),
                  onChangeEnd: _savingBudget
                      ? null
                      : (value) => _saveBudget(value),
                ),
              ),
              Text(
                _usd(budget, digits: 0),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              IconButton(
                tooltip: l10n.setExactAmount,
                onPressed: _savingBudget ? null : () => _askBudget(budget),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
        if (_savingBudget)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: LinearProgressIndicator(),
          ),
        if (status == null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              bottom: 8,
            ),
            child: Text(
              l10n.spendKeyNeedConnection,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _togglesCard(AppLocalizations l10n, House house) {
    final settings = _safeMap(house.settingsJson);
    return _SettingsCard(
      title: l10n.aiSettings,
      children: [
        SwitchListTile(
          title: Text(l10n.photos),
          subtitle: Text(l10n.illustrativePictures),
          value: _flag(settings, 'photos'),
          onChanged: (value) => unawaited(_toggle(house, 'photos', value)),
        ),
        SwitchListTile(
          title: Text(l10n.prices),
          subtitle: Text(l10n.estimatedPrices),
          value: _flag(settings, 'prices'),
          onChanged: (value) => unawaited(_toggle(house, 'prices', value)),
        ),
        SwitchListTile(
          title: Text(l10n.altHints),
          subtitle: Text(l10n.cheaperAlternative),
          value: _flag(settings, 'altHints'),
          onChanged: (value) => unawaited(_toggle(house, 'altHints', value)),
        ),
        SwitchListTile(
          title: Text(l10n.autocomplete),
          subtitle: Text(l10n.countrySuggestions),
          value: _flag(settings, 'aiAutocomplete'),
          onChanged: (value) =>
              unawaited(_toggle(house, 'aiAutocomplete', value)),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 4,
          ),
          child: Text(
            l10n.featuresOffNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _spendCard(AppLocalizations l10n, List<AiFeatureSpend> byFeature) {
    final sorted = [...byFeature]
      ..sort((a, b) => b.costUsd.compareTo(a.costUsd));
    return _SettingsCard(
      title: l10n.spendByFeature,
      children: [
        if (sorted.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(l10n.noAiSpend),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.feature,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    l10n.calls,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                SizedBox(
                  width: 78,
                  child: Text(
                    l10n.cost,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
          for (final feature in sorted)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(_featureLabel(l10n, feature.feature))),
                  SizedBox(
                    width: 56,
                    child: Text('${feature.calls}', textAlign: TextAlign.end),
                  ),
                  SizedBox(
                    width: 78,
                    child: Text(
                      _usd(
                        feature.costUsd,
                        digits: feature.costUsd < 0.01 ? 4 : 2,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _refresh() async {
    ref.invalidate(aiStatusProvider(widget.houseId));
    try {
      await ref.read(syncEngineProvider).syncNow();
    } catch (_) {
      // The status card surfaces connection errors.
    }
  }

  Future<void> _saveKey() async {
    final l10n = AppLocalizations.of(context);
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      _snack(l10n.pasteKeyFirst, error: true);
      return;
    }
    setState(() => _savingKey = true);
    try {
      final result = await ref
          .read(apiClientProvider)
          .setAiKey(widget.houseId, key);
      _keyController.clear();
      if (!mounted) return;
      setState(() {
        _pasting = false;
        _lastKeyInfo = result;
      });
      ref.invalidate(aiStatusProvider(widget.houseId));
      await ref.read(syncEngineProvider).syncNow();
      if (!mounted) return;
      final last4 = result['last4']?.toString();
      _snack(
        last4 == null
            ? l10n.keyVerifiedSaved
            : l10n.keyVerifiedSavedLast4(last4),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(_keyError(e), error: true);
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingKey = false);
    }
  }

  String _keyError(ApiException error) {
    final lower = error.message.toLowerCase();
    if (lower.contains('management') || lower.contains('provisioning')) {
      return AppLocalizations.of(context).managementKeyError;
    }
    if (error.isOffline) {
      return '${AppLocalizations.of(context).verifyKeyOffline} ${error.message}';
    }
    return error.message;
  }

  Future<void> _removeKey() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.removeKeyQuestion,
      message: l10n.removeKeyMessage,
      confirmLabel: l10n.removeKey,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _savingKey = true);
    try {
      await ref.read(apiClientProvider).removeAiKey(widget.houseId);
      if (!mounted) return;
      setState(() {
        _pasting = false;
        _lastKeyInfo = null;
      });
      ref.invalidate(aiStatusProvider(widget.houseId));
      await ref.read(syncEngineProvider).syncNow();
      if (mounted) _snack(l10n.aiKeyRemoved);
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(
        e.isOffline ? '${l10n.removingKeyOffline} ${e.message}' : e.message,
        error: true,
      );
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingKey = false);
    }
  }

  Future<void> _askBudget(double current) async {
    final l10n = AppLocalizations.of(context);
    var text = current.toStringAsFixed(2);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.monthlyBudget),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.usdPerMonth,
            prefixText: r'$ ',
          ),
          onChanged: (input) => text = input,
          onFieldSubmitted: (input) =>
              Navigator.pop(dialogContext, input.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    final value = double.tryParse(result.replaceAll(',', '.'));
    if (value == null || value < 0 || value > 50) {
      _snack(l10n.enterBudgetRange, error: true);
      return;
    }
    await _saveBudget(value);
  }

  Future<void> _saveBudget(double value) async {
    final l10n = AppLocalizations.of(context);
    final rounded = (value.clamp(0.0, 50.0) * 100).roundToDouble() / 100;
    setState(() {
      _savingBudget = true;
      _budget = rounded;
    });
    try {
      await ref
          .read(apiClientProvider)
          .patchAiSettings(widget.houseId, monthlyBudgetUsd: rounded);
      ref.invalidate(aiStatusProvider(widget.houseId));
      await ref.read(syncEngineProvider).syncNow();
      if (!mounted) return;
      setState(() => _budget = null);
      _snack(l10n.monthlyBudgetSet(_usd(rounded, digits: 2)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _budget = null);
      if (e.isOffline) {
        _snack('${l10n.budgetOffline} ${e.message}', error: true);
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _budget = null);
      _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _savingBudget = false);
    }
  }

  Future<void> _toggle(House house, String key, bool value) async {
    final latest = await ref.read(databaseProvider).houseById(widget.houseId);
    final settings = _safeMap(latest?.settingsJson ?? house.settingsJson);
    settings[key] = value;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchHouseLocal(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          settings: settings,
        );
    engine.schedulePush();
  }

  Widget _backButton() => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/house/${widget.houseId}/settings');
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

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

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
                end: 16,
                bottom: 4,
              ),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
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

Map<String, dynamic> _safeMap(String raw) {
  if (raw.isEmpty) return <String, dynamic>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return decoded.cast<String, dynamic>();
  } catch (_) {
    // A corrupt settings value must never break AI settings.
  }
  return <String, dynamic>{};
}

bool _flag(Map<String, dynamic> settings, String key) {
  final value = settings[key];
  return value is bool ? value : true;
}

String _usd(double value, {int digits = 2}) {
  if (!value.isFinite) return '\$0';
  final fixed = value.toStringAsFixed(digits);
  final parts = fixed.split('.');
  final whole = parts.first;
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  final formatted = parts.length > 1 && digits > 0
      ? '\$$buffer.${parts[1]}'
      : '\$$buffer';
  return '\u2066$formatted\u2069';
}

String _featureLabel(AppLocalizations l10n, String feature) {
  switch (feature) {
    case 'enrich':
      return l10n.aiFeatureEnrichment;
    case 'market':
      return l10n.aiFeaturePrices;
    case 'jev':
      return l10n.aiFeatureDecisionsJev;
    case 'autocomplete':
      return l10n.aiFeatureAutocomplete;
    case 'photo':
      return l10n.aiFeaturePhotos;
    case 'meal':
      return l10n.aiFeatureMeals;
    case 'substitutes':
      return l10n.aiFeatureSubstitutes;
    case 'assistant':
      return l10n.aiFeatureAssistant;
    case 'receipt':
      return l10n.aiFeatureReceipts;
    case 'photo_add':
      return l10n.aiFeaturePhotoAdd;
    case 'live_price':
      return l10n.aiFeatureLivePrice;
    default:
      final readable = feature.replaceAll('_', ' ');
      return readable.isEmpty
          ? feature
          : readable[0].toUpperCase() + readable.substring(1);
  }
}
