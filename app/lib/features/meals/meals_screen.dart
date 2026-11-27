import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen> {
  static const _examples = [
    'lasagna for 6',
    "kid's birthday snacks for 15",
    'chicken soup',
  ];

  final _promptController = TextEditingController();
  int? _servings;
  bool _planning = false;
  bool _fridgeLoading = false;
  bool _adding = false;
  MealPlan? _plan;
  Set<int> _selected = {};
  Object? _error;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  bool get _isOwner {
    final session = ref.read(sessionControllerProvider).value;
    return session?.houses.any(
          (h) => h.id == widget.houseId && h.role == 'owner',
        ) ??
        false;
  }

  Future<void> _planMeal() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty || _planning) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _planning = true;
      _error = null;
    });
    try {
      final plan = await ref
          .read(apiClientProvider)
          .planMeal(widget.houseId, prompt: prompt, servings: _servings);
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _selected = {
          for (var i = 0; i < plan.ingredients.length; i++)
            if (!plan.ingredients[i].pantryStaple) i,
        };
        _planning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _planning = false;
      });
    }
  }

  Future<void> _planFridge() async {
    final l10n = AppLocalizations.of(context);
    final picked = await ImagePicker().pickMultiImage(
      maxWidth: 1600,
      imageQuality: 75,
    );
    if (picked.isEmpty || !mounted) return;
    final files = picked.take(3).toList();
    setState(() {
      _fridgeLoading = true;
      _error = null;
    });
    try {
      final images = <Uint8List>[];
      for (final file in files) {
        images.add(await file.readAsBytes());
      }
      final data = await ref
          .read(apiClientProvider)
          .fridgeMeals(widget.houseId, images, servings: _servings);
      if (!mounted) return;
      setState(() => _fridgeLoading = false);
      await _showFridgeMeals(data);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _fridgeLoading = false;
      });
      if (e is! ApiException) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.error}: ${errorMessage(e)}')),
        );
      }
    }
  }

  Future<void> _showFridgeMeals(Map<String, dynamic> data) async {
    final l10n = AppLocalizations.of(context);
    final meals = ((data['meals'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (meals.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Text(
                l10n.cookFromFridge,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.fridgeBody,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              for (final meal in meals) _fridgeMealCard(meal, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fridgeMealCard(Map<String, dynamic> meal, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final have = ((meal['ingredientsHave'] as List?) ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final missing = ((meal['ingredientsMissing'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final steps = ((meal['steps'] as List?) ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final difficulty = switch (meal['difficulty']?.toString()) {
      'easy' => l10n.easy,
      'hard' => l10n.hard,
      _ => l10n.medium,
    };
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
                    meal['title']?.toString() ?? '',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    l10n.timeMinutes((meal['timeMinutes'] as num?)?.toInt() ?? 0),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.difficulty}: $difficulty',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (have.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.ingredientsYouHave, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [for (final name in have) Chip(label: Text(name))],
              ),
            ],
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.ingredientsMissing, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              for (final item in missing)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Text(aisleEmoji(item['aisleId']?.toString() ?? 'other')),
                  title: Text(item['displayName']?.toString() ?? ''),
                  subtitle: item['quantity'] != null
                      ? Text('${item['quantity']} ${item['unit'] ?? ''}'.trim())
                      : null,
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: _adding ? null : () => _addFridgeMissing(missing),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(l10n.addMissingToList),
                ),
              ),
            ],
            if (steps.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final step in steps)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $step'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _addFridgeMissing(List<Map<String, dynamic>> missing) async {
    final lists = ref.read(listsProvider(widget.houseId)).value ?? const [];
    if (lists.isEmpty) return;
    final session = ref.read(sessionControllerProvider).value;
    final db = ref.read(databaseProvider);
    final engine = ref.read(syncEngineProvider);
    setState(() => _adding = true);
    try {
      for (final item in missing) {
        final name = item['displayName']?.toString().trim() ?? '';
        if (name.isEmpty) continue;
        await db.createLocalItem(
          houseId: widget.houseId,
          listId: lists.first.id,
          rawText: name,
          name: name,
          createdBy: session?.user?.id ?? '',
          hlc: engine.nextHlc(),
          aisleId: item['aisleId']?.toString() ?? 'other',
          quantity: (item['quantity'] as num?)?.toDouble(),
          unit: item['unit']?.toString(),
        );
      }
      engine.schedulePush();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  String _normalize(String value) => value.trim().toLowerCase();

  bool _isOnList(List<Item> open, MealIngredient ingredient) {
    final names = {
      _normalize(ingredient.displayName),
      _normalize(ingredient.nameEn),
    }..removeWhere((name) => name.isEmpty);
    if (names.isEmpty) return false;
    for (final item in open) {
      if (names.contains(_normalize(item.name))) return true;
      final nameEn = item.nameEn;
      if (nameEn != null && names.contains(_normalize(nameEn))) return true;
    }
    return false;
  }

  Future<void> _addSelected(MealPlan plan) async {
    if (_adding) return;
    final lists = ref.read(listsProvider(widget.houseId)).value ?? const [];
    if (lists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).createListFirst)),
      );
      return;
    }
    final targetList = lists.first;
    final selected = _selected.toList()..sort();
    if (selected.isEmpty) return;
    final session = ref.read(sessionControllerProvider).value;
    final db = ref.read(databaseProvider);
    final engine = ref.read(syncEngineProvider);
    setState(() => _adding = true);
    var added = 0;
    try {
      for (final index in selected) {
        final ingredient = plan.ingredients[index];
        if (ingredient.displayName.trim().isEmpty) continue;
        await db.createLocalItem(
          houseId: widget.houseId,
          listId: targetList.id,
          rawText: ingredient.displayName,
          name: ingredient.displayName,
          createdBy: session?.user?.id ?? '',
          hlc: engine.nextHlc(),
          aisleId: ingredient.aisleId,
          quantity: ingredient.quantity,
          unit: ingredient.unit,
          note: 'for ${plan.title}',
        );
        added++;
      }
      engine.schedulePush();
    } catch (e) {
      if (!mounted) return;
      setState(() => _adding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context).error}: ${errorMessage(e)}',
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _adding = false;
      _selected = {};
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).addedCountTo(added, targetList.name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final house = ref.watch(houseProvider(widget.houseId)).value;
    final lists = ref.watch(listsProvider(widget.houseId)).value ?? const [];
    final listId = lists.isEmpty ? '' : lists.first.id;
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
    if (house == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final locale = localeFor(house);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.meals)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                TextField(
                  controller: _promptController,
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: l10n.whatAreYouCooking,
                    prefixIcon: const Icon(Icons.restaurant_menu),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _planMeal(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final example in _examples)
                      ActionChip(
                        label: Text(example),
                        onPressed: () {
                          _promptController.text = example;
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _servingsRow(),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        _planning || _promptController.text.trim().isEmpty
                        ? null
                        : _planMeal,
                    icon: _planning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(_planning ? l10n.loading : l10n.planMeal),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _fridgeLoading ? null : _planFridge,
                    icon: _fridgeLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_camera_outlined),
                    label: Text(l10n.cookFromFridge),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  _errorCard(l10n),
                ],
                if (_plan != null) ...[
                  const SizedBox(height: 16),
                  _planCard(locale, l10n, _plan!, open, lists),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _servingsRow() {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          l10n.servingsLabel,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        IconButton(
          tooltip: l10n.fewerServings,
          onPressed: _servings == null
              ? null
              : () => setState(() {
                  _servings = _servings! > 1 ? _servings! - 1 : null;
                }),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Semantics(
          label: '${l10n.servingsLabel} ${_servings?.toString() ?? l10n.auto}',
          child: Text(
            _servings?.toString() ?? l10n.auto,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        IconButton(
          tooltip: l10n.moreServings,
          onPressed: _servings != null && _servings! >= 50
              ? null
              : () => setState(() {
                  _servings = _servings == null ? 4 : _servings! + 1;
                }),
          icon: const Icon(Icons.add_circle_outline),
        ),
        if (_servings == null)
          Text(
            l10n.scaledByAi,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }

  Widget _errorCard(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final error = _error;
    var title = l10n.error;
    var message = errorMessage(error!);
    Widget? action;
    if (error is ApiException) {
      if (error.code == 'ai_unavailable') {
        title = l10n.aiNotAvailable;
        final reason = error.details?['reason'];
        if (reason == 'paused_budget') {
          message = l10n.aiPausedBudget;
        } else if (reason == 'key_error') {
          message = _isOwner
              ? l10n.aiKeyRejectedOwner
              : l10n.aiKeyRejectedMember;
        } else {
          message = _isOwner
              ? l10n.aiKeyMissingMealOwner
              : l10n.aiKeyMissingMember;
        }
        if (_isOwner) {
          action = FilledButton.tonal(
            onPressed: () => context.go('/house/${widget.houseId}/settings/ai'),
            child: Text(l10n.aiSettings),
          );
        }
      } else if (error.isOffline) {
        title = l10n.mealPlanningOffline;
        message = l10n.offlineAddStillWorks;
        action = TextButton(onPressed: _planMeal, child: Text(l10n.retry));
      } else if (error.code == 'rate_limited') {
        title = l10n.dailyLimitReached;
        message = l10n.dailyLimitBody;
      } else {
        action = TextButton(onPressed: _planMeal, child: Text(l10n.retry));
      }
    } else {
      action = TextButton(onPressed: _planMeal, child: Text(l10n.retry));
    }
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                size: 20,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: TextStyle(color: scheme.onErrorContainer, fontSize: 13),
          ),
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: action,
              ),
            ),
        ],
      ),
    );
  }

  Widget _planCard(
    String locale,
    AppLocalizations l10n,
    MealPlan plan,
    List<Item> open,
    List<ListEntry> lists,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final ingredients = plan.ingredients;
    final onList = [
      for (final ingredient in ingredients) _isOnList(open, ingredient),
    ];
    final selectable = [
      for (var i = 0; i < ingredients.length; i++) !onList[i],
    ];
    final selectedCount = _selected
        .where((i) => i < selectable.length && selectable[i])
        .length;
    final servings = plan.servings == plan.servings.roundToDouble()
        ? plan.servings.toInt().toString()
        : plan.servings.toStringAsFixed(1);

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      plan.title,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      locale == 'ar' ? 'يكفي $servings' : 'Serves $servings',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 8),
              child: Text(
                '${ingredients.length} ingredients',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ),
            const Divider(height: 1),
            for (var i = 0; i < ingredients.length; i++)
              _ingredientTile(locale, l10n, ingredients[i], i, onList[i]),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (lists.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Create a list first to add ingredients.',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: selectedCount == 0 || _adding || lists.isEmpty
                        ? null
                        : () => _addSelected(plan),
                    icon: _adding
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.playlist_add),
                    label: Text(
                      _adding ? 'Adding…' : l10n.addItems(selectedCount),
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

  Widget _ingredientTile(
    String locale,
    AppLocalizations l10n,
    MealIngredient ingredient,
    int index,
    bool alreadyOnList,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final quantity = quantityText(ingredient.quantity, ingredient.unit);
    final aisle = aisleName(ingredient.aisleId, locale);
    final detail = quantity.isEmpty ? aisle : '$quantity · $aisle';
    final canSelect = !alreadyOnList;
    final selected = canSelect && _selected.contains(index);
    return CheckboxListTile(
      value: selected,
      onChanged: canSelect
          ? (checked) => setState(() {
              if (checked == true) {
                _selected.add(index);
              } else {
                _selected.remove(index);
              }
            })
          : null,
      controlAffinity: ListTileControlAffinity.leading,
      secondary: AisleAvatar(aisleId: ingredient.aisleId, size: 40),
      title: Text(
        ingredient.displayName,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: alreadyOnList ? TextDecoration.lineThrough : null,
          color: alreadyOnList ? scheme.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(
        alreadyOnList ? '${l10n.alreadyOnYourList} · $detail' : detail,
        style: TextStyle(
          fontSize: 12,
          color: alreadyOnList ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
