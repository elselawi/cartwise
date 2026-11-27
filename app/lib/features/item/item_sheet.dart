import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/generated/aisles.g.dart';
import '../../core/haptics.dart';
import '../../core/money.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/units.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';
import '../../widgets/brand_widgets.dart';

Future<void> showItemSheet(
  BuildContext context, {
  required String houseId,
  required String itemId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 680),
    builder: (context) => ItemSheet(houseId: houseId, itemId: itemId),
  );
}

class ItemSheet extends ConsumerStatefulWidget {
  const ItemSheet({super.key, required this.houseId, required this.itemId});
  final String houseId;
  final String itemId;

  @override
  ConsumerState<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<ItemSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _note = TextEditingController();
  bool _initialized = false;
  bool _busy = false;
  bool _altDismissed = false;
  int _historyIndex = 0;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  void _initialize(Item item, House house) {
    if (_initialized) return;
    _initialized = true;
    _name.text = item.name;
    _note.text = item.note ?? '';
    if (item.priceSource == 'user' && item.priceTypMinor != null) {
      _price.text = fromMinor(
        item.priceTypMinor!,
        house.currencyExp,
      ).toStringAsFixed(house.currencyExp);
    }
  }

  Future<void> _patch(Map<String, dynamic> fields) async {
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchLocalItem(
          houseId: widget.houseId,
          itemId: widget.itemId,
          fields: fields,
          hlc: engine.nextHlc(),
          userId: ref.read(sessionControllerProvider).value?.user?.id,
        );
    engine.schedulePush();
  }

  Future<void> _savePrice(House house) async {
    final minor = _price.text.trim().isEmpty
        ? null
        : parseMoneyToMinor(_price.text.trim(), house.currencyExp);
    if (_price.text.trim().isNotEmpty && minor == null) return;
    await _patch({'priceTypMinor': minor});
  }

