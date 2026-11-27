import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:collection/collection.dart';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/generated/aisles.g.dart';
import '../../core/haptics.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../core/quantity.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';
import '../../widgets/brand_widgets.dart';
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
  bool _addFocused = false;
  String? _activeListId;

  @override
  void initState() {
    super.initState();
    _addFocus.addListener(_onFocusChanged);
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
    _addFocus.removeListener(_onFocusChanged);
    _debounce?.cancel();
    _toastDebounce?.cancel();
    _addController.dispose();
    _addFocus.dispose();
    super.dispose();
  }

  String _locale(House? house) => house?.language == 'ar' ? 'ar' : 'en';

  void _onFocusChanged() {
    if (mounted && _addFocused != _addFocus.hasFocus) {
      setState(() => _addFocused = _addFocus.hasFocus);
    }
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.goodMorning;
    if (hour < 18) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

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
          _Suggestion(entry.name, entry.name, entry.aisleId, false, 'history'),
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
    AppHaptics.success();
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
    AppHaptics.warning();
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
    AppHaptics.tap();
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
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final visible = _filtered(items, missing, session?.user?.id, isOwner);
    final budgetMinor =
        activeTrip?.budgetMinor ?? _settings(house)['tripBudgetMinor'] as int?;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _topBar(house, lists, listId, l10n, session),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: RefreshIndicator(
                    onRefresh: () => ref.read(syncEngineProvider).syncNow(),
                    edgeOffset: 12,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      children: [
                        _hero(house, items, l10n, session),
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
                        const SizedBox(height: 6),
                        _controls(l10n, visible.length),
                        if (visible.isEmpty)
                          _emptyState(l10n, house)
                        else if (budgetMinor != null &&
                            budgetMinor > 0 &&
                            items.isNotEmpty)
                          ..._budgetSections(
                            house,
                            locale,
                            visible,
                            budgetMinor,
                          )
                        else
                          ..._sections(house, locale, visible),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1108),
                child: _footer(house, l10n, items, activeTrip, lists),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(
    House house,
    List<ListEntry> lists,
    String listId,
    AppLocalizations l10n,
    SessionState? session,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _houseSwitcher(house),
            ),
          ),
          if (lists.length > 1) ...[
            _listChip(lists, listId),
            const SizedBox(width: 4),
          ],
          IconButton(
            tooltip: l10n.settings,
            onPressed: () {
              AppHaptics.select();
              context.go('/house/${widget.houseId}/settings');
            },
            icon: const Icon(Icons.tune_rounded),
          ),
          PressScale(
            onTap: () => context.push('/me'),
            child: CircleAvatar(
              radius: 19,
              backgroundColor: _hexColor(session?.user?.color),
              child: Text(
                (session?.user?.displayName ?? '?').characters.first
                    .toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(
    House house,
    List<Item> items,
    AppLocalizations l10n,
    SessionState? session,
  ) {
    final name = session?.user?.displayName.trim() ?? '';
    final firstName = name.isEmpty ? '' : name.split(' ').first;
    final total = items.estimatedTotal;
    final must = items.where((item) => item.mustBuy).length;

    return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Container(
              decoration: const BoxDecoration(gradient: AppGradients.hero),
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: -34,
                    end: -18,
                    child: _Orb(
                      color: AppColors.lime.withValues(alpha: 0.13),
                      size: 140,
                    ),
                  ),
                  PositionedDirectional(
                    bottom: -58,
                    start: 90,
                    child: _Orb(
                      color: AppColors.coral.withValues(alpha: 0.14),
                      size: 130,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Eyebrow(
                                l10n.yourKitchenInSync,
                                color: AppColors.lime.withValues(alpha: 0.92),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.13),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    size: 12,
                                    color: AppColors.lime,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.aiSorted,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          firstName.isEmpty
                              ? _greeting(l10n)
                              : l10n.greetingWithName(
                                  _greeting(l10n),
                                  firstName,
                                ),
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 34,
                                height: 1.02,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          items.isEmpty
                              ? l10n.yourListIsClearBody
                              : l10n.readyItems(items.length),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.74),
                                height: 1.35,
                              ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _HeroMetric(
                              label: l10n.yourList,
                              value: '${items.length}',
                              icon: Icons.list_alt_rounded,
                            ),
                            const SizedBox(width: 8),
                            _HeroMetric(
                              label: l10n.estimatedTotal,
                              value: items.isEmpty
                                  ? '—'
                                  : moneyText(house, total, approximate: true),
                              icon: Icons.payments_outlined,
                              wide: true,
                            ),
                            if (must > 0) ...[
                              const SizedBox(width: 8),
                              _HeroMetric(
                                label: l10n.mustBuy,
                                value: '$must',
                                icon: Icons.local_fire_department_rounded,
                                accent: AppColors.citrus,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 450.ms)
        .slideY(begin: 0.04, end: 0, curve: AppMotion.gentle);
  }

  Widget _houseSwitcher(House house) {
    final houses = ref.watch(housesStreamProvider).value ?? const [];
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      onSelected: (id) async {
        AppHaptics.select();
        await ref.read(activeHouseIdProvider.notifier).select(id);
        await ref.read(syncEngineProvider).start(id);
        if (mounted) context.go('/house/$id/lists');
      },
      itemBuilder: (context) => houses
          .map((h) => PopupMenuItem(value: h.id, child: Text(h.name)))
          .toList(),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(6, 5, 10, 5),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
          boxShadow: AppShadows.soft(Theme.of(context).brightness),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppGradients.hero,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.cottage_rounded,
                size: 18,
                color: AppColors.lime,
              ),
            ),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                house.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          ],
        ),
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
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: AnimatedContainer(
        duration: AppMotion.base,
        curve: AppMotion.gentle,
        padding: const EdgeInsets.fromLTRB(7, 7, 7, 7),
        decoration: BoxDecoration(
          gradient: dark
              ? AppGradients.darkCard
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xFFFFF8EA)],
                ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: _addFocused
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.7),
            width: _addFocused ? 1.8 : 1,
          ),
          boxShadow: [
            ...AppShadows.soft(Theme.of(context).brightness),
            if (_addFocused)
              ...AppShadows.glow(scheme.primary.withValues(alpha: 0.18)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: AppGradients.ai,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.forest,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: TextField(
                controller: _addController,
                focusNode: _addFocus,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontSize: 16),
                decoration: InputDecoration(
                  hintText: l10n.addAnything,
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  isDense: true,
                ),
                onChanged: _onChanged,
                onSubmitted: (_) => _addFromInput(),
              ),
            ),
            if (_micAvailable)
              IconButton(
                tooltip: l10n.voice,
                onPressed: () {
                  AppHaptics.tap();
                  _toggleVoice();
                },
                icon: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  child: Icon(
                    _listening
                        ? Icons.graphic_eq_rounded
                        : Icons.mic_none_rounded,
                    key: ValueKey(_listening),
                    color: _listening ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            PressScale(
              onTap: _addFromInput,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.pine, AppColors.forest],
                  ),
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: AppShadows.glow(AppColors.forest),
                ),
                child: const Icon(
                  Icons.arrow_upward_rounded,
                  color: AppColors.lime,
                  size: 21,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _suggestionRow(String locale) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 8),
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final s = _suggestions[index];
          final ai = s.source == 'ai' || s.source == 'cache';
          return PressScale(
                onTap: () {
                  AppHaptics.success();
                  _addOne(s.displayName, aisleId: s.aisleId);
                  _addController.clear();
                  setState(() => _suggestions = const []);
                },
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow
                        .withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          aisleEmoji(s.aisleId),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      if (ai) ...[
                        const SizedBox(width: 7),
                        const Icon(
                          Icons.auto_awesome,
                          size: 12,
                          color: AppColors.mint,
                        ),
                      ],
                    ],
                  ),
                ),
              )
              .animate()
              .fadeIn(delay: (index * 28).ms)
              .slideX(begin: 0.08, end: 0, curve: AppMotion.gentle);
        },
      ),
    );
  }

  Widget _restockRow() {
    final restock =
        ref.watch(restockProvider(widget.houseId)).value ?? const [];
    if (restock.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.wb_sunny_outlined,
                size: 14,
                color: AppColors.citrus,
              ),
              const SizedBox(width: 5),
              Text(
                l10n.runningLow,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: restock.take(4).length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final suggestion = restock[index];
                return PressScale(
                  onTap: () => _addOne(suggestion['name']?.toString() ?? ''),
                  child: Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 11, 5),
                    decoration: BoxDecoration(
                      color: AppColors.citrus.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.citrus.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          aisleEmoji(
                            suggestion['aisleId']?.toString() ?? 'other',
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          suggestion['name']?.toString() ?? '',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(Icons.add_rounded, size: 14),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(AppLocalizations l10n, int count) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.yourList,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (mode, label) in [
                      (_ViewMode.aisle, l10n.byAisle),
                      (_ViewMode.priority, l10n.byPriority),
                      (_ViewMode.az, l10n.aToZ),
                    ])
                      PressScale(
                        onTap: () {
                          AppHaptics.select();
                          setState(() => _mode = mode);
                        },
                        child: AnimatedContainer(
                          duration: AppMotion.fast,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: _mode == mode
                                ? scheme.surfaceContainerLow
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: _mode == mode
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.06,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            label,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: _mode == mode
                                      ? scheme.onSurface
                                      : scheme.onSurfaceVariant,
                                  fontWeight: _mode == mode
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              for (final (filter, label) in [
                ('all', l10n.all),
                ('must', l10n.mustBuy),
                ('mine', l10n.mine),
                ('missing', l10n.missing),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _filter == filter,
                  onSelected: (_) {
                    AppHaptics.select();
                    setState(() => _filter = filter);
                  },
                ),
            ],
          ),
        ],
      ),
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
        onTap: () {
          AppHaptics.select();
          setState(() {
            if (collapsed) {
              _collapsed.remove(aisle);
            } else {
              _collapsed.add(aisle);
            }
          });
        },
      ),
      AnimatedSize(
        duration: AppMotion.base,
        curve: AppMotion.gentle,
        alignment: Alignment.topCenter,
        child: collapsed
            ? const SizedBox.shrink()
            : Column(
                children: [
                  for (final item in items) _itemTile(house, item),
                  const SizedBox(height: 4),
                ],
              ),
      ),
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
    final scheme = Theme.of(context).colorScheme;
    final pending =
        item.enrichState == 'pending' || item.enrichState == 'blocked';
    return Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              gradient: AppGradients.coralPop,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
            ),
          ),
          onDismissed: (_) async {
            AppHaptics.warning();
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
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: Material(
                color: scheme.surfaceContainerLow,
                child: InkWell(
                  onTap: () {
                    AppHaptics.tap();
                    showItemSheet(
                      context,
                      houseId: widget.houseId,
                      itemId: item.id,
                    );
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 74),
                    padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 11, 9),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 520;
                        final priceText = item.lineTypMinor == null
                            ? null
                            : moneyText(
                                house,
                                item.lineTypMinor,
                                approximate: item.isEstimate,
                              );
                        return Row(
                          children: [
                            AisleAvatar(
                              aisleId: item.aisleId,
                              size: 56,
                              photoUrl: image,
                            ),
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
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                            letterSpacing: -0.15,
                                          ),
                                        ),
                                      ),
                                      if (item.needsClarification)
                                        Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                                start: 6,
                                              ),
                                          child: Icon(
                                            Icons.help_outline_rounded,
                                            size: 15,
                                            color: scheme.tertiary,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (item.quantity != null)
                                        Text(
                                          quantityText(
                                            item.quantity,
                                            item.unit,
                                            locale: localeFor(house),
                                          ),
                                          style: TextStyle(
                                            color: scheme.onSurfaceVariant,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      if (!wide && priceText != null)
                                        Text(
                                          priceText,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            fontStyle: item.isEstimate
                                                ? FontStyle.italic
                                                : FontStyle.normal,
                                            color: item.isEstimate
                                                ? scheme.onSurfaceVariant
                                                : scheme.primary,
                                          ),
                                        ),
                                      if (item.mustBuy)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.coral.withValues(
                                              alpha: 0.13,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons
                                                    .local_fire_department_rounded,
                                                size: 12,
                                                color: AppColors.coral,
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                AppLocalizations.of(context)
                                                    .mustBuy,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.coral,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (pending)
                                        const SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (wide && priceText != null) ...[
                              const SizedBox(width: 16),
                              Text(
                                priceText,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  fontStyle: item.isEstimate
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                  color: item.isEstimate
                                      ? scheme.onSurfaceVariant
                                      : scheme.primary,
                                ),
                              ),
                            ],
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                ImportanceDots(
                                  level: item.importanceLevel,
                                  compact: true,
                                ),
                                const SizedBox(height: 7),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 19,
                                  color: scheme.onSurfaceVariant.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 280.ms)
        .slideY(begin: 0.035, end: 0, curve: AppMotion.gentle);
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
      padding: const EdgeInsets.only(top: 12),
      child: BrandEmptyState(
        emoji: '🧺',
        title: l10n.yourListIsClear,
        body: l10n.yourListIsClearBody,
        action: Column(
          children: [
            FilledButton.icon(
              onPressed: () {
                AppHaptics.tap();
                _addFocus.requestFocus();
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addFirstItem),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final example in [
                  l10n.exampleMilk,
                  l10n.exampleEggs,
                  l10n.exampleDiapers,
                ])
                  ActionChip(
                    label: Text(example),
                    avatar: const Icon(Icons.auto_awesome, size: 13),
                    onPressed: () {
                      _addController.text = example;
                      _addFromInput();
                    },
                  ),
              ],
            ),
          ],
        ),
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
    final open = items.where((item) => item.status == 'open').length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
            decoration: BoxDecoration(
              gradient: AppGradients.hero,
              borderRadius: BorderRadius.circular(26),
              boxShadow: AppShadows.soft(Theme.of(context).brightness),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        items.isEmpty
                            ? l10n.readyToShop
                            : moneyText(house, typ, approximate: true),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items.isEmpty
                            ? l10n.addFirstItem
                            : [
                                l10n.estimatedTotal,
                                l10n.readyItems(open),
                                if (high > 0) rangeText(house, low, high),
                                if (unpriced > 0) l10n.itemsUnpriced(unpriced),
                              ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.white.withValues(alpha: 0.64),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.forest,
                    minimumSize: const Size(132, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: lists.isEmpty
                      ? null
                      : () {
                          AppHaptics.tap();
                          context.go('/house/${widget.houseId}/shopping');
                        },
                  icon: const Icon(Icons.shopping_basket_rounded, size: 18),
                  label: Text(
                    activeTrip == null ? l10n.imShopping : l10n.continueLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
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

class _Orb extends StatelessWidget {
  const _Orb({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
    this.wide = false,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color? accent;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      flex: wide ? 2 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: accent ?? AppColors.lime),
            const SizedBox(width: 7),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.62),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
