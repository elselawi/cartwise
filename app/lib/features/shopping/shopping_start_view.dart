import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';

/// "Start shopping" view shown when the house has no active trip.
class ShoppingStartView extends ConsumerStatefulWidget {
  const ShoppingStartView({
    super.key,
    required this.houseId,
    required this.house,
  });

  final String houseId;
  final House house;

  @override
  ConsumerState<ShoppingStartView> createState() => _ShoppingStartViewState();
}

class _ShoppingStartViewState extends ConsumerState<ShoppingStartView> {
  final _budget = TextEditingController();
  String? _listId;
  String? _storeId;
  bool _initialized = false;
  bool _storeChosen = false;
  bool _starting = false;
  String? _budgetError;

  @override
  void initState() {
    super.initState();
    final budget = _defaultBudgetMinor();
    if (budget != null) {
      _budget.text = fromMinor(
        budget,
        widget.house.currencyExp,
      ).toStringAsFixed(widget.house.currencyExp);
    }
  }

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  int? _defaultBudgetMinor() {
    try {
      final settings = jsonDecode(widget.house.settingsJson);
      if (settings is Map) {
        return (settings['tripBudgetMinor'] as num?)?.toInt();
      }
    } catch (_) {
      // Settings are only a convenience; a malformed payload means no default.
    }
    return null;
  }

  void _initialize(List<ListEntry> lists, List<Store> stores) {
    if (!_initialized && lists.isNotEmpty) {
      _initialized = true;
      _listId = lists.first.id;
    }
    if (!_storeChosen && stores.isNotEmpty) {
      _storeId = _defaultStore(stores)?.id;
    }
  }

  Store? _defaultStore(List<Store> stores) {
    if (stores.isEmpty) return null;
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

  Future<void> _start(List<ListEntry> lists) async {
    if (_starting) return;
    final listId = _listId ?? (lists.isEmpty ? null : lists.first.id);
    if (listId == null) return;

    int? budgetMinor;
    final text = _budget.text.trim();
    if (text.isNotEmpty) {
      budgetMinor = parseMoneyToMinor(text, widget.house.currencyExp);
      if (budgetMinor == null) {
        setState(
          () => _budgetError = AppLocalizations.of(context).enterValidAmount,
        );
        return;
      }
    }

    setState(() {
      _starting = true;
      _budgetError = null;
    });
    final session = ref.read(sessionControllerProvider).value;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .startLocalTrip(
          houseId: widget.houseId,
          listId: listId,
          startedBy: session?.user?.id ?? '',
          hlc: engine.nextHlc(),
          storeId: _storeId,
          budgetMinor: budgetMinor,
        );
    engine.schedulePush();
    if (mounted) setState(() => _starting = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listsAsync = ref.watch(listsProvider(widget.houseId));
    final lists = listsAsync.value ?? const <ListEntry>[];
    final stores =
        ref.watch(storesProvider(widget.houseId)).value ?? const <Store>[];
    _initialize(lists, stores);

    final listId = _listId;
    final openItems = listId == null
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
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.close,
          onPressed: () => context.go('/house/${widget.houseId}/lists'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(l10n.startShopping),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: listsAsync.isLoading && !listsAsync.hasValue
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: lists.isEmpty
                            ? _emptyLists(context, l10n)
                            : _form(
                                context,
                                l10n,
                                scheme,
                                lists,
                                stores,
                                openItems,
                              ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _emptyLists(BuildContext context, AppLocalizations l10n) {
    return [
      const Text(
        '🛒',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 44),
      ),
      const SizedBox(height: 12),
      Text(
        l10n.noListsTitle,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(l10n.createListBeforeTrip, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => context.go('/house/${widget.houseId}/lists'),
        child: Text(l10n.lists),
      ),
    ];
  }

  List<Widget> _form(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    List<ListEntry> lists,
    List<Store> stores,
    List<Item> openItems,
  ) {
    final list = lists.firstWhere(
      (entry) => entry.id == _listId,
      orElse: () => lists.first,
    );
    final total = openItems.estimatedTotal;
    return [
      Row(
        children: [
          const Text('🛒', style: TextStyle(fontSize: 36)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.imShopping,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${list.emoji} ${list.name} · ${openItems.length} '
                  '${total > 0 ? '· ${moneyText(widget.house, total, approximate: true)}' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      if (stores.isNotEmpty) ...[
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          initialValue: stores.any((store) => store.id == _storeId)
              ? _storeId
              : '',
          decoration: InputDecoration(
            labelText: l10n.store,
            prefixIcon: const Icon(Icons.storefront_outlined),
          ),
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(AppLocalizations.of(context).noStore),
            ),
            for (final store in stores)
              DropdownMenuItem(value: store.id, child: Text(store.name)),
          ],
          onChanged: (value) => setState(() {
            _storeChosen = true;
            _storeId = (value ?? '').isEmpty ? null : value;
          }),
        ),
      ],
      if (lists.length > 1) ...[
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: list.id,
          decoration: InputDecoration(
            labelText: l10n.lists,
            prefixIcon: const Icon(Icons.list_alt),
          ),
          items: [
            for (final entry in lists)
              DropdownMenuItem(
                value: entry.id,
                child: Text('${entry.emoji} ${entry.name}'),
              ),
          ],
          onChanged: (value) => setState(() => _listId = value),
        ),
      ],
      const SizedBox(height: 12),
      TextField(
        controller: _budget,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.budgetOptional,
          prefixIcon: const Icon(Icons.savings_outlined),
          suffixText: widget.house.currency,
          errorText: _budgetError,
          helperText: l10n.tripBudget,
        ),
      ),
      const SizedBox(height: 8),
      if (openItems.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.startItemsSummary(
              openItems.length,
              moneyText(
                widget.house,
                openItems.estimatedTotal,
                approximate: true,
              ),
            ),
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: _starting || lists.isEmpty ? null : () => _start(lists),
        icon: _starting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.shopping_cart),
        label: Text(l10n.start),
      ),
    ];
  }
}