  Future<void> _uploadPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _busy = true);
    try {
      final bytes = await file.readAsBytes();
      final key = await ref
          .read(apiClientProvider)
          .uploadPhoto(widget.houseId, widget.itemId, bytes, file.name);
      if (key.isNotEmpty) await _patch({'photoKey': key});
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _regeneratePhoto() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(apiClientProvider)
          .regeneratePhoto(widget.houseId, widget.itemId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).illustrative)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showSubstitutes(Item item) async {
    final l10n = AppLocalizations.of(context);
    final future = ref
        .read(apiClientProvider)
        .substitutes(widget.houseId, widget.itemId);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (context) => FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Text(errorMessage(snapshot.error!)),
            );
          }
          final data = snapshot.data ?? const {};
          final options = ((data['options'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList();
          if (options.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                data['reason'] == 'safety'
                    ? l10n.pharmacistNote
                    : l10n.notAvailable,
              ),
            );
          }
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.substitutes,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                for (final option in options)
                  ListTile(
                    leading: Text(aisleEmoji(item.aisleId)),
                    title: Text(option['displayName']?.toString() ?? ''),
                    subtitle: Text(option['reason']?.toString() ?? ''),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () async {
                        final db = ref.read(databaseProvider);
                        final engine = ref.read(syncEngineProvider);
                        await db.createLocalItem(
                          houseId: widget.houseId,
                          listId: item.listId,
                          rawText: option['displayName']?.toString() ?? '',
                          name: option['displayName']?.toString() ?? '',
                          createdBy:
                              ref
                                  .read(sessionControllerProvider)
                                  .value
                                  ?.user
                                  ?.id ??
                              '',
                          hlc: engine.nextHlc(),
                          aisleId: item.aisleId,
                        );
                        engine.schedulePush();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final itemAsync = ref.watch(itemProvider(widget.itemId));
    final house = ref.watch(houseProvider(widget.houseId)).value;
    final history =
        ref.watch(historyProvider(widget.houseId)).value ?? const [];
    final item = itemAsync.value;
    if (item == null || house == null) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    _initialize(item, house);
    final locale = house.language == 'ar' ? 'ar' : 'en';
    final image = imageUrlFor(
      house,
      item.photoKey,
      ref.read(apiClientProvider).baseUrl,
    );
    final alt = item.altJson == null
        ? null
        : (jsonDecode(item.altJson!) as Map).cast<String, dynamic>();
    final itemHistory = history
        .where((h) => h.canonicalKey == item.canonicalKey)
        .toList();
    final sourceLabel = switch (item.priceSource) {
      'user' => l10n.you,
      'history' => l10n.yourReceipts,
      'ai' => l10n.estimate,
      _ => '',
    };
    final basis = item.priceBasisValue == null
        ? null
        : quantityText(
            item.priceBasisValue,
            item.priceBasisUnit,
            locale: locale,
          );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.93,
      minChildSize: 0.62,
      maxChildSize: 0.98,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom + 30,
        ),
        children: [
          _hero(item, house, image, l10n, locale),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _photoActions(item, l10n),
                const SizedBox(height: 14),
                TextField(
                  controller: _name,
                  style: Theme.of(context).textTheme.titleLarge,
                  decoration: InputDecoration(
                    labelText: l10n.itemName,
                    prefixIcon: const Icon(Icons.edit_outlined, size: 19),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      AppHaptics.success();
                      _patch({'name': value.trim()});
                    }
                  },
                ),
                const SizedBox(height: 12),
                _quantityCard(item, house, l10n),
                const SizedBox(height: 12),
                _priceCard(item, house, l10n, basis, sourceLabel),
                const SizedBox(height: 20),
                SectionHeading(
                  title: l10n.aisle,
                  padding: EdgeInsets.zero,
                  trailing: SparkleBadge(
                    label: item.aisleSource == 'user' ? l10n.you : l10n.ai,
                  ),
                ),
                const SizedBox(height: 10),
                _aislePicker(item, locale),
                if (item.aisleSource == 'jev' || item.aisleSource == 'llm')
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      item.aisleConf == null
                          ? l10n.ai
                          : '${l10n.ai} · ${(item.aisleConf! * 100).round()}%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 20),
                SectionHeading(
                  title: l10n.importance,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 10),
                _importancePicker(item, l10n),
                if (item.importanceSource == 'rule')
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.raisedByUsage,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                _historyCard(itemHistory, house, l10n, locale),
                if (item.dietConflict)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiaryContainer
                            .withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 18),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              l10n.mayConflictDiet,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (alt != null && !_altDismissed) ...[
                  const SizedBox(height: 12),
                  _alternativeCard(alt, item, l10n),
                ],
                const SizedBox(height: 14),
                TextField(
                  controller: _note,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.note,
                    prefixIcon: const Icon(
                      Icons.sticky_note_2_outlined,
                      size: 19,
                    ),
                  ),
                  onSubmitted: (value) => _patch({
                    'note': value.trim().isEmpty ? null : value.trim(),
                  }),
                ),
                const SizedBox(height: 18),
                if (item.status == 'open')
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB26A00),
                      side: const BorderSide(color: Color(0x55B26A00)),
                    ),
                    onPressed: () async {
                      AppHaptics.tap();
                      await _patch({'status': 'not_found'});
                      await _showSubstitutes(item);
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.search_off_rounded),
                    label: Text(l10n.findSubstitute),
                  ),
                const SizedBox(height: 8),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () async {
                    AppHaptics.warning();
                    final engine = ref.read(syncEngineProvider);
                    final db = ref.read(databaseProvider);
                    await db.deleteLocalItem(
                      houseId: widget.houseId,
                      itemId: widget.itemId,
                      hlc: engine.nextHlc(),
                    );
                    engine.schedulePush();
                    if (!context.mounted) return;
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(context);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l10n.delete),
                        action: SnackBarAction(
                          label: l10n.undo,
                          onPressed: () => db.restoreLocalItem(
                            houseId: widget.houseId,
                            itemId: widget.itemId,
                            hlc: engine.nextHlc(),
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.delete),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(
    Item item,
    House house,
    String? image,
    AppLocalizations l10n,
    String locale,
  ) {
    final tint = aisleTint(item.aisleId);
    return SizedBox(
      height: 250,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image != null && image.isNotEmpty)
            Image.network(image, fit: BoxFit.cover)
          else
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    tint.withValues(alpha: 0.38),
                    tint.withValues(alpha: 0.13),
                  ],
                ),
              ),
              child: Center(
                child: Text(
                  aisleEmoji(item.aisleId),
                  style: const TextStyle(fontSize: 104),
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.74),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
          ),
          PositionedDirectional(
            top: 10,
            end: 10,
            child: IconButton.filledTonal(
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.28),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          PositionedDirectional(
            top: 16,
            start: 16,
            child: Row(
              children: [
                if (item.photoSource == 'catalog') const SparkleBadge(),
                if (item.photoSource == 'catalog') const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.illustrative,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 18,
            end: 18,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        aisleEmoji(item.aisleId),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        aisleName(item.aisleId, locale),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 32,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.32),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    ImportanceDots(level: item.importanceLevel),
                    const SizedBox(width: 9),
                    if (item.quantity != null)
                      Text(
                        quantityText(
                          item.quantity,
                          item.unit,
                          locale: localeFor(house),
                        ),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoActions(Item item, AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _uploadPhoto,
            icon: const Icon(Icons.photo_camera_outlined, size: 18),
            label: Text(l10n.replace),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _busy || item.canonicalKey == null
                ? null
                : _regeneratePhoto,
            icon: const Icon(Icons.auto_awesome, size: 17),
            label: Text(l10n.illustrative),
          ),
        ),
      ],
    );
  }

  Widget _quantityCard(Item item, House house, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final qty = item.quantity ?? 1;
    return BrandCard(
      padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.quantity,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                quantityText(item.quantity, item.unit).isEmpty
                    ? '1'
                    : quantityText(
                        item.quantity,
                        item.unit,
                        locale: localeFor(house),
                      ),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const Spacer(),
          _stepButton(
            icon: Icons.remove_rounded,
            onTap: qty > 0.25
                ? () {
                    AppHaptics.select();
                    _patch({'quantity': qty - 1});
                  }
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              qty == qty.roundToDouble()
                  ? qty.toInt().toString()
                  : qty.toStringAsFixed(1),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          _stepButton(
            icon: Icons.add_rounded,
            onTap: () {
              AppHaptics.select();
              _patch({'quantity': qty + 1});
            },
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: Unit.tryParse(item.unit)?.id,
                borderRadius: BorderRadius.circular(16),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.noUnit)),
                  for (final unit in Unit.values)
                    DropdownMenuItem(
                      value: unit.id,
                      child: Text(
                        unitLabel(
                          unit,
                          locale: Localizations.localeOf(context).languageCode,
                        ),
                      ),
                    ),
                ],
                onChanged: (value) {
                  AppHaptics.select();
                  _patch({'unit': value});
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepButton({required IconData icon, VoidCallback? onTap}) {
    return PressScale(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 19,
          color: onTap == null
              ? Theme.of(context).colorScheme.outline
              : Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _aislePicker(Item item, String locale) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 176,
        childAspectRatio: 2.9,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: kAisles.length,
      itemBuilder: (context, index) {
        final aisle = kAisles[index];
        final selected = aisle.id == item.aisleId;
        final tint = aisleTint(aisle.id);
        return PressScale(
          onTap: () {
            AppHaptics.select();
            _patch({'aisleId': aisle.id});
          },
          child: AnimatedContainer(
            duration: AppMotion.fast,
            decoration: BoxDecoration(
              color: selected
                  ? tint.withValues(alpha: 0.22)
                  : scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: selected
                    ? tint
                    : scheme.outlineVariant.withValues(alpha: 0.55),
                width: selected ? 1.4 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              children: [
                Text(aisle.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    aisle.label(locale),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, size: 15, color: tint),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _importancePicker(Item item, AppLocalizations l10n) {
    final selected = item.importanceLevel ?? 'should';
    final entries = [
      ('nice', l10n.nice, Icons.spa_outlined, const Color(0xFF7C9E8A)),
      ('should', l10n.should, Icons.arrow_upward_rounded, AppColors.pine),
      ('must', l10n.must, Icons.local_fire_department_rounded, AppColors.coral),
    ];
    return Row(
      children: [
        for (final (level, label, icon, color) in entries) ...[
          Expanded(
            child: PressScale(
              onTap: () {
                AppHaptics.select();
                _patch({'importanceLevel': level});
              },
              child: AnimatedContainer(
                duration: AppMotion.fast,
                padding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 8,
                ),
                decoration: BoxDecoration(
                  color: selected == level
                      ? color.withValues(alpha: 0.13)
                      : Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: selected == level
                        ? color
                        : Theme.of(context).colorScheme.outlineVariant
                              .withValues(alpha: 0.55),
                    width: selected == level ? 1.4 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(height: 5),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected == level
                            ? color
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (level != 'must') const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _priceCard(
    Item item,
    House house,
    AppLocalizations l10n,
    String? basis,
    String sourceLabel,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isUser = item.priceSource == 'user';
    return BrandCard(
      gradient: isUser
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primaryContainer.withValues(alpha: 0.55),
                scheme.surfaceContainerLow,
              ],
            )
          : null,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, size: 17, color: scheme.primary),
              const SizedBox(width: 6),
              Text(l10n.price, style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              if (sourceLabel.isNotEmpty)
                SoftPill(
                  label: sourceLabel,
                  color: isUser ? scheme.primary : scheme.surfaceContainerHigh,
                  foreground: isUser
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.priceTypMinor == null
                    ? '—'
                    : moneyText(
                        house,
                        item.priceTypMinor,
                        approximate: item.isEstimate,
                      ),
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (basis != null)
                Padding(
                  padding: const EdgeInsets.only(left: 5, bottom: 4),
                  child: Text(
                    '${l10n.per} $basis',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              const Spacer(),
              if (item.priceLowMinor != null && item.priceHighMinor != null)
                Text(
                  rangeText(house, item.priceLowMinor, item.priceHighMinor),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                  decoration: InputDecoration(
                    labelText: l10n.yourPrice,
                    prefixText: currencySymbol(house),
                    isDense: true,
                  ),
                  onSubmitted: (_) {
                    AppHaptics.success();
                    _savePrice(house);
                  },
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: () {
                  AppHaptics.success();
                  _savePrice(house);
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _historyCard(
    List<HistoryEntry> history,
    House house,
    AppLocalizations l10n,
    String locale,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final priced = [
      for (final entry in history)
        if (entry.pricePaidMinor != null) entry,
    ];
    if (priced.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 19,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  l10n.noPriceHistory,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final maxPrice = priced.fold<int>(
      1,
      (max, e) => e.pricePaidMinor! > max ? e.pricePaidMinor! : max,
    );
    final selected = (_historyIndex >= 0 && _historyIndex < priced.length)
        ? priced[_historyIndex]
        : priced.first;
    final sliderValue = ((priced.length - 1 - _historyIndex).toDouble()).clamp(
      0.0,
      (priced.length - 1).toDouble(),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: BrandCard(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.surfaceContainerLow,
            scheme.secondaryContainer.withValues(alpha: 0.28),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline_rounded, size: 17, color: scheme.secondary),
                const SizedBox(width: 6),
                Text(
                  l10n.priceHistory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                SoftPill(label: l10n.boughtTimes(priced.length)),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              l10n.priceHistoryBody,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  moneyText(house, selected.pricePaidMinor),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    relativeDay(selected.boughtAt, locale: locale),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 46,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < priced.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: AnimatedContainer(
                          duration: AppMotion.base,
                          height:
                              14 + (priced[i].pricePaidMinor! / maxPrice) * 30,
                          decoration: BoxDecoration(
                            color: i == _historyIndex
                                ? scheme.primary
                                : scheme.primary.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Slider(
              value: sliderValue,
              min: 0,
              max: (priced.length - 1).toDouble(),
              divisions: priced.length > 1 ? priced.length - 1 : null,
              onChanged: priced.length < 2
                  ? null
                  : (value) {
                      AppHaptics.select();
                      setState(() {
                        _historyIndex = priced.length - 1 - value.round();
                      });
                    },
            ),
            Row(
              children: [
                Text(
                  relativeDay(priced.last.boughtAt, locale: locale),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const Spacer(),
                Text(
                  l10n.latestPurchase,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _alternativeCard(
    Map<String, dynamic> alt,
    Item item,
    AppLocalizations l10n,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return BrandCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          scheme.secondaryContainer.withValues(alpha: 0.58),
          scheme.surfaceContainerLow,
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Text('💡', style: TextStyle(fontSize: 19)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.tryAlternative(alt['name']?.toString() ?? ''),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: '👍',
            onPressed: () async {
              AppHaptics.success();
              await ref
                  .read(apiClientProvider)
                  .altFeedback(
                    widget.houseId,
                    item.canonicalKey ?? '',
                    up: true,
                  );
              setState(() => _altDismissed = true);
            },
            icon: const Text('👍'),
          ),
          IconButton(
            tooltip: '👎',
            onPressed: () async {
              AppHaptics.tap();
              await ref
                  .read(apiClientProvider)
                  .altFeedback(
                    widget.houseId,
                    item.canonicalKey ?? '',
                    up: false,
                  );
              setState(() => _altDismissed = true);
            },
            icon: const Text('👎'),
          ),
        ],
      ),
    );
  }
}
