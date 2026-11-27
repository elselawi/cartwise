import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  Map<String, dynamic>? _remote;
  List<Map<String, dynamic>> _priceAlerts = const [];
  Object? _error;
  bool _loaded = false;
  bool _scanningReceipt = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiClientProvider);
      final data = await api.insights(widget.houseId);
      final alerts = await api.priceAlerts(widget.houseId);
      if (alerts.isNotEmpty) {
        unawaited(api.priceAlerts(widget.houseId, markSeen: true));
      }
      if (!mounted) return;
      setState(() {
        _remote = data;
        _priceAlerts = alerts;
        _error = null;
        _loaded = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loaded = true;
      });
    }
  }

  Future<void> _scanReceipt() async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.fromCamera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.fromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1800,
      imageQuality: 82,
    );
    if (file == null || !mounted) return;
    setState(() => _scanningReceipt = true);
    try {
      final bytes = await file.readAsBytes();
      final data = await ref
          .read(apiClientProvider)
          .scanReceipt(widget.houseId, bytes);
      await _load();
      unawaited(ref.read(syncEngineProvider).syncNow());
      if (!mounted) return;
      await _showReceipt(data);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.error}: ${errorMessage(e)}')),
        );
      }
    } finally {
      if (mounted) setState(() => _scanningReceipt = false);
    }
  }

  Future<void> _showReceipt(Map<String, dynamic> data) async {
    final l10n = AppLocalizations.of(context);
    final house = ref.read(houseProvider(widget.houseId)).value;
    if (house == null) return;
    final changes = ((data['priceChanges'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final items = ((data['items'] as List?) ?? const []).whereType<Map>().length;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Text(
                l10n.receiptScanned,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if ((data['storeName'] as String?)?.isNotEmpty ?? false)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(l10n.storeDetected),
                  subtitle: Text(data['storeName'] as String),
                ),
              if (data['totalMinor'] is num)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(l10n.receiptTotal),
                  trailing: Text(
                    moneyText(house, (data['totalMinor'] as num).toInt()),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.shopping_basket_outlined),
                title: Text('$items ${items == 1 ? 'item' : 'items'}'),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.priceChanges,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (changes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l10n.noPriceChanges,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final change in changes)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(change['name']?.toString() ?? ''),
                    subtitle: Text(
                      '${moneyText(house, (change['oldTypMinor'] as num?)?.toInt() ?? 0)} → '
                      '${moneyText(house, (change['newTypMinor'] as num?)?.toInt() ?? 0)}',
                    ),
                    trailing: Text(
                      '${(change['pct'] as num?)?.toStringAsFixed(1) ?? ''}%',
                      style: TextStyle(
                        color: (change['pct'] as num?) != null &&
                                (change['pct'] as num) > 0
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final house = ref.watch(houseProvider(widget.houseId)).value;
    final history = ref.watch(historyProvider(widget.houseId)).value ?? const <HistoryEntry>[];
    final trips =
        ref.watch(finishedTripsProvider(widget.houseId)).value ?? const <Trip>[];
    final stores = ref.watch(storesProvider(widget.houseId)).value ?? const <Store>[];
    final session = ref.watch(sessionControllerProvider).value;
    if (house == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isOwner =
        session?.houses.any((h) => h.id == widget.houseId && h.role == 'owner') ?? false;
    final locale = localeFor(house);
    final data = _remote != null ? _InsightsData.fromJson(_remote!) : _localData(history, trips);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.insights),
          actions: [
            if (_scanningReceipt)
              const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                tooltip: l10n.scanReceipt,
                icon: const Icon(Icons.document_scanner_outlined),
                onPressed: _scanReceipt,
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.thisMonth),
              const Tab(text: 'Trips'),
              const Tab(text: 'Items'),
            ],
          ),
        ),
        body: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _refreshable(_tabChildren(l10n, data, () {
                    return _monthTab(house, l10n, locale, isOwner, data);
                  })),
                  _refreshable(_tabChildren(l10n, data, () {
                    return _tripsTab(house, l10n, locale, data, stores, history);
                  })),
                  _refreshable(_tabChildren(l10n, data, () {
                    return _itemsTab(l10n, house, data);
                  })),
                ],
              ),
      ),
    );
  }

  List<Widget> _tabChildren(
    AppLocalizations l10n,
    _InsightsData data,
    List<Widget> Function() cards,
  ) {
    if (data.isEmpty && _error != null) return [_retryState(l10n)];
    return [
      if (_error != null) _errorBanner(l10n),
      if (_priceAlerts.isNotEmpty) _priceAlertsCard(l10n),
      ...cards(),
    ];
  }

  Widget _refreshable(List<Widget> children) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 28),
        children: children,
      ),
    );
  }

  Widget _priceAlertsCard(AppLocalizations l10n) {
    final house = ref.read(houseProvider(widget.houseId)).value;
    if (house == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.price_change_outlined, color: scheme.onSecondaryContainer),
                const SizedBox(width: 8),
                Text(
                  l10n.priceChanges,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
            for (final alert in _priceAlerts.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(alert['name']?.toString() ?? ''),
                subtitle: Text(
                  '${moneyText(house, (alert['old_typ_minor'] as num?)?.toInt() ?? 0)} → '
                  '${moneyText(house, (alert['new_typ_minor'] as num?)?.toInt() ?? 0)}'
                  '${(alert['store_name'] as String?)?.isNotEmpty ?? false ? ' · ${alert['store_name']}' : ''}',
                ),
                trailing: Text(
                  '${(alert['pct'] as num?)?.toStringAsFixed(1) ?? ''}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ((alert['pct'] as num?) ?? 0) > 0
                        ? scheme.error
                        : scheme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorBanner(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 18, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Couldn't refresh — showing saved data.",
              style: TextStyle(fontSize: 13, color: scheme.onErrorContainer),
            ),
          ),
          TextButton(onPressed: _load, child: Text(l10n.retry)),
        ],
      ),
    );
  }

  Widget _retryState(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.cloud_off, size: 40, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              "Couldn't load insights",
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required String title, Widget? trailing, required Widget child}) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _muted(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // ───────── this month ─────────

  List<Widget> _monthTab(
    House house,
    AppLocalizations l10n,
    String locale,
    bool isOwner,
    _InsightsData data,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final total = data.monthTotal;
    return [
      _card(
        title: l10n.spendThisMonth,
        trailing: data.bySection.isEmpty
            ? null
            : Text(
                moneyText(house, total),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
        child: data.bySection.isEmpty
            ? _muted(l10n.noInsightsYet)
            : Column(
                children: [
                  for (final section in data.bySection)
                    _spendBar(house, locale, section, data.maxSectionSpend),
                ],
              ),
      ),
      _card(
        title: l10n.estimateAccuracy,
        child: data.estimateErrorPct == null
            ? _muted('Finish a trip with shelf prices to see how close estimates were.')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_percentText(data.estimateErrorPct!)}%',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.offBy(_percentText(data.estimateErrorPct!))),
                ],
              ),
      ),
      if (isOwner) _aiUsageCard(house, l10n, data.aiUsage),
    ];
  }

  Widget _spendBar(House house, String locale, _SectionSpend section, int maxSpend) {
    final scheme = Theme.of(context).colorScheme;
    final fraction = maxSpend <= 0 ? 0.0 : (section.spendMinor / maxSpend).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(aisleEmoji(section.aisleId), style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  aisleName(section.aisleId, locale),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(moneyText(house, section.spendMinor)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: scheme.surfaceContainerHighest),
                  ),
                  FractionallySizedBox(
                    widthFactor: fraction,
                    heightFactor: 1,
                    alignment: AlignmentDirectional.centerStart,
                    child: ColoredBox(color: scheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiUsageCard(House house, AppLocalizations l10n, List<_AiFeature> features) {
    final scheme = Theme.of(context).colorScheme;
    final total = features.fold<double>(0, (sum, feature) => sum + feature.costUsd);
    final budget = house.aiBudgetUsdMicros / 1000000;
    final fraction = budget <= 0 ? 0.0 : (total / budget).clamp(0.0, 1.0);
    return _card(
      title: l10n.aiUsage,
      trailing: Text(
        _remote == null ? '—' : _usdText(total),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: fraction, minHeight: 8),
          ),
          const SizedBox(height: 6),
          Text(
            '${_remote == null ? '—' : _usdText(total)} of ${_usdText(budget)} budget',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          if (_remote == null)
            _muted('AI usage is only available with a connection.')
          else if (features.isEmpty)
            _muted('No AI use this month.')
          else
            for (final feature in features)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(_featureLabel(feature.feature))),
                    Text('${feature.calls}',
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                    const SizedBox(width: 12),
                    Text(_usdText(feature.costUsd),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  // ───────── trips ─────────

  List<Widget> _tripsTab(
    House house,
    AppLocalizations l10n,
    String locale,
    _InsightsData data,
    List<Store> stores,
    List<HistoryEntry> history,
  ) {
    if (data.trips.isEmpty) {
      return [
        _card(title: 'Trips', child: _muted(l10n.noInsightsYet)),
      ];
    }
    return [
      for (final trip in data.trips)
        _tripTile(house, l10n, locale, trip, stores, history),
    ];
  }

  Widget _tripTile(
    House house,
    AppLocalizations l10n,
    String locale,
    _TripInsight trip,
    List<Store> stores,
    List<HistoryEntry> history,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final storeName = _storeName(stores, trip.storeId);
    final started = DateTime.fromMillisecondsSinceEpoch(trip.startedAt);
    final date = DateFormat.yMMMd(locale).format(started);
    final errorPct = trip.estimateErrorPct;
    final entries = history.where((e) => e.tripId == trip.id).toList();
    final byAisle = <String, int>{};
    for (final entry in entries) {
      byAisle[entry.aisleId] = (byAisle[entry.aisleId] ?? 0) + (entry.pricePaidMinor ?? 0);
    }
    final aisleRows = byAisle.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsetsDirectional.fromSTEB(14, 4, 14, 4),
          childrenPadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
          leading: CircleAvatar(
            backgroundColor: scheme.surfaceContainerHighest,
            child: Icon(Icons.storefront, size: 20, color: scheme.onSurfaceVariant),
          ),
          title: Text(storeName, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                '${relativeDay(trip.startedAt, locale: locale)} · $date',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${l10n.estimated} ${_amount(house, trip.estMinor)}'),
                  Text('${l10n.actual} ${_amount(house, trip.actualMinor)}'),
                  if (errorPct != null) _errorBadge(errorPct),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${l10n.bought} ${trip.bought ?? '—'} · ${l10n.missing} ${trip.missing ?? '—'}',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          children: [
            _kv(l10n.estimated, _amount(house, trip.estMinor)),
            _kv(l10n.actual, _amount(house, trip.actualMinor)),
            if (trip.endedAt != null)
              _kv(
                'Finished',
                DateFormat.yMMMd(locale).add_Hm().format(
                      DateTime.fromMillisecondsSinceEpoch(trip.endedAt!),
                    ),
              ),
            _kv(l10n.bought, '${trip.bought ?? '—'}'),
            _kv(l10n.missing, '${trip.missing ?? '—'}'),
            if (errorPct != null) _kv('Estimate error', '${_percentText(errorPct)}%'),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'By section',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: scheme.onSurface,
                ),
              ),
            ),
            if (aisleRows.isEmpty)
              _muted('No saved item details for this trip.')
            else
              for (final row in aisleRows)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Text(aisleEmoji(row.key)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          aisleName(row.key, locale),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(moneyText(house, row.value)),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBadge(double pct) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = pct <= 5
        ? (scheme.primaryContainer, scheme.onPrimaryContainer)
        : pct <= 15
            ? (scheme.tertiaryContainer, scheme.onTertiaryContainer)
            : (scheme.errorContainer, scheme.onErrorContainer);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${_percentText(pct)}% off',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: foreground),
      ),
    );
  }

  // ───────── items ─────────

  List<Widget> _itemsTab(AppLocalizations l10n, House house, _InsightsData data) {
    return [
      _card(
        title: l10n.topItems,
        child: data.topItems.isEmpty
            ? _muted(l10n.noInsightsYet)
            : Column(
                children: [
                  for (var i = 0; i < data.topItems.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: CircleAvatar(
                        radius: 14,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: Text('${i + 1}', style: const TextStyle(fontSize: 12)),
                      ),
                      title: Text(data.topItems[i].name),
                      subtitle: Text(l10n.boughtTimes(data.topItems[i].purchases)),
                      trailing: Text(
                        moneyText(house, data.topItems[i].spendMinor),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
      ),
    ];
  }

  // ───────── local fallback ─────────

  _InsightsData _localData(List<HistoryEntry> history, List<Trip> trips) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month).millisecondsSinceEpoch;
    final grouped = <String, ({int spend, int items})>{};
    for (final entry in history.where((h) => h.boughtAt >= monthStart)) {
      final current = grouped[entry.aisleId] ?? (spend: 0, items: 0);
      grouped[entry.aisleId] = (
        spend: current.spend + (entry.pricePaidMinor ?? 0),
        items: current.items + 1,
      );
    }
    final sections = grouped.entries
        .map((e) => _SectionSpend(
              aisleId: e.key,
              spendMinor: e.value.spend,
              items: e.value.items,
            ))
        .toList()
      ..sort((a, b) => b.spendMinor.compareTo(a.spendMinor));

    var errorSum = 0.0;
    var samples = 0;
    for (final trip in trips) {
      final est = trip.estTotalMinor;
      final actual = trip.actualTotalMinor;
      if (est != null && actual != null && actual > 0) {
        errorSum += (est - actual).abs() / actual;
        samples++;
      }
    }

    final topGrouped = <String, ({String name, int purchases, int spend})>{};
    for (final entry in history) {
      final current =
          topGrouped[entry.canonicalKey] ?? (name: entry.name, purchases: 0, spend: 0);
      topGrouped[entry.canonicalKey] = (
        name: current.name,
        purchases: current.purchases + 1,
        spend: current.spend + (entry.pricePaidMinor ?? 0),
      );
    }
    final top = topGrouped.values
        .map((v) => _TopItem(name: v.name, purchases: v.purchases, spendMinor: v.spend))
        .toList()
      ..sort((a, b) => b.purchases.compareTo(a.purchases));

    return _InsightsData(
      bySection: sections,
      trips: [
        for (final trip in trips.take(10))
          _TripInsight(
            id: trip.id,
            storeId: trip.storeId,
            startedAt: trip.startedAt,
            endedAt: trip.endedAt,
            estMinor: trip.estTotalMinor,
            actualMinor: trip.actualTotalMinor,
            bought: trip.itemsBought,
            missing: trip.itemsMissing,
          ),
      ],
      estimateErrorPct: samples > 0 ? (errorSum / samples * 1000).round() / 10 : null,
      topItems: top.take(10).toList(),
      aiUsage: const [],
    );
  }
}

String _storeName(List<Store> stores, String? id) {
  for (final store in stores) {
    if (store.id == id) return store.name;
  }
  return 'Store';
}

String _amount(House house, int? minor) => minor == null ? '—' : moneyText(house, minor);

String _percentText(double value) {
  final rounded = (value * 10).round() / 10;
  return rounded == rounded.roundToDouble()
      ? rounded.toInt().toString()
      : rounded.toStringAsFixed(1);
}

String _usdText(double value) {
  if (value == 0) return r'$0.00';
  final text = value >= 1 ? value.toStringAsFixed(2) : value.toStringAsFixed(3);
  return '\$$text';
}

String _featureLabel(String feature) {
  switch (feature) {
    case 'enrich':
      return 'Item enrichment';
    case 'market':
      return 'Price estimates';
    case 'jev':
      return 'Decisions';
    case 'autocomplete':
      return 'Autocomplete';
    case 'photo':
      return 'Item photos';
    case 'meal':
      return 'Meal plans';
    case 'substitutes':
      return 'Substitutes';
  }
  if (feature.isEmpty) return 'Other';
  final words = feature.replaceAll('_', ' ').trim();
  return words.isEmpty ? 'Other' : words[0].toUpperCase() + words.substring(1);
}

class _SectionSpend {
  const _SectionSpend({
    required this.aisleId,
    required this.spendMinor,
    required this.items,
  });
  final String aisleId;
  final int spendMinor;
  final int items;
}

class _TripInsight {
  const _TripInsight({
    required this.id,
    required this.storeId,
    required this.startedAt,
    required this.endedAt,
    required this.estMinor,
    required this.actualMinor,
    required this.bought,
    required this.missing,
  });
  final String id;
  final String? storeId;
  final int startedAt;
  final int? endedAt;
  final int? estMinor;
  final int? actualMinor;
  final int? bought;
  final int? missing;

  double? get estimateErrorPct {
    final est = estMinor;
    final actual = actualMinor;
    if (est == null || actual == null || actual <= 0) return null;
    return (est - actual).abs() / actual * 100;
  }
}

class _TopItem {
  const _TopItem({
    required this.name,
    required this.purchases,
    required this.spendMinor,
  });
  final String name;
  final int purchases;
  final int spendMinor;
}

class _AiFeature {
  const _AiFeature({required this.feature, required this.calls, required this.costUsd});
  final String feature;
  final int calls;
  final double costUsd;
}

class _InsightsData {
  const _InsightsData({
    required this.bySection,
    required this.trips,
    required this.estimateErrorPct,
    required this.topItems,
    required this.aiUsage,
  });

  final List<_SectionSpend> bySection;
  final List<_TripInsight> trips;
  final double? estimateErrorPct;
  final List<_TopItem> topItems;
  final List<_AiFeature> aiUsage;

  int get monthTotal => bySection.fold(0, (sum, section) => sum + section.spendMinor);

  int get maxSectionSpend =>
      bySection.fold(0, (max, section) => section.spendMinor > max ? section.spendMinor : max);

  bool get isEmpty => bySection.isEmpty && trips.isEmpty && topItems.isEmpty;

  factory _InsightsData.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) {
      final raw = json[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => parse(e.cast<String, dynamic>()))
          .toList();
    }

    return _InsightsData(
      bySection: list(
        'bySection',
        (map) => _SectionSpend(
          aisleId: map['aisleId'] as String? ?? 'other',
          spendMinor: (map['spendMinor'] as num?)?.toInt() ?? 0,
          items: (map['items'] as num?)?.toInt() ?? 0,
        ),
      ),
      trips: list(
        'trips',
        (map) => _TripInsight(
          id: map['id'] as String? ?? '',
          storeId: map['storeId'] as String?,
          startedAt: (map['startedAt'] as num?)?.toInt() ?? 0,
          endedAt: (map['endedAt'] as num?)?.toInt(),
          estMinor: (map['estTotalMinor'] as num?)?.toInt(),
          actualMinor: (map['actualTotalMinor'] as num?)?.toInt(),
          bought: (map['itemsBought'] as num?)?.toInt(),
          missing: (map['itemsMissing'] as num?)?.toInt(),
        ),
      ),
      estimateErrorPct: (json['estimateErrorPct'] as num?)?.toDouble(),
      topItems: list(
        'topItems',
        (map) => _TopItem(
          name: map['name'] as String? ?? '',
          purchases: (map['purchases'] as num?)?.toInt() ?? 0,
          spendMinor: (map['spendMinor'] as num?)?.toInt() ?? 0,
        ),
      ),
      aiUsage: list(
        'aiUsage',
        (map) => _AiFeature(
          feature: map['feature'] as String? ?? '',
          calls: (map['calls'] as num?)?.toInt() ?? 0,
          costUsd: (map['costUsd'] as num?)?.toDouble() ?? 0,
        ),
      ),
    );
  }
}
