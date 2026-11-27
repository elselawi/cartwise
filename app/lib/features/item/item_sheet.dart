import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/models.dart';
import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/generated/aisles.g.dart';
import '../../core/money.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../core/units.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';

Future<void> showItemSheet(
  BuildContext context, {
  required String houseId,
  required String itemId,
}) {
  return showModalBottomSheet<void>(
    context: context,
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
        : '${item.priceBasisValue} ${item.priceBasisUnit ?? ''}';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.96,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        children: [
          Row(
            children: [
              AisleAvatar(aisleId: item.aisleId, size: 72, photoUrl: image),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (item.photoSource == 'catalog')
                      Text(
                        l10n.illustrative,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    Row(
                      children: [
                        ImportanceDots(level: item.importanceLevel),
                        const SizedBox(width: 8),
                        if (item.enrichState == 'failed')
                          TextButton.icon(
                            onPressed: () => ref
                                .read(apiClientProvider)
                                .reenrich(widget.houseId, widget.itemId),
                            icon: const Icon(Icons.refresh, size: 16),
                            label: Text(l10n.retryAi),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.done,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _uploadPhoto,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: Text(l10n.replace),
              ),
              OutlinedButton.icon(
                onPressed: _busy || item.canonicalKey == null
                    ? null
                    : _regeneratePhoto,
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(l10n.illustrative),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.itemName),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) _patch({'name': value.trim()});
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: (item.quantity ?? 1) > 0.25
                    ? () => _patch({'quantity': (item.quantity ?? 1) - 1})
                    : null,
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 8),
              Text(
                quantityText(item.quantity, item.unit).isEmpty
                    ? '1'
                    : quantityText(item.quantity, item.unit),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () => _patch({'quantity': (item.quantity ?? 1) + 1}),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 12),
              DropdownButton<String?>(
                value: Unit.tryParse(item.unit)?.id,
                hint: Text(l10n.quantity),
                items: [
                  const DropdownMenuItem(value: null, child: Text('—')),
                  for (final unit in Unit.values)
                    DropdownMenuItem(
                      value: unit.id,
                      child: Text(unitLabel(unit)),
                    ),
                ],
                onChanged: (value) => _patch({'unit': value}),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.aisle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              childAspectRatio: 2.6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: kAisles.length,
            itemBuilder: (context, index) {
              final aisle = kAisles[index];
              final selected = aisle.id == item.aisleId;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _patch({'aisleId': aisle.id}),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: selected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: selected
                        ? Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 1.5,
                          )
                        : null,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Text(aisle.emoji),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          aisle.label(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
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
          const SizedBox(height: 16),
          Text(l10n.importance, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'nice', label: Text(l10n.nice)),
              ButtonSegment(value: 'should', label: Text(l10n.should)),
              ButtonSegment(value: 'must', label: Text(l10n.must)),
            ],
            selected: {item.importanceLevel ?? 'should'},
            onSelectionChanged: (value) =>
                _patch({'importanceLevel': value.first}),
          ),
          if (item.importanceSource == 'rule')
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'raised by your usage',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          Text(l10n.price, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.yourPrice,
                    prefixText: currencySymbol(house),
                    helperText: [
                      if (basis != null) '${l10n.per} $basis',
                      if (item.priceLowMinor != null &&
                          item.priceHighMinor != null)
                        rangeText(
                          house,
                          item.priceLowMinor,
                          item.priceHighMinor,
                        ),
                    ].join(' · '),
                  ),
                  onSubmitted: (_) => _savePrice(house),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: () => _savePrice(house),
                child: Text(l10n.save),
              ),
            ],
          ),
          if (sourceLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Text(
                    '${item.isEstimate ? '≈' : ''} ${moneyText(house, item.priceTypMinor)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(sourceLabel),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          if (item.dietConflict)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).mayConflictDiet,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          if (alt != null && !_altDismissed) ...[
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.savings_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.tryAlternative(alt['name']?.toString() ?? ''),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    IconButton(
                      tooltip: '👍',
                      onPressed: () async {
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
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.note),
            onSubmitted: (value) =>
                _patch({'note': value.trim().isEmpty ? null : value.trim()}),
          ),
          if (itemHistory.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l10n.history, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${l10n.boughtTimes(itemHistory.length)} · ${relativeDay(itemHistory.first.boughtAt, locale: locale)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: 20),
          if (item.status == 'open')
            OutlinedButton.icon(
              onPressed: () async {
                await _patch({'status': 'not_found'});
                await _showSubstitutes(item);
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.search_off),
              label: Text(l10n.findSubstitute),
            ),
          const SizedBox(height: 8),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () async {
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
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}
