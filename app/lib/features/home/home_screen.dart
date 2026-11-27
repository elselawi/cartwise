import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/generated/aisles.g.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../core/quantity.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';
import '../item/item_sheet.dart';

enum _ViewMode { aisle, priority, az }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _addController = TextEditingController();
  final _addFocus = FocusNode();
  final _speech = SpeechToText();
  Timer? _debounce;
  Timer? _toastDebounce;
  List<_Suggestion> _suggestions = const [];
  _ViewMode _mode = _ViewMode.aisle;
  String _filter = 'all';
  final Set<String> _collapsed = {};
  bool _micAvailable = false;
  bool _listening = false;
  String? _activeListId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final settings = await ref.read(localSettingsProvider.future);
      if (settings.openKeyboard && mounted) _addFocus.requestFocus();
      try {
        _micAvailable = await _speech.initialize();
      } catch (_) {
        _micAvailable = false;
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _toastDebounce?.cancel();
    _addController.dispose();
    _addFocus.dispose();
    super.dispose();
  }

  String _locale(House? house) => house?.language == 'ar' ? 'ar' : 'en';

  Future<void> _onChanged(String value) async {
    final db = ref.read(databaseProvider);
    final house = ref.read(houseProvider(widget.houseId)).value;
    final local = <_Suggestion>[];
    for (final seed in await db.suggestSeed(
      value,
      limit: 6,
      country: house?.countryCode,
      language: house?.language,
    )) {
      local.add(
        _Suggestion(seed.nameEn, seed.nameEn, seed.aisleId, false, 'seed'),
      );
    }
    final history = ref.read(historyProvider(widget.houseId)).value ?? const [];
    for (final entry in history) {
      if (entry.name.toLowerCase().startsWith(value.toLowerCase()) &&
          value.trim().isNotEmpty) {
        local.add(
          _Suggestion(
            entry.name,
            entry.name,
            entry.aisleId,
            false,
            'history',
          ),
        );
      }
    }
    final open = _openItems();
    for (final item in open) {
      if (item.status == 'open' &&
          item.name.toLowerCase().startsWith(value.toLowerCase()) &&
          value.trim().isNotEmpty) {
        local.add(
          _Suggestion(
            item.name,
            item.nameEn ?? item.name,
            item.aisleId,
            false,
            'history',
          ),
        );
      }
    }
    final cachedKey =
        '${house?.countryCode}:${house?.language}:${value.toLowerCase()}';
    final cached = await db.cachedSuggestions(cachedKey);
    if (cached != null) {
      try {
        for (final raw in jsonDecode(cached) as List) {
          final map = (raw as Map).cast<String, dynamic>();
          local.add(
            _Suggestion(
              map['displayName'] as String,
              map['nameEn'] as String,
              map['aisleId'] as String,
              map['localSpecialty'] as bool? ?? false,
              map['source'] as String? ?? 'cache',
            ),
          );
        }
      } catch (_) {}
    }
    if (mounted) setState(() => _suggestions = _merge(local));

    _debounce?.cancel();
    if (value.trim().length >= 2 && _suggestions.length < 4) {
      _debounce = Timer(const Duration(milliseconds: 350), () async {
        try {
          final remote = await ref
              .read(apiClientProvider)
              .suggest(
                widget.houseId,
                q: value.trim(),
                recent: [
                  ...history.take(8).map((e) => e.name),
                  ...open.take(10).map((e) => e.name),
                ].take(10).toList(),
              );
          final merged = _merge([
            ..._suggestions,
            ...remote.map(
              (e) => _Suggestion(
                e['displayName'] as String? ?? '',
                e['nameEn'] as String? ?? '',
                e['aisleId'] as String? ?? 'other',
                e['localSpecialty'] as bool? ?? false,
                e['source'] as String? ?? 'ai',
              ),
            ),
          ]);
          if (!mounted) return;
          setState(() => _suggestions = merged);
          if (value.trim().length >= 3) {
            await db.cacheSuggestions(
              cachedKey,
              jsonEncode(
                remote
                    .map(
                      (e) => {
                        'displayName': e['displayName'],
                        'nameEn': e['nameEn'],
                        'aisleId': e['aisleId'],
                        'localSpecialty': e['localSpecialty'] ?? false,
                        'source': 'ai',
                      },
                    )
                    .toList(),
              ),
            );
          }
        } catch (_) {
          // Local suggestions are enough when offline.
        }
      });
    }
  }

  List<_Suggestion> _merge(List<_Suggestion> items) {
    final seen = <String>{};
    final out = <_Suggestion>[];
    for (final item in items) {
      if (item.displayName.trim().isEmpty) continue;
      final key = item.nameEn.toLowerCase();
      if (seen.add(key)) out.add(item);
    }
    return out.take(6).toList();
  }

  List<Item> _openItems() {
    final lists = ref.read(listsProvider(widget.houseId)).value ?? const [];
    if (lists.isEmpty) return const [];
    final listId = _activeListId ?? lists.first.id;
    return ref
            .read(openItemsProvider((houseId: widget.houseId, listId: listId)))
            .value ??
        const [];
  }

  Future<Item?> _createItem(
    String raw, {
    String? aisleId,
    double? quantity,
    String? unit,
  }) async {
    final db = ref.read(databaseProvider);
    final session = ref.read(sessionControllerProvider).value;
    final lists = ref.read(listsProvider(widget.houseId)).value ?? const [];
    if (lists.isEmpty) return null;
    final listId = _activeListId ?? lists.first.id;
    final uid = session?.user?.id ?? '';
    final engine = ref.read(syncEngineProvider);
    final parsed = parseQuantityPrefix(raw);
    final text = parsed.text.isEmpty ? raw : parsed.text;
    final qty = quantity ?? parsed.quantity;
    final unitId = unit ?? parsed.unit?.id;
    var resolvedAisle = aisleId;
    if (resolvedAisle == null) {
      final house = ref.read(houseProvider(widget.houseId)).value;
      final seed = await db.lookupSeed(
        text,
        country: house?.countryCode,
        language: house?.language,
      );
      resolvedAisle = seed?.aisleId;
    }
    final item = await db.createLocalItem(
      houseId: widget.houseId,
      listId: listId,
      rawText: raw,
      name: text,
      createdBy: uid,
      hlc: engine.nextHlc(),
      aisleId: resolvedAisle ?? 'other',
      aisleSource: resolvedAisle == null ? 'local' : 'local',
      quantity: qty,
      unit: unitId,
    );
    engine.schedulePush();
    return item;
  }

  Future<void> _addFromInput() async {
    final value = _addController.text.trim();
    if (value.isEmpty) return;
    final parts = splitMultiAdd(value);
    for (final part in parts) {
      await _addOne(part);
    }
    _addController.clear();
    setState(() => _suggestions = const []);
    _addFocus.requestFocus();
  }

  Future<void> _addOne(String text, {String? aisleId}) async {
    final db = ref.read(databaseProvider);
    final open = _openItems();
    final parsed = parseQuantityPrefix(text);
    final normalized = parsed.text.toLowerCase().trim();
    final existing = open
        .where((item) => item.name.toLowerCase().trim() == normalized)
        .firstOrNull;
    if (existing != null) {
      final engine = ref.read(syncEngineProvider);
      final canMerge =
          (existing.unit) == (parsed.unit?.id) && parsed.quantity != null;
      if (canMerge) {
        await db.patchLocalItem(
          houseId: widget.houseId,
          itemId: existing.id,
          hlc: engine.nextHlc(),
          fields: {'quantity': (existing.quantity ?? 0) + parsed.quantity!},
        );
        engine.schedulePush();
        _showMergeSnack(existing);
        return;
      }
      _showMergeSnack(existing);
    }
    await _createItem(text, aisleId: aisleId);
  }

  void _showMergeSnack(Item item) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.alreadyOnList),
        action: SnackBarAction(label: l10n.merge, onPressed: () {}),
      ),
    );
  }

  Future<void> _toggleVoice() async {
    if (!_micAvailable) return;
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 3),
        localeId: _locale(ref.read(houseProvider(widget.houseId)).value) == 'ar'
            ? 'ar_SA'
            : 'en_US',
      ),
      onResult: (result) {
        if (result.recognizedWords.isNotEmpty) {
          _addController.text = result.recognizedWords;
          _onChanged(result.recognizedWords);
        }
        if (result.finalResult) {
          setState(() => _listening = false);
          _addFromInput();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final houseAsync = ref.watch(houseProvider(widget.houseId));
    final house = houseAsync.value;
    final lists = ref.watch(listsProvider(widget.houseId)).value ?? const [];
    if (_activeListId == null && lists.isNotEmpty) {
      _activeListId = lists.first.id;
    }
    final listId = _activeListId ?? (lists.isEmpty ? '' : lists.first.id);
    final items = listId.isEmpty
        ? const <Item>[]
        : ref
                  .watch(
                    openItemsProvider((
                      houseId: widget.houseId,
                      listId: listId,
                    )),
                  )
                  .value ??
              const [];
    final missing = listId.isEmpty
        ? const <Item>[]
        : ref
                  .watch(
                    missingItemsProvider((
                      houseId: widget.houseId,
                      listId: listId,
                    )),
                  )
                  .value ??
              const [];
    final members =
        ref.watch(membersProvider(widget.houseId)).value ?? const [];
    final activeTrip = ref.watch(activeTripProvider(widget.houseId)).value;
    final sync = ref.watch(syncStatusProvider).value;
    final session = ref.watch(sessionControllerProvider).value;
    final isOwner =
        session?.houses.any(
          (h) => h.id == widget.houseId && h.role == 'owner',
        ) ??
        false;
    final locale = _locale(house);
    final aiState = house?.aiState ?? 'no_key';
    final aiStatus = isOwner
        ? ref.watch(aiStatusProvider(widget.houseId)).value
        : null;

    if (house == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final visible = _filtered(items, missing, session?.user?.id, isOwner);
    final budgetMinor =
        activeTrip?.budgetMinor ?? _settings(house)['tripBudgetMinor'] as int?;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: _houseSwitcher(house),
        actions: [
          if (lists.length > 1) _listChip(lists, listId),
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => context.go('/house/${widget.houseId}/settings'),
            icon: const Icon(Icons.tune),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: InkWell(
              onTap: () => context.push('/me'),
              borderRadius: BorderRadius.circular(20),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: _hexColor(session?.user?.color),
                child: Text(
                  (session?.user?.displayName ?? '?').characters.first
                      .toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(syncEngineProvider).syncNow(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _banners(
                    house,
                    members,
                    activeTrip,
                    isOwner,
                    aiState,
                    sync,
                    aiStatus,
                  ),
                  _addBar(l10n, locale),
                  if (_suggestions.isNotEmpty) _suggestionRow(locale),
                  _restockRow(),
                  const SizedBox(height: 8),
                  _controls(l10n),
                  if (visible.isEmpty)
                    _emptyState(l10n, house)
                  else if (budgetMinor != null &&
                      budgetMinor > 0 &&
                      items.isNotEmpty)
                    ..._budgetSections(house, locale, visible, budgetMinor)
                  else
                    ..._sections(house, locale, visible),
                ],
              ),
            ),
          ),
          _footer(house, l10n, items, activeTrip, lists),
        ],
      ),
    );
  }

  Widget _houseSwitcher(House house) {
    final houses = ref.watch(housesStreamProvider).value ?? const [];
    return PopupMenuButton<String>(
      onSelected: (id) async {
        await ref.read(activeHouseIdProvider.notifier).select(id);
        await ref.read(syncEngineProvider).start(id);
        if (mounted) context.go('/house/$id/lists');
      },
      itemBuilder: (context) => houses
          .map((h) => PopupMenuItem(value: h.id, child: Text(h.name)))
          .toList(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              house.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
            ),
          ),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    );
  }

  Widget _listChip(List<ListEntry> lists, String activeId) {
    final active =
        lists.where((l) => l.id == activeId).firstOrNull ?? lists.first;
    return PopupMenuButton<String>(
      tooltip: AppLocalizations.of(context).lists,
      onSelected: (value) async {
        if (value == '__new') {
          await _newList();
          return;
        }
        setState(() => _activeListId = value);
      },
      itemBuilder: (context) => [
        for (final list in lists)
          PopupMenuItem(
            value: list.id,
            child: Text('${list.emoji}  ${list.name}'),
          ),
        PopupMenuItem(
          value: '__new',
          child: Text(AppLocalizations.of(context).newList),
        ),
      ],
      child: Chip(
        avatar: Text(active.emoji),
        label: Text(active.name, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  Future<void> _newList() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newList),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.listName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .upsertLocalList(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          name: name,
        );
    engine.schedulePush();
  }

  Widget _banners(
    House house,
    List<Member> members,
    Trip? activeTrip,
    bool isOwner,
    String aiState,
    SyncStatus? sync,
    AiStatus? aiStatus,
  ) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final banners = <Widget>[];
    if (activeTrip != null) {
      final shopper = memberName(members, activeTrip.startedBy);
      banners.add(
        _Banner(
          icon: Icons.shopping_cart,
          color: scheme.primaryContainer,
          text: l10n.shoppingNow(shopper.isEmpty ? l10n.member : shopper),
          action: TextButton(
            onPressed: () => context.go('/house/${widget.houseId}/shopping'),
            child: Text(l10n.continueLabel),
          ),
        ),
      );
    }
    if (aiState == 'no_key' || aiState == 'key_error') {
      banners.add(
        _Banner(
          icon: Icons.key_off,
          color: scheme.errorContainer,
          text: isOwner ? l10n.noKeyOwner : l10n.noKeyMember,
          action: isOwner
              ? TextButton(
                  onPressed: () =>
                      context.go('/house/${widget.houseId}/settings/ai'),
                  child: Text(l10n.fix),
                )
              : null,
        ),
      );
    } else if (aiState == 'paused_budget') {
      banners.add(
        _Banner(
          icon: Icons.pause_circle_outline,
          color: scheme.tertiaryContainer,
          text: l10n.aiPaused,
        ),
      );
    } else if (isOwner && aiStatus != null && aiStatus.pct >= 0.8) {
      banners.add(
        _Banner(
          icon: Icons.speed,
          color: scheme.tertiaryContainer,
          text: l10n.budgetWarning,
        ),
      );
    }
    if (sync != null && (!sync.online || sync.pending > 0)) {
      banners.add(
        _Banner(
          icon: Icons.cloud_off,
          color: scheme.surfaceContainerHighest,
          text: l10n.offlineSyncing,
        ),
      );
    }
    if (banners.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(children: banners),
    );
  }

  Widget _addBar(AppLocalizations l10n, String locale) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: _addController,
        focusNode: _addFocus,
        minLines: 1,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          hintText: l10n.addAnything,
          prefixIcon: const Icon(Icons.edit_outlined),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_micAvailable)
                IconButton(
                  tooltip: l10n.voice,
                  onPressed: _toggleVoice,
                  icon: Icon(
                    _listening ? Icons.mic : Icons.mic_none,
                    color: _listening
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                ),
              IconButton(
                onPressed: _addFromInput,
                icon: const Icon(Icons.add_circle),
              ),
            ],
          ),
        ),
        onChanged: _onChanged,
        onSubmitted: (_) => _addFromInput(),
      ),
    );
  }

  Widget _suggestionRow(String locale) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final s = _suggestions[index];
          return ActionChip(
            avatar: Text(aisleEmoji(s.aisleId)),
            label: Text(s.displayName),
            onPressed: () {
              _addOne(s.displayName, aisleId: s.aisleId);
              _addController.clear();
              setState(() => _suggestions = const []);
            },
          );
        },
      ),
    );
  }

  Widget _restockRow() {
    final restock =
        ref.watch(restockProvider(widget.houseId)).value ?? const [];
    if (restock.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.runningLow,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          for (final suggestion in restock.take(4))
            InputChip(
              label: Text(suggestion['name']?.toString() ?? ''),
              onPressed: () => _addOne(suggestion['name']?.toString() ?? ''),
              onDeleted: () => ref
                  .read(apiClientProvider)
                  .snoozeRestock(
                    widget.houseId,
                    suggestion['canonicalKey']?.toString() ?? '',
                  ),
            ),
        ],
      ),
    );
  }

  Widget _controls(AppLocalizations l10n) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<_ViewMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: _ViewMode.aisle, label: Text(l10n.byAisle)),
            ButtonSegment(
              value: _ViewMode.priority,
              label: Text(l10n.byPriority),
            ),
            ButtonSegment(value: _ViewMode.az, label: Text(l10n.aToZ)),
          ],
          selected: {_mode},
          onSelectionChanged: (value) => setState(() => _mode = value.first),
        ),
        for (final entry in [
          ('all', l10n.all),
          ('must', l10n.mustBuy),
          ('mine', l10n.mine),
          ('missing', l10n.missing),
        ])
          FilterChip(
            label: Text(entry.$2),
            selected: _filter == entry.$1,
            onSelected: (_) => setState(() => _filter = entry.$1),
          ),
      ],
    );
  }

  List<Item> _filtered(
    List<Item> items,
    List<Item> missing,
    String? userId,
    bool isOwner,
  ) {
    var list = items;
    if (_filter == 'must') {
      list = items.where((i) => i.importanceLevel == 'must').toList();
    }
    if (_filter == 'mine') {
      list = items.where((i) => i.createdBy == userId).toList();
    }
    if (_filter == 'missing') return missing;
    return list;
  }

  List<Widget> _sections(House house, String locale, List<Item> items) {
    if (_mode == _ViewMode.priority) {
      final sorted = [...items]..sort(_importanceCompare);
      return _flatTiles(house, locale, sorted);
    }
    if (_mode == _ViewMode.az) {
      final sorted = [...items]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return _flatTiles(house, locale, sorted);
    }
    final stores = ref.read(storesProvider(widget.houseId)).value ?? const [];
    final order = stores.isEmpty
        ? kAisleIds
        : (jsonDecode(stores.first.sectionOrderJson) as List).cast<String>();
    final grouped = <String, List<Item>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.aisleId, () => []).add(item);
    }
    final result = <Widget>[];
    for (final aisle in order) {
      final section = grouped.remove(aisle);
      if (section == null || section.isEmpty) continue;
      result.addAll(_sectionTiles(house, locale, aisle, section));
    }
    for (final entry in grouped.entries) {
      result.addAll(_sectionTiles(house, locale, entry.key, entry.value));
    }
    return result;
  }

  List<Widget> _sectionTiles(
    House house,
    String locale,
    String aisle,
    List<Item> items,
  ) {
    final collapsed = _collapsed.contains(aisle);
    final total = items.fold<int>(
      0,
      (sum, item) => sum + (item.lineTypMinor ?? 0),
    );
    return [
      AisleSectionHeader(
        aisleId: aisle,
        count: items.length,
        total: total == 0 ? null : moneyText(house, total, approximate: true),
        locale: locale,
        collapsed: collapsed,
        onTap: () => setState(() {
          if (collapsed) {
            _collapsed.remove(aisle);
          } else {
            _collapsed.add(aisle);
          }
        }),
      ),
      if (!collapsed)
        for (final item in items) _itemTile(house, item),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _flatTiles(House house, String locale, List<Item> items) => [
    for (final item in items) _itemTile(house, item),
  ];

  Widget _itemTile(House house, Item item) {
    final image = imageUrlFor(
      house,
      item.photoKey,
      ref.read(apiClientProvider).baseUrl,
    );
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) async {
        final engine = ref.read(syncEngineProvider);
        final db = ref.read(databaseProvider);
        await db.deleteLocalItem(
          houseId: widget.houseId,
          itemId: item.id,
          hlc: engine.nextHlc(),
        );
        engine.schedulePush();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).delete),
            action: SnackBarAction(
              label: AppLocalizations.of(context).undo,
              onPressed: () => db.restoreLocalItem(
                houseId: widget.houseId,
                itemId: item.id,
                hlc: engine.nextHlc(),
              ),
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => showItemSheet(
              context,
              houseId: widget.houseId,
              itemId: item.id,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  AisleAvatar(aisleId: item.aisleId, size: 46, photoUrl: image),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (item.needsClarification)
                              const Padding(
                                padding: EdgeInsetsDirectional.only(start: 6),
                                child: Icon(Icons.help_outline, size: 16),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (item.quantity != null)
                              Text(
                                quantityText(item.quantity, item.unit),
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                            if (item.quantity != null) const SizedBox(width: 8),
                            if (item.lineTypMinor != null)
                              Text(
                                moneyText(
                                  house,
                                  item.lineTypMinor,
                                  approximate: item.isEstimate,
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontStyle: item.isEstimate
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            if (item.enrichState == 'pending' ||
                                item.enrichState == 'blocked')
                              const Padding(
                                padding: EdgeInsetsDirectional.only(start: 8),
                                child: SizedBox(
                                  width: 11,
                                  height: 11,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ImportanceDots(level: item.importanceLevel),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _budgetSections(
    House house,
    String locale,
    List<Item> items,
    int budgetMinor,
  ) {
    final sorted = [...items]..sort(_importanceCompare);
    final result = <Widget>[];
    var running = 0;
    var crossed = false;
    for (final item in sorted) {
      running += item.lineTypMinor ?? 0;
      if (!crossed && running > budgetMinor) {
        crossed = true;
        result.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Divider(
                    color: Theme.of(context).colorScheme.error,
                    thickness: 1,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    AppLocalizations.of(context).overBudget,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: Theme.of(context).colorScheme.error,
                    thickness: 1,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      result.add(_itemTile(house, item));
    }
    return result;
  }

  int _importanceCompare(Item a, Item b) {
    const rank = {'must': 0, 'should': 1, 'nice': 2};
    final r = (rank[a.importanceLevel] ?? 3).compareTo(
      rank[b.importanceLevel] ?? 3,
    );
    if (r != 0) return r;
    final score = (b.importance ?? 0).compareTo(a.importance ?? 0);
    if (score != 0) return score;
    return a.createdAt.compareTo(b.createdAt);
  }

  Widget _emptyState(AppLocalizations l10n, House house) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text(aisleEmoji('other'), style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(l10n.welcomeExamples, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final example in ['milk', '2 dozen eggs', 'diapers size 3'])
                ActionChip(
                  label: Text(example),
                  onPressed: () {
                    _addController.text = example;
                    _addFromInput();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footer(
    House house,
    AppLocalizations l10n,
    List<Item> items,
    Trip? activeTrip,
    List<ListEntry> lists,
  ) {
    final typ = items.estimatedTotal;
    final low = items.fold<int>(0, (sum, i) => sum + (i.line?.low ?? 0));
    final high = items.fold<int>(0, (sum, i) => sum + (i.line?.high ?? 0));
    final unpriced = items.unpricedCount;
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      items.isEmpty
                          ? ''
                          : '${l10n.estimatedTotal} ${moneyText(house, typ, approximate: true)}'
                                '${high > 0 ? '  (${rangeText(house, low, high)})' : ''}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (unpriced > 0)
                      Text(
                        l10n.itemsUnpriced(unpriced),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: lists.isEmpty
                    ? null
                    : () => context.go('/house/${widget.houseId}/shopping'),
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(l10n.imShopping),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _settings(House house) {
    try {
      final decoded = jsonDecode(house.settingsJson);
      return decoded is Map ? decoded.cast<String, dynamic>() : const {};
    } catch (_) {
      return const {};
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
}

class _Suggestion {
  const _Suggestion(
    this.displayName,
    this.nameEn,
    this.aisleId,
    this.localSpecialty,
    this.source,
  );
  final String displayName;
  final String nameEn;
  final String aisleId;
  final bool localSpecialty;
  final String source;
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.text,
    this.action,
  });
  final IconData icon;
  final Color color;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          ?action,
        ],
      ),
    );
  }
}
