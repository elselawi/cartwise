import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/haptics.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';
import '../../widgets/brand_widgets.dart';

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({super.key, required this.houseId});
  final String houseId;

  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen> {
  List<String> _examples(AppLocalizations l10n) => [
    l10n.mealExample1,
    l10n.mealExample2,
    l10n.mealExample3,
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
    AppHaptics.tap();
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
    AppHaptics.tap();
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
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
                decoration: BoxDecoration(
                  gradient: AppGradients.limeHaze,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.66),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.kitchen_outlined,
                        size: 23,
                        color: AppColors.pine,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.cookFromFridge,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.fridgeBody,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SoftPill(
                      label: '${meals.length}',
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final meal in meals) _fridgeMealCard(meal, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fridgeMealCard(Map<String, dynamic> meal, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
    final minutes = (meal['timeMinutes'] as num?)?.toInt() ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(15, 13, 13, 12),
              decoration: const BoxDecoration(
                gradient: AppGradients.limeHaze,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text('🍲', style: TextStyle(fontSize: 23)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      meal['title']?.toString() ?? '',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SoftPill(
                        icon: Icons.schedule_rounded,
                        label: l10n.timeMinutes(minutes),
                        color: Colors.white.withValues(alpha: 0.62),
                        foreground: AppColors.forest,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        difficulty,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (have.isNotEmpty) ...[
                    Text(
                      l10n.ingredientsYouHave,
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        for (final name in have)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mint.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 11,
                                  color: AppColors.pine,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (missing.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.ingredientsMissing,
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 3),
                    for (final item in missing)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              aisleEmoji(
                                item['aisleId']?.toString() ?? 'other',
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                item['displayName']?.toString() ?? '',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            if (item['quantity'] != null)
                              Text(
                                '${item['quantity']} ${item['unit'] ?? ''}'
                                    .trim(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: _adding
                          ? null
                          : () {
                              AppHaptics.tap();
                              _addFridgeMissing(missing);
                            },
                      icon: const Icon(
                        Icons.add_shopping_cart_rounded,
                        size: 16,
                      ),
                      label: Text(l10n.addMissingToList),
                    ),
                  ],
                  if (steps.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (var i = 0; i < steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHigh,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                steps[i],
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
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
    final l10n = AppLocalizations.of(context);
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
          note: l10n.forItem(plan.title),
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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Eyebrow(l10n.meals), Text(l10n.meals)],
        ),
        toolbarHeight: 74,
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 32),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _mealHero(l10n),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  _errorCard(l10n),
                ],
                if (_plan != null) ...[
                  const SizedBox(height: 14),
                  _planCard(locale, l10n, _plan!, open, lists),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mealHero(AppLocalizations l10n) {
    final focused = _promptController.text.trim().isNotEmpty;
    return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: Container(
            decoration: const BoxDecoration(gradient: AppGradients.citrusPop),
            child: Stack(
              children: [
                PositionedDirectional(
                  top: -42,
                  end: -20,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 18,
                  end: 18,
                  child: Container(
                    width: 70,
                    height: 70,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.30),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.34),
                      ),
                      boxShadow: AppShadows.soft(Theme.of(context).brightness),
                    ),
                    child: const Icon(
                      Icons.restaurant_menu_rounded,
                      size: 35,
                      color: AppColors.forest,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        l10n.smartSuggestions,
                        color: AppColors.forest.withValues(alpha: 0.68),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        l10n.whatAreYouCooking,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(color: AppColors.forest, fontSize: 33),
                      ),
                      const SizedBox(height: 13),
                      Container(
                        padding: const EdgeInsets.fromLTRB(13, 3, 5, 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.restaurant_menu_rounded,
                              size: 18,
                              color: AppColors.forest,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: TextField(
                                controller: _promptController,
                                minLines: 1,
                                maxLines: 2,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.done,
                                style: Theme.of(context).textTheme.titleMedium,
                                decoration: InputDecoration(
                                  hintText: l10n.mealHint,
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  isDense: true,
                                ),
                                onChanged: (_) => setState(() {}),
                                onSubmitted: (_) => _planMeal(),
                              ),
                            ),
                            PressScale(
                              onTap: focused ? _planMeal : null,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: focused
                                      ? AppColors.forest
                                      : AppColors.forest.withValues(
                                          alpha: 0.25,
                                        ),
                                  shape: BoxShape.circle,
                                ),
                                child: _planning
                                    ? const Padding(
                                        padding: EdgeInsets.all(11),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.arrow_upward_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final example in _examples(l10n))
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: PressScale(
                                  onTap: () {
                                    _promptController.text = example;
                                    setState(() {});
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.38,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      example,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _servingsRow()),
                          const SizedBox(width: 8),
                          PressScale(
                            onTap: _fridgeLoading ? null : _planFridge,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.forest,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: AppShadows.soft(
                                  Theme.of(context).brightness,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_fridgeLoading)
                                    const SizedBox(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.lime,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.photo_camera_outlined,
                                      size: 16,
                                      color: AppColors.lime,
                                    ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _fridgeLoading
                                        ? l10n.loading
                                        : l10n.cookFromFridge,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 450.ms)
        .slideY(begin: 0.04, end: 0, curve: AppMotion.gentle);
  }

  Widget _servingsRow() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.servingsLabel,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 11,
              color: AppColors.forest.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(width: 2),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.fewerServings,
            onPressed: _servings == null
                ? null
                : () {
                    AppHaptics.select();
                    setState(() {
                      _servings = _servings! > 1 ? _servings! - 1 : null;
                    });
                  },
            icon: const Icon(Icons.remove_rounded, size: 16),
          ),
          Semantics(
            label:
                '${l10n.servingsLabel} ${_servings?.toString() ?? l10n.auto}',
            child: Text(
              _servings?.toString() ?? l10n.auto,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: AppColors.forest,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.moreServings,
            onPressed: _servings != null && _servings! >= 50
                ? null
                : () {
                    AppHaptics.select();
                    setState(() {
                      _servings = _servings == null ? 4 : _servings! + 1;
                    });
                  },
            icon: const Icon(Icons.add_rounded, size: 16),
          ),
        ],
      ),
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

    return BrandCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 15, 13, 13),
            decoration: const BoxDecoration(
              gradient: AppGradients.mintGlow,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadii.lg),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text('🍽️', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.ingredientsCount(ingredients.length)} · ${l10n.serves(num.tryParse(servings) ?? 0)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$selectedCount/${selectable.where((s) => s).length}',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < ingredients.length; i++)
            _ingredientTile(locale, l10n, ingredients[i], i, onList[i]),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(13, 12, 13, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lists.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.createListFirstIngredients,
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
                    _adding ? l10n.adding : l10n.addItemCount(selectedCount),
                  ),
                ),
              ],
            ),
          ),
        ],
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
    final quantity = quantityText(
      ingredient.quantity,
      ingredient.unit,
      locale: locale,
    );
    final aisle = aisleName(ingredient.aisleId, locale);
    final detail = quantity.isEmpty ? aisle : '$quantity · $aisle';
    final canSelect = !alreadyOnList;
    final selected = canSelect && _selected.contains(index);
    return CheckboxListTile(
      value: selected,
      onChanged: canSelect
          ? (checked) {
              AppHaptics.select();
              setState(() {
                if (checked == true) {
                  _selected.add(index);
                } else {
                  _selected.remove(index);
                }
              });
            }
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
