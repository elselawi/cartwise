import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/generated/aisles.g.dart';
import '../../core/money.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';

class HouseSettingsScreen extends ConsumerStatefulWidget {
  const HouseSettingsScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<HouseSettingsScreen> createState() =>
      _HouseSettingsScreenState();
}

class _HouseSettingsScreenState extends ConsumerState<HouseSettingsScreen> {
  static const _diets = [
    'halal',
    'kosher',
    'vegetarian',
    'vegan',
    'gluten-free',
    'lactose-free',
    'nut-free',
  ];

  bool _busy = false;
  String? _exporting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final houseAsync = ref.watch(houseProvider(widget.houseId));
    final house = houseAsync.value;
    final session = ref.watch(sessionControllerProvider).value;
    final isOwner = _roleOf(session, widget.houseId) == 'owner';
    final lists =
        ref.watch(listsProvider(widget.houseId)).value ?? const <ListEntry>[];
    final stores =
        ref.watch(storesProvider(widget.houseId)).value ?? const <Store>[];
    final members =
        ref.watch(membersProvider(widget.houseId)).value ?? const <Member>[];
    final countries =
        ref.watch(countriesProvider).value ?? const <CountryOption>[];

    if (house == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(leading: _backButton(l10n), title: Text(l10n.settings)),
        body: houseAsync.hasError
            ? _errorState(
                l10n,
                () => ref.invalidate(houseProvider(widget.houseId)),
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }

    final locale = localeFor(house);
    final settings = _safeMap(house.settingsJson);
    final profile = _safeIntMap(house.profileJson);
    final diet = _safeStringList(house.dietJson).toSet();
    final budgetMinor = (settings['tripBudgetMinor'] as num?)?.toInt();
    CountryOption? country;
    for (final option in countries) {
      if (option.iso2 == house.countryCode) {
        country = option;
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: _backButton(l10n),
        title: Text(house.name),
        actions: [
          IconButton(
            tooltip: l10n.syncNow,
            onPressed: () => unawaited(ref.read(syncEngineProvider).syncNow()),
            icon: const Icon(Icons.sync),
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
              _houseCard(l10n, house, isOwner, country),
              const SizedBox(height: 12),
              _householdCard(l10n, house, isOwner, profile),
              const SizedBox(height: 12),
              _dietCard(l10n, house, isOwner, diet),
              const SizedBox(height: 12),
              _budgetCard(l10n, house, isOwner, budgetMinor),
              const SizedBox(height: 12),
              _listsCard(l10n, house, lists),
              const SizedBox(height: 12),
              _storesCard(l10n, house, stores, locale),
              const SizedBox(height: 12),
              _linksCard(l10n, house, isOwner, members.length),
              const SizedBox(height: 12),
              _exportCard(l10n, house),
              const SizedBox(height: 12),
              if (isOwner)
                _dangerCard(l10n, house)
              else
                _leaveCard(l10n, house, session?.user?.id),
            ],
          ),
        ),
      ),
    );
  }

  // ───────── house info ─────────

  Widget _houseCard(
    AppLocalizations l10n,
    House house,
    bool isOwner,
    CountryOption? country,
  ) {
    return _SettingsCard(
      title: l10n.house,
      children: [
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: Text(l10n.houseName),
          subtitle: Text(house.name),
          trailing: isOwner
              ? IconButton(
                  tooltip: l10n.save,
                  onPressed: () => _renameHouse(house),
                  icon: const Icon(Icons.edit_outlined),
                )
              : null,
        ),
        ListTile(
          leading: Text(
            country?.flag ?? '🌍',
            style: const TextStyle(fontSize: 22),
          ),
          title: Text(l10n.country),
          subtitle: Text(
            country?.displayName(
                  Localizations.localeOf(context).languageCode,
                ) ??
                house.countryCode,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.location_city_outlined),
          title: Text(l10n.city),
          subtitle: Text(house.cityName),
          onTap: isOwner && !_busy ? () => _changeLocation(house) : null,
          trailing: isOwner
              ? (_busy
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: l10n.changeLocation,
                        onPressed: () => _changeLocation(house),
                        icon: const Icon(Icons.public),
                      ))
              : null,
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l10n.language),
          subtitle: Text(house.language == 'ar' ? 'العربية' : 'English'),
          trailing: isOwner
              ? PopupMenuButton<String>(
                  tooltip: l10n.language,
                  initialValue: house.language,
                  onSelected: (value) => _setLanguage(house, value),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'en', child: Text('English')),
                    PopupMenuItem(value: 'ar', child: Text('العربية')),
                  ],
                )
              : null,
        ),
        ListTile(
          leading: const Icon(Icons.payments_outlined),
          title: Text(l10n.currencyLabel),
          subtitle: Text('${house.currency} · ${house.timezone}'),
        ),
      ],
    );
  }

  Future<void> _renameHouse(House house) async {
    final l10n = AppLocalizations.of(context);
    final name = await _askText(
      title: l10n.houseName,
      label: l10n.houseName,
      initial: house.name,
      maxLength: 80,
    );
    if (name == null || name.isEmpty || name == house.name || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchHouseLocal(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          name: name,
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.houseNameUpdated);
  }

  Future<void> _setLanguage(House house, String language) async {
    final l10n = AppLocalizations.of(context);
    if (language == house.language) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchHouseLocal(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          language: language,
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.languageUpdated);
  }

  Future<void> _changeLocation(House house) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final countries = await ref.read(countriesProvider.future);
    if (!mounted) return;
    final country = await showModalBottomSheet<CountryOption>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CountryPickerSheet(
        countries: countries,
        selected: house.countryCode,
      ),
    );
    if (country == null || !mounted) return;
    final city = await showModalBottomSheet<CityOption>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CityPickerSheet(country: country.iso2),
    );
    if (city == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(apiClientProvider)
          .changeLocation(
            widget.houseId,
            countryCode: country.iso2,
            cityGeonameId: city.geonameId,
          );
      try {
        await ref.read(sessionControllerProvider.notifier).refresh();
      } catch (_) {
        // The location change succeeded; the next sync refreshes the session.
      }
      try {
        await ref.read(syncEngineProvider).syncNow();
      } catch (_) {
        // Queued work will catch up on the next sync.
      }
      if (!mounted) return;
      _snack(l10n.locationUpdated(city.name, country.displayName(locale)));
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isOffline) {
        _snack('${l10n.locationOffline} ${e.message}', error: true);
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ───────── household profile ─────────

  Widget _householdCard(
    AppLocalizations l10n,
    House house,
    bool isOwner,
    Map<String, int> profile,
  ) {
    final fields = <(String, String, IconData)>[
      ('adults', l10n.adults, Icons.person_outline),
      ('children', l10n.children, Icons.child_care_outlined),
      ('babies', l10n.babies, Icons.crib_outlined),
      ('pets', l10n.pets, Icons.pets_outlined),
    ];
    return _SettingsCard(
      title: l10n.household,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: fields.map((field) {
              final (key, label, icon) = field;
              return _CounterPill(
                icon: icon,
                label: label,
                value: profile[key] ?? (key == 'adults' ? 2 : 0),
                onChanged: isOwner
                    ? (value) => _setProfile(house, key, value)
                    : null,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _setProfile(House house, String key, int value) async {
    final latest = await ref.read(databaseProvider).houseById(widget.houseId);
    final profile = _safeIntMap(latest?.profileJson ?? house.profileJson);
    final next = Map<String, int>.from(profile)..[key] = value;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchHouseLocal(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          profile: next,
        );
    engine.schedulePush();
  }

  // ───────── diet ─────────

  Widget _dietCard(
    AppLocalizations l10n,
    House house,
    bool isOwner,
    Set<String> diet,
  ) {
    return _SettingsCard(
      title: l10n.diet,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _diets.map((entry) {
              final selected = diet.contains(entry);
              if (!isOwner) {
                return Chip(
                  avatar: selected ? const Icon(Icons.check, size: 18) : null,
                  label: Text(_dietLabel(l10n, entry)),
                );
              }
              return FilterChip(
                selected: selected,
                label: Text(_dietLabel(l10n, entry)),
                onSelected: (value) =>
                    unawaited(_setDietEntry(house, entry, value)),
              );
            }).toList(),
          ),
        ),
        if (isOwner)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 12,
              end: 12,
              bottom: 4,
            ),
            child: Text(
              l10n.aiRulesNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  String _dietLabel(AppLocalizations l10n, String id) {
    return switch (id) {
      'halal' => l10n.dietHalal,
      'kosher' => l10n.dietKosher,
      'vegetarian' => l10n.dietVegetarian,
      'vegan' => l10n.dietVegan,
      'gluten-free' => l10n.dietGlutenFree,
      'lactose-free' => l10n.dietLactoseFree,
      'nut-free' => l10n.dietNutFree,
      _ => id,
    };
  }

  Future<void> _setDietEntry(House house, String entry, bool selected) async {
    final latest = await ref.read(databaseProvider).houseById(widget.houseId);
    final diet = _safeStringList(latest?.dietJson ?? house.dietJson).toSet();
    if (selected) {
      diet.add(entry);
    } else {
      diet.remove(entry);
    }
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchHouseLocal(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          diet: diet.toList(),
        );
    engine.schedulePush();
  }

  // ───────── trip budget ─────────

  Widget _budgetCard(
    AppLocalizations l10n,
    House house,
    bool isOwner,
    int? budgetMinor,
  ) {
    return _SettingsCard(
      title: l10n.tripBudget,
      children: [
        ListTile(
          leading: const Icon(Icons.savings_outlined),
          title: Text(l10n.tripBudget),
          subtitle: Text(
            budgetMinor == null
                ? l10n.noDefaultBudget
                : moneyText(house, budgetMinor),
          ),
          trailing: isOwner
              ? IconButton(
                  tooltip: l10n.save,
                  onPressed: () => _editTripBudget(house, budgetMinor),
                  icon: const Icon(Icons.edit_outlined),
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 4,
          ),
          child: Text(
            l10n.tripBudgetHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Future<void> _editTripBudget(House house, int? currentMinor) async {
    final l10n = AppLocalizations.of(context);
    final initial = currentMinor == null
        ? ''
        : _majorText(currentMinor, house.currencyExp);
    final text = await _askText(
      title: l10n.tripBudget,
      label: l10n.budgetAmountLabel(house.currency),
      initial: initial,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
    if (text == null || !mounted) return;
    final trimmed = text.trim();
    int? minor;
    if (trimmed.isNotEmpty) {
      minor = parseMoneyToMinor(trimmed, house.currencyExp);
      if (minor == null) {
        _snack(l10n.enterValidAmountExample, error: true);
        return;
      }
    }
    final latest = await ref.read(databaseProvider).houseById(widget.houseId);
    final settings = _safeMap(latest?.settingsJson ?? house.settingsJson);
    if (minor == null) {
      settings.remove('tripBudgetMinor');
    } else {
      settings['tripBudgetMinor'] = minor;
    }
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchHouseLocal(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          settings: settings,
        );
    engine.schedulePush();
    if (mounted) {
      _snack(minor == null ? l10n.tripBudgetRemoved : l10n.tripBudgetSaved);
    }
  }

  // ───────── lists ─────────

  Widget _listsCard(AppLocalizations l10n, House house, List<ListEntry> lists) {
    return _SettingsCard(
      title: l10n.lists,
      trailing: TextButton.icon(
        onPressed: () => _createList(lists),
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.newList),
      ),
      children: [
        if (lists.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              l10n.noListsYet,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        for (final list in lists)
          ListTile(
            leading: Text(list.emoji, style: const TextStyle(fontSize: 22)),
            title: Text(list.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.renameList,
                  onPressed: () => _renameList(list),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: () => _deleteList(list, lists),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _createList(List<ListEntry> lists) async {
    final l10n = AppLocalizations.of(context);
    if (lists.length >= 20) {
      _snack(l10n.maxLists, error: true);
      return;
    }
    final name = await _askText(
      title: l10n.newList,
      label: l10n.listName,
      maxLength: 80,
    );
    if (name == null || name.isEmpty || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    final sort = lists.isEmpty
        ? 0
        : lists.map((l) => l.sort).reduce((a, b) => a > b ? a : b) + 1;
    await ref
        .read(databaseProvider)
        .upsertLocalList(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          name: name,
          sort: sort,
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.listCreated);
  }

  Future<void> _renameList(ListEntry list) async {
    final l10n = AppLocalizations.of(context);
    final name = await _askText(
      title: l10n.renameList,
      label: l10n.listName,
      initial: list.name,
      maxLength: 80,
    );
    if (name == null || name.isEmpty || name == list.name || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .upsertLocalList(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          id: list.id,
          name: name,
          emoji: list.emoji,
          sort: list.sort,
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.listRenamed);
  }

  Future<void> _deleteList(ListEntry list, List<ListEntry> lists) async {
    final l10n = AppLocalizations.of(context);
    if (lists.length <= 1) {
      _snack(l10n.keepOneList, error: true);
      return;
    }
    final open = await ref
        .read(databaseProvider)
        .openItems(widget.houseId, list.id);
    if (!mounted) return;
    if (open.isNotEmpty) {
      _snack(l10n.listHasOpenItems(open.length), error: true);
      return;
    }
    final confirmed = await _confirm(
      title: l10n.deleteListQuestion(list.name),
      message: l10n.deleteListMessage,
      confirmLabel: l10n.delete,
    );
    if (confirmed != true || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .deleteLocalList(
          houseId: widget.houseId,
          listId: list.id,
          hlc: engine.nextHlc(),
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.listDeleted);
  }

  // ───────── stores ─────────

  Widget _storesCard(
    AppLocalizations l10n,
    House house,
    List<Store> stores,
    String locale,
  ) {
    return _SettingsCard(
      title: l10n.stores,
      trailing: TextButton.icon(
        onPressed: () => _createStore(stores),
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.newStore),
      ),
      children: [
        if (stores.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              l10n.noStoresYet,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        for (final store in stores)
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(store.name),
            subtitle: Text(
              '${l10n.reorderSections} · ${_normalizeOrder(store.sectionOrderJson).length}',
            ),
            trailing: PopupMenuButton<String>(
              tooltip: l10n.settings,
              onSelected: (value) {
                switch (value) {
                  case 'rename':
                    unawaited(_renameStore(store));
                  case 'reorder':
                    unawaited(_reorderStore(store, locale));
                  case 'delete':
                    unawaited(_deleteStore(store));
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'rename', child: Text(l10n.storeName)),
                PopupMenuItem(
                  value: 'reorder',
                  child: Text(l10n.reorderSections),
                ),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _createStore(List<Store> stores) async {
    final l10n = AppLocalizations.of(context);
    if (stores.length >= 10) {
      _snack(l10n.maxStores, error: true);
      return;
    }
    final name = await _askText(
      title: l10n.newStore,
      label: l10n.storeName,
      maxLength: 80,
    );
    if (name == null || name.isEmpty || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .upsertLocalStore(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          name: name,
          sectionOrder: List<String>.from(kAisleIds),
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.storeAdded);
  }

  Future<void> _renameStore(Store store) async {
    final l10n = AppLocalizations.of(context);
    final name = await _askText(
      title: l10n.storeName,
      label: l10n.storeName,
      initial: store.name,
      maxLength: 80,
    );
    if (name == null || name.isEmpty || name == store.name || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .upsertLocalStore(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          id: store.id,
          name: name,
          sectionOrder: _normalizeOrder(store.sectionOrderJson),
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.storeRenamed);
  }

  Future<void> _deleteStore(Store store) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.deleteStoreQuestion(store.name),
      message: l10n.deleteStoreMessage,
      confirmLabel: l10n.delete,
    );
    if (confirmed != true || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .deleteLocalStore(
          houseId: widget.houseId,
          storeId: store.id,
          hlc: engine.nextHlc(),
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.storeDeleted);
  }

  Future<void> _reorderStore(Store store, String locale) async {
    final l10n = AppLocalizations.of(context);
    final current = _normalizeOrder(store.sectionOrderJson);
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _SectionOrderSheet(title: store.name, locale: locale, order: current),
    );
    if (result == null || !mounted) return;
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .upsertLocalStore(
          houseId: widget.houseId,
          hlc: engine.nextHlc(),
          id: store.id,
          name: store.name,
          sectionOrder: result,
        );
    engine.schedulePush();
    if (mounted) _snack(l10n.sectionOrderSaved);
  }

  // ───────── links / export / danger ─────────

  Widget _linksCard(
    AppLocalizations l10n,
    House house,
    bool isOwner,
    int memberCount,
  ) {
    return _SettingsCard(
      title: l10n.settings,
      children: [
        ListTile(
          leading: const Icon(Icons.group_outlined),
          title: Text(l10n.members),
          subtitle: Text('$memberCount'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              context.push('/house/${widget.houseId}/settings/members'),
        ),
        ListTile(
          leading: const Icon(Icons.auto_awesome_outlined),
          title: Text(l10n.aiSettings),
          subtitle: Text(
            aiStateLabel(
              l10n,
              house.aiState.isEmpty ? 'no_key' : house.aiState,
              isOwner: isOwner,
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/house/${widget.houseId}/settings/ai'),
        ),
      ],
    );
  }

  Widget _exportCard(AppLocalizations l10n, House house) {
    return _SettingsCard(
      title: l10n.exportCard,
      children: [
        for (final format in const ['json', 'csv'])
          ListTile(
            leading: Icon(
              format == 'json' ? Icons.data_object : Icons.table_chart_outlined,
            ),
            title: Text(l10n.exportAs(format.toUpperCase())),
            subtitle: Text(
              format == 'json' ? l10n.exportJsonDesc : l10n.exportCsvDesc,
            ),
            trailing: _exporting == format
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
            onTap: _exporting != null
                ? null
                : () => _exportHouse(house, format),
          ),
      ],
    );
  }

  Future<void> _exportHouse(House house, String format) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _exporting = format);
    try {
      final bytes = await ref
          .read(apiClientProvider)
          .exportHouse(widget.houseId, format: format);
      if (!mounted) return;
      if (bytes.isEmpty) {
        _snack(l10n.exportEmpty, error: true);
        return;
      }
      final safeName = house.name
          .trim()
          .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '-')
          .replaceAll(RegExp(r'^-+|-+$'), '');
      final fileName =
          '${safeName.isEmpty ? 'cartwise' : safeName}-export.$format';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: format == 'json' ? 'application/json' : 'text/csv',
              name: fileName,
            ),
          ],
          fileNameOverrides: [fileName],
          subject: '${house.name} — Cartwise export',
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isOffline) {
        _snack('${l10n.exportOffline} ${e.message}', error: true);
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _exporting = null);
    }
  }

  Widget _dangerCard(AppLocalizations l10n, House house) {
    return _SettingsCard(
      title: l10n.dangerZone,
      children: [
        ListTile(
          leading: Icon(
            Icons.delete_forever_outlined,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(
            l10n.deleteHouse,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          subtitle: Text(l10n.deleteHouseDesc),
          onTap: _busy ? null : () => _deleteHouse(house),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 8,
          ),
          child: Text(
            l10n.transferFirst,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Future<void> _deleteHouse(House house) async {
    final l10n = AppLocalizations.of(context);
    var typed = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.deleteHouseQuestion(house.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.deleteHouseBody),
              const SizedBox(height: 16),
              TextField(
                autofocus: true,
                onChanged: (value) => setDialogState(() => typed = value),
                decoration: InputDecoration(
                  labelText: l10n.typeNameToConfirm(house.name),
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
              onPressed: typed.trim() == house.name
                  ? () => Navigator.pop(dialogContext, true)
                  : null,
              child: Text(l10n.delete),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).deleteHouse(widget.houseId, house.name);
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
      if (e.isOffline) {
        _snack('${l10n.deleteHouseOffline} ${e.message}', error: true);
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _leaveCard(AppLocalizations l10n, House house, String? userId) {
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
          subtitle: Text(l10n.rejoinLater),
          onTap: userId == null || _busy
              ? null
              : () => _leaveHouse(house, userId),
        ),
      ],
    );
  }

  Future<void> _leaveHouse(House house, String userId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.leaveHouse,
      message: l10n.leaveHouseConfirm(house.name),
      confirmLabel: l10n.leaveHouse,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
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
      if (e.isOffline) {
        _snack('${l10n.leaveOffline} ${e.message}', error: true);
      } else {
        _snack(e.message, error: true);
      }
    } catch (e) {
      if (mounted) _snack('${l10n.error}: ${errorMessage(e)}', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ───────── helpers ─────────

  Widget _backButton(AppLocalizations l10n) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/house/${widget.houseId}/lists');
      }
    },
  );

  Widget _errorState(AppLocalizations l10n, VoidCallback onRetry) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 40),
          const SizedBox(height: 12),
          Text(l10n.error, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            l10n.houseUnavailable,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    ),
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
    TextInputType? keyboardType,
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
          keyboardType: keyboardType,
          textCapitalization: TextCapitalization.sentences,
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

// ───────── shared widgets ─────────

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

class _CounterPill extends StatelessWidget {
  const _CounterPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.less,
            onPressed: onChanged != null && value > 0
                ? () => onChanged!(value - 1)
                : null,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.more,
            onPressed: onChanged != null && value < 20
                ? () => onChanged!(value + 1)
                : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.countries, required this.selected});
  final List<CountryOption> countries;
  final String selected;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final query = _query.trim().toLowerCase();
    final filtered = widget.countries
        .where(
          (c) =>
              query.isEmpty ||
              c.name.toLowerCase().contains(query) ||
              (c.nameAr?.toLowerCase().contains(query) ?? false) ||
              c.iso2.toLowerCase() == query ||
              c.currency.toLowerCase().contains(query),
        )
        .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: l10n.countryLabel,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final country = filtered[index];
                final active = country.iso2 == widget.selected;
                return ListTile(
                  leading: Text(
                    country.flag,
                    style: const TextStyle(fontSize: 22),
                  ),
                  title: Text(country.displayName(locale)),
                  subtitle: Text('${country.currency} · ${country.timezone}'),
                  trailing: active ? const Icon(Icons.check) : null,
                  selected: active,
                  onTap: () => Navigator.pop(context, country),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CityPickerSheet extends ConsumerStatefulWidget {
  const _CityPickerSheet({required this.country});
  final String country;

  @override
  ConsumerState<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<_CityPickerSheet> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<CityOption> _cities = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted) return;
      setState(() {
        _loading = true;
        _error = null;
      });
      try {
        final cities = await ref
            .read(apiClientProvider)
            .cities(widget.country, value);
        if (!mounted) return;
        setState(() => _cities = cities);
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(
          () => _error = e.isOffline
              ? AppLocalizations.of(context).citySearchOffline
              : e.message,
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => _error = errorMessage(e));
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _query,
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: l10n.cityLabel,
              ),
              onChanged: _search,
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: _cities.length,
              itemBuilder: (context, index) {
                final city = _cities[index];
                return ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(city.name),
                  subtitle: city.admin1 == null ? null : Text(city.admin1!),
                  onTap: () => Navigator.pop(context, city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionOrderSheet extends StatefulWidget {
  const _SectionOrderSheet({
    required this.title,
    required this.locale,
    required this.order,
  });
  final String title;
  final String locale;
  final List<String> order;

  @override
  State<_SectionOrderSheet> createState() => _SectionOrderSheetState();
}

class _SectionOrderSheetState extends State<_SectionOrderSheet> {
  late final List<String> _order = List<String>.from(widget.order);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reorderSections,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        widget.title,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _order.length,
              onReorderItem: (oldIndex, newIndex) {
                setState(() {
                  final item = _order.removeAt(oldIndex);
                  _order.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final id = _order[index];
                return ListTile(
                  key: ValueKey(id),
                  leading: Text(
                    kAisleEmoji[id] ?? '📦',
                    style: const TextStyle(fontSize: 20),
                  ),
                  title: Text(aisleLabel(id, widget.locale)),
                  trailing: const Icon(Icons.drag_handle),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, _order),
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── helpers ─────────

String? _roleOf(SessionState? session, String houseId) {
  if (session == null) return null;
  for (final house in session.houses) {
    if (house.id == houseId) return house.role;
  }
  return null;
}

Map<String, dynamic> _safeMap(String raw) {
  if (raw.isEmpty) return <String, dynamic>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return decoded.cast<String, dynamic>();
  } catch (_) {
    // A corrupt settings value must never break settings.
  }
  return <String, dynamic>{};
}

Map<String, int> _safeIntMap(String raw) {
  final map = _safeMap(raw);
  return {
    for (final entry in map.entries)
      if (entry.value is num) entry.key: (entry.value as num).toInt(),
  };
}

List<String> _safeStringList(String raw) {
  if (raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.whereType<String>().toList();
  } catch (_) {
    // Ignore malformed JSON.
  }
  return const [];
}

List<String> _normalizeOrder(String raw) {
  final parsed = _safeStringList(raw);
  final result = <String>[];
  for (final id in parsed) {
    if (kAisleIds.contains(id) && !result.contains(id)) result.add(id);
  }
  for (final id in kAisleIds) {
    if (!result.contains(id)) result.add(id);
  }
  return result;
}

String _majorText(int minor, int exp) {
  final value = fromMinor(minor, exp);
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(exp.clamp(0, 4).toInt());
}
