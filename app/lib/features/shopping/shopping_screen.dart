import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/breakpoints.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/haptics.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand_widgets.dart';
import '../item/item_sheet.dart';
import 'shopping_logic.dart';
import 'shopping_start_view.dart';
import 'shopping_widgets.dart';

const Color _amber = Color(0xFFB26A00);

class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key, required this.houseId});

  final String houseId;

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  String _activeAisle = kAllSections;
  bool _autoSelect = true;
  bool _autoFollow = true;
  String? _storeOverrideId;
  final Set<String> _deferredIds = <String>{};
  final Set<String> _dismissedNudges = <String>{};
  final Set<String> _knownItemIds = <String>{};
  bool _knownInitialized = false;
  String? _pulseAisle;
  Timer? _pulseTimer;
  bool _wakelockOn = false;
  List<Item> _itemsSnapshot = const <Item>[];
  List<ShopSection> _sectionsSnapshot = const <ShopSection>[];
  final DateTime _openedAt = DateTime.now();

  @override
  void dispose() {
    _pulseTimer?.cancel();
    unawaited(_setWakelock(false));
    super.dispose();
  }

  Future<void> _setWakelock(bool enable) async {
    if (_wakelockOn == enable) return;
    _wakelockOn = enable;
    try {
      if (enable) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Wakelock is unsupported on some platforms and in widget tests.
    }
  }

  void _scheduleWakelock() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_setWakelock(true));
    });
  }

  @override
  Widget build(BuildContext context) {
    final house = ref.watch(houseProvider(widget.houseId)).value;
    final tripAsync = ref.watch(activeTripProvider(widget.houseId));
    if (house == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final trip = tripAsync.value;
    if (trip == null) {
      if (tripAsync.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return ShoppingStartView(houseId: widget.houseId, house: house);
    }
    return _buildTrip(context, house, trip);
  }

  Widget _buildTrip(BuildContext context, House house, Trip trip) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = localeFor(house);

    final lists =
        ref.watch(listsProvider(widget.houseId)).value ?? const <ListEntry>[];
    final listId = trip.listId ?? (lists.isEmpty ? '' : lists.first.id);
    final open = listId.isEmpty
        ? const <Item>[]
        : ref
                  .watch(
                    openItemsProvider((
                      houseId: widget.houseId,
                      listId: listId,
                    )),
                  )
                  .value ??
              const <Item>[];
    final tripItems =
        ref
            .watch(
              tripItemsProvider((houseId: widget.houseId, tripId: trip.id)),
            )
            .value ??
        const <Item>[];
    final members =
        ref.watch(membersProvider(widget.houseId)).value ?? const <Member>[];
    final history =
        ref.watch(historyProvider(widget.houseId)).value ??
        const <HistoryEntry>[];
    final stores =
        ref.watch(storesProvider(widget.houseId)).value ?? const <Store>[];
    final sync = ref.watch(syncStatusProvider).value;
    final session = ref.watch(sessionControllerProvider).value;
    final userId = session?.user?.id ?? '';

    final items = mergeTripItems(open, tripItems);
    final missing = <Item>[
      for (final item in items)
        if (item.status == 'not_found') item,
    ];
    final shopItems = <Item>[
      for (final item in items)
        if (item.status != 'not_found') item,
    ];
    final store = _pickStore(trip, stores);
    final order = sectionOrderFor(store);
    final sections = buildSections(shopItems, order);
    final claims = _parseClaims(trip);
    final totalOpen = shopItems.where((item) => item.status == 'open').length;

    _itemsSnapshot = items;
    _sectionsSnapshot = sections;
    _diffNewItems(items);
    _scheduleWakelock();

    var activeAisle = _activeAisle;
    if (_autoSelect) {
      activeAisle = sections.isEmpty
          ? kAllSections
          : _firstRemaining(sections).aisleId;
    } else if (activeAisle != kAllSections &&
        _sectionById(sections, activeAisle) == null) {
      activeAisle = sections.isEmpty ? kAllSections : sections.first.aisleId;
    }
    final activeSection = _sectionById(sections, activeAisle);
    final nudge = activeSection == null || listId.isEmpty
        ? null
        : findBoughtTogetherSuggestion(
            tripItems: shopItems,
            history: history,
            aisleId: activeSection.aisleId,
            dismissedAisles: _dismissedNudges,
          );

    final checkedItems = <Item>[
      for (final item in shopItems)
        if (item.status == 'checked') item,
    ];
    final inCart = checkedItems.fold<int>(
      0,
      (sum, item) => sum + lineActualMinor(item),
    );
    final projected = shopItems
        .where((item) => !_deferredIds.contains(item.id))
        .fold<int>(0, (sum, item) => sum + lineActualMinor(item));
    final budget = trip.budgetMinor;
    final left = budget == null ? null : budget - projected;
    final unpriced = shopItems.where((item) => !item.hasPrice).length;
    final allActual = checkedItems.every((item) => item.pricePaidMinor != null);
    final checkedCount = checkedItems.length;
    final progress = items.isEmpty ? 0.0 : checkedCount / items.length;
    final offline = sync != null && (!sync.online || sync.pending > 0);
    final breakpoint = breakpointFor(context);
    final showRail = breakpoint != Breakpoint.compact;
    final showRightPane = breakpoint == Breakpoint.large;
    final wideRows = breakpoint != Breakpoint.compact;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.close,
          onPressed: () => context.go('/house/${widget.houseId}/lists'),
          icon: const Icon(Icons.arrow_back),
        ),
        titleSpacing: 0,
        title: _storePicker(context, l10n, trip, stores),
        actions: [
          IconButton(
            tooltip: l10n.missingTray,
            onPressed: () => _openMissingTray(house, trip.id, listId),
            icon: Badge(
              isLabelVisible: missing.isNotEmpty,
              label: Text('${missing.length}'),
              child: const Icon(Icons.search_off),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.more,
            onSelected: (value) {
              if (value == 'cancel') _cancelTrip(trip);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'cancel', child: Text(l10n.cancelTrip)),
            ],
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$checkedCount/${items.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                          const Spacer(),
                          if (offline) const OfflineChip(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 550),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value,
                                minHeight: 7,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (!showRail)
            SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6),
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: SectionChip(
                      aisleId: kAllSections,
                      emoji: '🛒',
                      label: l10n.all,
                      remaining: totalOpen,
                      selected: activeAisle == kAllSections,
                      onTap: () => _select(kAllSections),
                    ),
                  ),
                  for (final section in sections)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: SectionChip(
                        aisleId: section.aisleId,
                        remaining: section.remaining,
                        selected: activeAisle == section.aisleId,
                        claimant: _memberFor(members, claims[section.aisleId]),
                        pulse: _pulseAisle == section.aisleId,
                        onTap: () => _select(section.aisleId),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Row(
              children: [
                if (showRail)
                  Container(
                    width: 244,
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.55),
                      border: BorderDirectional(
                        end: BorderSide(
                          color: scheme.outlineVariant.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      children: [
                        SectionRailTile(
                          aisleId: kAllSections,
                          emoji: '🛒',
                          label: l10n.all,
                          remaining: totalOpen,
                          selected: activeAisle == kAllSections,
                          locale: locale,
                          onTap: () => _select(kAllSections),
                        ),
                        const Divider(height: 12),
                        for (final section in sections)
                          SectionRailTile(
                            aisleId: section.aisleId,
                            remaining: section.remaining,
                            selected: activeAisle == section.aisleId,
                            locale: locale,
                            claimant: _memberFor(
                              members,
                              claims[section.aisleId],
                            ),
                            pulse: _pulseAisle == section.aisleId,
                            onTap: () => _select(section.aisleId),
                          ),
                      ],
                    ),
                  ),
                if (showRail) const VerticalDivider(width: 1),
                Expanded(
                  child: activeSection == null
                      ? _allContent(
                          context: context,
                          l10n: l10n,
                          house: house,
                          locale: locale,
                          sections: sections,
                          members: members,
                          activeAisle: activeAisle,
                        )
                      : _sectionContent(
                          context: context,
                          l10n: l10n,
                          house: house,
                          locale: locale,
                          trip: trip,
                          listId: listId,
                          section: activeSection,
                          nudge: nudge,
                          members: members,
                          claims: claims,
                          userId: userId,
                          activeAisle: activeAisle,
                          wide: wideRows,
                        ),
                ),
                if (showRightPane) ...[
                  const VerticalDivider(width: 1),
                  _rightPane(
                    context: context,
                    l10n: l10n,
                    house: house,
                    missing: missing,
                    listId: listId,
                    inCart: inCart,
                    left: left,
                    unpriced: unpriced,
                  ),
                ],
              ],
            ),
          ),
          _footer(
            context: context,
            l10n: l10n,
            house: house,
            trip: trip,
            shopItems: shopItems,
            allItems: items,
            inCart: inCart,
            left: left,
            unpriced: unpriced,
            allActual: allActual,
            order: order,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── layout pieces ───────────────────────────

  Widget _storePicker(
    BuildContext context,
    AppLocalizations l10n,
    Trip trip,
    List<Store> stores,
  ) {
    final store = _pickStore(trip, stores);
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.storefront, size: 18),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            store?.name ?? l10n.imShopping,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
        ),
        if (stores.length > 1) const Icon(Icons.arrow_drop_down, size: 20),
      ],
    );
    if (stores.length <= 1) return title;
    return PopupMenuButton<String>(
      tooltip: l10n.selectStore,
      onSelected: (value) =>
          setState(() => _storeOverrideId = value.isEmpty ? null : value),
      itemBuilder: (context) => [
        for (final candidate in stores)
          PopupMenuItem(value: candidate.id, child: Text(candidate.name)),
      ],
      child: title,
    );
  }

  Widget _allContent({
    required BuildContext context,
    required AppLocalizations l10n,
    required House house,
    required String locale,
    required List<ShopSection> sections,
    required List<Member> members,
    required String activeAisle,
  }) {
    if (sections.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BrandEmptyState(
            emoji: '🧺',
            title: l10n.noItemsLeft,
            body: l10n.missingTrayHint,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(2, 10, 2, 8),
            child: Row(
              children: [
                Text(
                  aisleEmoji(section.aisleId),
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    aisleName(section.aisleId, locale),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  section.finished ? '✓' : '${section.remaining}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          for (final item in section.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _row(
                context: context,
                l10n: l10n,
                house: house,
                item: item,
                members: members,
                activeAisle: activeAisle,
              ),
            ),
        ],
      ],
    );
  }

  Widget _sectionContent({
    required BuildContext context,
    required AppLocalizations l10n,
    required House house,
    required String locale,
    required Trip trip,
    required String listId,
    required ShopSection section,
    required BoughtTogetherSuggestion? nudge,
    required List<Member> members,
    required Map<String, String?> claims,
    required String userId,
    required String activeAisle,
    required bool wide,
  }) {
    final claimant = _memberFor(members, claims[section.aisleId]);
    final sectionTotal = section.items.fold<int>(
      0,
      (sum, item) => sum + (item.lineTypMinor ?? 0),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
          child: SectionHeaderBar(
            aisleId: section.aisleId,
            remaining: section.remaining,
            totalMinor: sectionTotal,
            house: house,
            locale: locale,
            claimant: claimant,
            claimedByMe:
                claims[section.aisleId] != null &&
                claims[section.aisleId] == userId,
            onClaim: () => showClaimSheet(
              context,
              aisleId: section.aisleId,
              locale: locale,
              members: members,
              claimantId: claims[section.aisleId],
              currentUserId: userId,
              onClaim: (value) => _claim(trip.id, section.aisleId, value),
            ),
          ),
        ),
        if (nudge != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: _NudgeBar(
              name: nudge.name,
              onAdd: () => _addNudge(nudge, listId),
              onDismiss: () =>
                  setState(() => _dismissedNudges.add(section.aisleId)),
            ),
          ),
        Expanded(
          child: section.items.isEmpty
              ? Center(
                  child: Text(
                    l10n.sectionDone,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : _rowsView(
                  context: context,
                  l10n: l10n,
                  house: house,
                  rows: section.items,
                  members: members,
                  activeAisle: activeAisle,
                  wide: wide,
                ),
        ),
      ],
    );
  }

  Widget _rowsView({
    required BuildContext context,
    required AppLocalizations l10n,
    required House house,
    required List<Item> rows,
    required List<Member> members,
    required String activeAisle,
    required bool wide,
  }) {
    if (!wide) {
      return ListView.separated(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _row(
          context: context,
          l10n: l10n,
          house: house,
          item: rows[index],
          members: members,
          activeAisle: activeAisle,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1100
            ? 3
            : (constraints.maxWidth >= 700 ? 2 : 1);
        const spacing = 10.0;
        final width =
            (constraints.maxWidth - 32 - spacing * (columns - 1)) / columns;
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final item in rows)
                SizedBox(
                  width: width,
                  child: _row(
                    context: context,
                    l10n: l10n,
                    house: house,
                    item: item,
                    members: members,
                    activeAisle: activeAisle,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _rightPane({
    required BuildContext context,
    required AppLocalizations l10n,
    required House house,
    required List<Item> missing,
    required String listId,
    required int inCart,
    required int? left,
    required int unpriced,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 344,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: 0.82),
        border: BorderDirectional(
          start: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.inCart} ${moneyText(house, inCart, approximate: true)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (left != null)
                  Text(
                    left >= 0
                        ? '${l10n.left} ${moneyText(house, left, approximate: true)}'
                        : '${l10n.overBudget} ${moneyText(house, -left, approximate: true)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: left >= 0 ? scheme.onSurfaceVariant : scheme.error,
                    ),
                  ),
                if (unpriced > 0)
                  Text(
                    l10n.itemsUnpriced(unpriced),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 24),
              children: [
                Row(
                  children: [
                    const Icon(Icons.search_off, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${l10n.missingTray} (${missing.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                MissingTrayView(
                  house: house,
                  items: missing,
                  onSubstitutes: (item) =>
                      _openSubstitutes(house, item, listId),
                  onRestore: (item) => _setStatus(item, 'open'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer({
    required BuildContext context,
    required AppLocalizations l10n,
    required House house,
    required Trip trip,
    required List<Item> shopItems,
    required List<Item> allItems,
    required int inCart,
    required int? left,
    required int unpriced,
    required bool allActual,
    required List<String> order,
  }) {
    final budget = trip.budgetMinor;
    final line = <String>[
      '${l10n.inCart} ${moneyText(house, inCart, approximate: !allActual)}',
      if (left != null)
        left >= 0
            ? '${l10n.left} ${moneyText(house, left, approximate: true)}'
            : '${l10n.overBudget} ${moneyText(house, -left, approximate: true)}',
    ].join(' · ');
    final totals = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          line,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: left != null && left < 0
                ? const Color(0xFFFFC4B8)
                : Colors.white,
          ),
        ),
        if (unpriced > 0)
          Text(
            l10n.itemsUnpriced(unpriced),
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (budget != null)
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.lime,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
              minimumSize: const Size(0, 46),
            ),
            onPressed: () => _openFit(house, shopItems, budget),
            child: Text(l10n.fit),
          ),
        if (budget != null) const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lime,
            foregroundColor: AppColors.forest,
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 17),
          ),
          onPressed: () {
            AppHaptics.tap();
            _openFinish(house, trip, allItems, order);
          },
          child: Text(l10n.finish),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(15, 11, 10, 11),
          decoration: BoxDecoration(
            gradient: AppGradients.hero,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.soft(Theme.of(context).brightness),
          ),
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 430) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      totals,
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: actions,
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: totals),
                    const SizedBox(width: 12),
                    actions,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _row({
    required BuildContext context,
    required AppLocalizations l10n,
    required House house,
    required Item item,
    required List<Member> members,
    required String activeAisle,
  }) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) {
        final checking = direction == DismissDirection.startToEnd;
        // Apply after the swipe springs back so the row's Dismissible stays
        // mounted when it leaves this section (missing tray).
        unawaited(
          Future<void>.delayed(const Duration(milliseconds: 200), () {
            if (!mounted) return;
            unawaited(
              checking
                  ? _toggle(item, activeAisle)
                  : _markNotFound(item, activeAisle),
            );
          }),
        );
        return Future<bool>.value(false);
      },
      background: _swipeBackground(
        alignment: AlignmentDirectional.centerStart,
        color: Theme.of(context).colorScheme.primaryContainer,
        icon: Icons.check_circle_outline,
        label: l10n.bought,
      ),
      secondaryBackground: _swipeBackground(
        alignment: AlignmentDirectional.centerEnd,
        color: const Color(0xFFFFE0B2),
        icon: Icons.search_off,
        label: l10n.notFound,
      ),
      child: ShoppingItemRow(
        item: item,
        house: house,
        apiOrigin: ref.read(apiClientProvider).baseUrl,
        checker: _memberFor(members, item.checkedBy),
        deferred: _deferredIds.contains(item.id),
        onToggle: () => _toggle(item, activeAisle),
        onLongPress: () =>
            showItemSheet(context, houseId: widget.houseId, itemId: item.id),
        onPrice: () => _openShelfPrice(house, item),
      ),
    );
  }

  Widget _swipeBackground({
    required AlignmentGeometry alignment,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── actions ───────────────────────────

  void _select(String aisle) {
    AppHaptics.select();
    setState(() {
      _activeAisle = aisle;
      _autoSelect = false;
      _autoFollow = false;
    });
  }

  Future<void> _toggle(Item item, String activeAisle) async {
    final l10n = AppLocalizations.of(context);
    final checking = item.status != 'checked';
    await _setStatus(item, checking ? 'checked' : 'open');
    if (!mounted) return;
    if (!checking) return;
    AppHaptics.success();
    _showSnack(
      '${item.name} · ${l10n.bought}',
      actionLabel: l10n.undo,
      onAction: () => _setStatus(item, 'open'),
    );
    _completeSectionIfDone(item, activeAisle);
  }

  Future<void> _markNotFound(Item item, String activeAisle) async {
    final l10n = AppLocalizations.of(context);
    await _setStatus(item, 'not_found');
    if (!mounted) return;
    AppHaptics.warning();
    _showSnack(
      '${item.name} · ${l10n.notFound}',
      actionLabel: l10n.undo,
      onAction: () => _setStatus(item, 'open'),
      background: _amber,
    );
    _completeSectionIfDone(item, activeAisle);
  }

  Future<void> _setStatus(Item item, String status) async {
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchLocalItem(
          houseId: widget.houseId,
          itemId: item.id,
          hlc: engine.nextHlc(),
          userId: ref.read(sessionControllerProvider).value?.user?.id,
          fields: {'status': status},
        );
    engine.schedulePush();
  }

  void _completeSectionIfDone(Item item, String activeAisle) {
    final remaining = _itemsSnapshot
        .where(
          (other) =>
              other.id != item.id &&
              other.aisleId == item.aisleId &&
              other.status == 'open',
        )
        .length;
    if (remaining > 0) return;
    if (!_autoFollow) {
      setState(() => _autoFollow = true);
      return;
    }
    if (activeAisle == kAllSections) return;
    final next = _nextAisleAfter(item.aisleId);
    if (next != null) {
      setState(() {
        _activeAisle = next;
        _autoSelect = false;
      });
    }
  }

  Future<void> _claim(String tripId, String aisleId, String? userId) async {
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .claimLocalSection(
          houseId: widget.houseId,
          tripId: tripId,
          aisleId: aisleId,
          userId: userId,
          hlc: engine.nextHlc(),
        );
    engine.schedulePush();
  }

  Future<void> _openShelfPrice(House house, Item item) async {
    await showShelfPriceSheet(
      context,
      house: house,
      item: item,
      onSave: (minor) => _savePaidPrice(item, minor),
    );
  }

  Future<void> _savePaidPrice(Item item, int? minor) async {
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchLocalItem(
          houseId: widget.houseId,
          itemId: item.id,
          hlc: engine.nextHlc(),
          fields: {'pricePaidMinor': minor},
        );
    engine.schedulePush();
  }

  void _openMissingTray(House house, String tripId, String listId) {
    showMissingTraySheet(
      context,
      houseId: widget.houseId,
      house: house,
      tripId: tripId,
      listId: listId,
    );
  }

  void _openSubstitutes(House house, Item item, String listId) {
    showSubstitutesSheet(
      context,
      houseId: widget.houseId,
      house: house,
      listId: listId,
      item: item,
    );
  }

  Future<void> _addNudge(
    BoughtTogetherSuggestion suggestion,
    String listId,
  ) async {
    if (listId.isEmpty) return;
    final engine = ref.read(syncEngineProvider);
    final session = ref.read(sessionControllerProvider).value;
    setState(() => _dismissedNudges.add(suggestion.aisleId));
    await ref
        .read(databaseProvider)
        .createLocalItem(
          houseId: widget.houseId,
          listId: listId,
          rawText: suggestion.name,
          name: suggestion.name,
          createdBy: session?.user?.id ?? '',
          hlc: engine.nextHlc(),
          aisleId: suggestion.aisleId,
        );
    engine.schedulePush();
  }

  void _openFit(House house, List<Item> shopItems, int budget) {
    final l10n = AppLocalizations.of(context);
    final plan = planFitToBudget(
      items: shopItems,
      budgetMinor: budget,
      alreadyDeferred: _deferredIds,
    );
    if (plan.isEmpty && plan.fits) {
      _showSnack(
        l10n.everythingFitsBudget,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    showFitSheet(
      context,
      house: house,
      plan: plan,
      onApply: () {
        setState(
          () => _deferredIds.addAll(plan.deferred.map((item) => item.id)),
        );
        _showSnack(
          '${l10n.deferItems(plan.deferred.length, moneyText(house, plan.deferredTotalMinor, approximate: true))} — '
          '${l10n.stayOnList}',
          actionLabel: l10n.undo,
          onAction: () => setState(() => _deferredIds.clear()),
        );
      },
    );
  }

  Future<void> _openFinish(
    House house,
    Trip trip,
    List<Item> items,
    List<String> order,
  ) async {
    await showFinishSheet(
      context,
      house: house,
      items: items,
      order: order,
      onFinish: (carryMissing) async {
        final engine = ref.read(syncEngineProvider);
        await ref
            .read(databaseProvider)
            .finishLocalTrip(
              houseId: widget.houseId,
              tripId: trip.id,
              hlc: engine.nextHlc(),
              carryMissing: carryMissing,
            );
        engine.schedulePush();
        await _setWakelock(false);
        if (!mounted) return;
        context.go('/house/${widget.houseId}/lists');
      },
    );
  }

  Future<void> _cancelTrip(Trip trip) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelTripQuestion),
        content: Text(l10n.cancelTripBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepShopping),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cancelTrip),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .cancelLocalTrip(
          houseId: widget.houseId,
          tripId: trip.id,
          hlc: engine.nextHlc(),
        );
    engine.schedulePush();
    await _setWakelock(false);
    if (!mounted) return;
    context.go('/house/${widget.houseId}/lists');
  }

  // ─────────────────────────── helpers ───────────────────────────

  void _showSnack(
    String text, {
    Duration duration = const Duration(seconds: 6),
    String? actionLabel,
    VoidCallback? onAction,
    Color? background,
  }) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        duration: duration,
        backgroundColor: background,
        action: onAction == null
            ? null
            : SnackBarAction(
                label: actionLabel ?? l10n.undo,
                textColor: background == null ? null : Colors.white,
                onPressed: onAction,
              ),
      ),
    );
  }

  void _diffNewItems(List<Item> items) {
    final l10n = AppLocalizations.of(context);
    if (!_knownInitialized) {
      _knownItemIds.addAll(items.map((item) => item.id));
      _knownInitialized = true;
      return;
    }
    final fresh = <Item>[
      for (final item in items)
        if (!_knownItemIds.contains(item.id)) item,
    ];
    if (fresh.isEmpty) return;
    _knownItemIds.addAll(fresh.map((item) => item.id));
    // A large batch is a sync pull, not a drop-in; don't toast it.
    if (fresh.length > 5) return;
    if (DateTime.now().difference(_openedAt) < const Duration(seconds: 3)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      setState(() => _pulseAisle = fresh.first.aisleId);
      _pulseTimer?.cancel();
      _pulseTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _pulseAisle = null);
      });
      final names = fresh.take(3).map((item) => item.name).join(', ');
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            fresh.length == 1
                ? l10n.itemAdded(names)
                : l10n.itemsAdded(fresh.length, names),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    });
  }

  Store? _pickStore(Trip trip, List<Store> stores) {
    if (stores.isEmpty) return null;
    final wanted = _storeOverrideId ?? trip.storeId;
    if (wanted != null) {
      for (final store in stores) {
        if (store.id == wanted) return store;
      }
    }
    Store? lastUsed;
    for (final store in stores) {
      final usedAt = store.lastUsedAt;
      if (usedAt == null) continue;
      if (lastUsed == null || (lastUsed.lastUsedAt ?? 0) < usedAt) {
        lastUsed = store;
      }
    }
    return lastUsed ?? stores.first;
  }

  Map<String, String?> _parseClaims(Trip trip) {
    try {
      final raw = jsonDecode(trip.claimsJson);
      if (raw is Map) {
        return {
          for (final entry in raw.entries)
            if (entry.key is String && entry.value is String)
              entry.key as String: entry.value as String,
        };
      }
    } catch (_) {
      // Claims are advisory; malformed JSON simply means "nobody claimed".
    }
    return const <String, String?>{};
  }

  Member? _memberFor(List<Member> members, String? userId) {
    if (userId == null) return null;
    for (final member in members) {
      if (member.userId == userId) return member;
    }
    return null;
  }

  ShopSection? _sectionById(List<ShopSection> sections, String aisleId) {
    for (final section in sections) {
      if (section.aisleId == aisleId) return section;
    }
    return null;
  }

  ShopSection _firstRemaining(List<ShopSection> sections) {
    for (final section in sections) {
      if (!section.finished) return section;
    }
    return sections.first;
  }

  String? _nextAisleAfter(String aisleId) {
    final sections = _sectionsSnapshot;
    final index = sections.indexWhere((section) => section.aisleId == aisleId);
    for (var i = index + 1; i < sections.length; i++) {
      if (sections[i].remaining > 0) return sections[i].aisleId;
    }
    return null;
  }
}

class _NudgeBar extends StatelessWidget {
  const _NudgeBar({
    required this.name,
    required this.onAdd,
    required this.onDismiss,
  });

  final String name;
  final VoidCallback onAdd;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.whileYoureHere(name),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            tooltip: l10n.add,
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle_outline, size: 20),
          ),
          IconButton(
            tooltip: l10n.close,
            onPressed: onDismiss,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}
