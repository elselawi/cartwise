import 'dart:convert';

import '../../core/db/database.dart';
import '../../core/generated/aisles.g.dart';
import '../../core/pricing.dart';

/// Sentinel used by the shopping UI for the "All" chip.
const String kAllSections = '__all__';

const int _dayMs = 86400000;

/// Aisle ids for the store, always covering every known aisle exactly once.
List<String> sectionOrderFor(Store? store) {
  final order = <String>[];
  if (store != null) {
    try {
      final raw = jsonDecode(store.sectionOrderJson);
      if (raw is List) {
        for (final value in raw) {
          if (value is String &&
              kAisleIds.contains(value) &&
              !order.contains(value)) {
            order.add(value);
          }
        }
      }
    } catch (_) {
      // A malformed local order falls back to the default aisle loop.
    }
  }
  for (final aisle in kAisleIds) {
    if (!order.contains(aisle)) order.add(aisle);
  }
  return order;
}

class ShopSection {
  const ShopSection({required this.aisleId, required this.items});

  final String aisleId;
  final List<Item> items;

  int get remaining => items.where((item) => item.status == 'open').length;

  bool get finished => remaining == 0;

  int get checked => items.where((item) => item.status == 'checked').length;
}

/// Groups items by aisle in store order; finished sections move to the end.
List<ShopSection> buildSections(List<Item> items, List<String> order) {
  final grouped = <String, List<Item>>{};
  for (final item in items) {
    grouped.putIfAbsent(item.aisleId, () => <Item>[]).add(item);
  }

  final sections = <ShopSection>[];
  void addSection(String aisleId, List<Item> list) {
    final sorted = [...list]
      ..sort((a, b) {
        final checkedRank =
            (a.status == 'open' ? 0 : 1) - (b.status == 'open' ? 0 : 1);
        if (checkedRank != 0) return checkedRank;
        return a.createdAt.compareTo(b.createdAt);
      });
    sections.add(ShopSection(aisleId: aisleId, items: sorted));
  }

  for (final aisle in order) {
    final list = grouped.remove(aisle);
    if (list != null && list.isNotEmpty) addSection(aisle, list);
  }
  for (final entry in grouped.entries) {
    addSection(entry.key, entry.value);
  }

  final open = sections.where((section) => !section.finished).toList();
  final done = sections.where((section) => section.finished).toList();
  return [...open, ...done];
}

/// The trip view is the list's open items plus everything already touched by
/// this trip (checked or missing). Later entries win so trip state is kept.
List<Item> mergeTripItems(List<Item> open, List<Item> tripItems) {
  final byId = <String, Item>{};
  for (final item in open) {
    byId[item.id] = item;
  }
  for (final item in tripItems) {
    byId[item.id] = item;
  }
  return byId.values.toList();
}

int lineActualMinor(Item item) => item.pricePaidMinor ?? item.lineTypMinor ?? 0;

class FitPlan {
  const FitPlan({
    required this.deferred,
    required this.deferredTotalMinor,
    required this.projectedMinor,
    required this.budgetMinor,
    required this.overByMinor,
  });

  final List<Item> deferred;
  final int deferredTotalMinor;

  /// Projection left after deferring [deferred] has been removed.
  final int projectedMinor;
  final int budgetMinor;

  /// Positive when even the essentials do not fit the budget.
  final int overByMinor;

  bool get fits => overByMinor <= 0;
  bool get isEmpty => deferred.isEmpty;
}

int importanceWeight(Item item) => switch (item.importanceLevel) {
  'must' => 3,
  'should' => 2,
  'nice' => 1,
  _ => 1,
};

/// Deterministic "fit to budget" plan (plan.md §9.4.7): defer the open,
/// non-must items with the highest line / importance weight until the
/// projection fits, or only must-buys remain.
FitPlan planFitToBudget({
  required List<Item> items,
  required int budgetMinor,
  Set<String> alreadyDeferred = const {},
}) {
  final active = items
      .where(
        (item) =>
            item.status != 'not_found' && !alreadyDeferred.contains(item.id),
      )
      .toList();
  var projected = active.fold<int>(
    0,
    (sum, item) => sum + lineActualMinor(item),
  );
  final candidates = active
      .where(
        (item) =>
            item.status == 'open' &&
            item.importanceLevel != 'must' &&
            item.pricePaidMinor == null &&
            (item.lineTypMinor ?? 0) > 0,
      )
      .toList();

  final deferred = <Item>[];
  var deferredTotal = 0;
  while (projected > budgetMinor && candidates.isNotEmpty) {
    var best = candidates.first;
    var bestRatio = _deferRatio(best);
    for (final candidate in candidates.skip(1)) {
      final ratio = _deferRatio(candidate);
      if (ratio > bestRatio ||
          (ratio == bestRatio &&
              (candidate.lineTypMinor ?? 0) > (best.lineTypMinor ?? 0))) {
        best = candidate;
        bestRatio = ratio;
      }
    }
    candidates.remove(best);
    deferred.add(best);
    final line = best.lineTypMinor ?? 0;
    projected -= line;
    deferredTotal += line;
  }

  return FitPlan(
    deferred: deferred,
    deferredTotalMinor: deferredTotal,
    projectedMinor: projected,
    budgetMinor: budgetMinor,
    overByMinor: projected > budgetMinor ? projected - budgetMinor : 0,
  );
}

double _deferRatio(Item item) =>
    (item.lineTypMinor ?? 0) / importanceWeight(item);

class BoughtTogetherSuggestion {
  const BoughtTogetherSuggestion({
    required this.name,
    required this.aisleId,
    required this.canonicalKey,
    required this.confidence,
  });

  final String name;
  final String aisleId;
  final String canonicalKey;
  final double confidence;
}

class _PairMeta {
  const _PairMeta({
    required this.name,
    required this.aisleId,
    required this.canonicalKey,
  });

  final String name;
  final String aisleId;
  final String canonicalKey;
}

/// Local-only "while you're here" nudge (plan.md §9.4.10 / F17): an item that
/// co-occurs in at least three house baskets with something on this trip,
/// P(B|A) >= 0.6, not already on the trip and belonging to [aisleId].
BoughtTogetherSuggestion? findBoughtTogetherSuggestion({
  required List<Item> tripItems,
  required List<HistoryEntry> history,
  required String aisleId,
  Set<String> dismissedAisles = const {},
}) {
  if (dismissedAisles.contains(aisleId)) return null;
  if (tripItems.isEmpty || history.isEmpty) return null;

  final currentKeys = <String>{};
  for (final item in tripItems) {
    for (final key in _itemKeys(
      canonicalKey: item.canonicalKey,
      name: item.name,
      nameEn: item.nameEn,
    )) {
      currentKeys.add(key);
    }
  }
  if (currentKeys.isEmpty) return null;

  final baskets = <String, Set<String>>{};
  final meta = <String, _PairMeta>{};
  for (final entry in history) {
    final nameKey = entry.name.toLowerCase().trim();
    if (nameKey.isEmpty || entry.canonicalKey.isEmpty) continue;
    final basketKey = entry.tripId ?? 'd${entry.boughtAt ~/ _dayMs}';
    final basket = baskets.putIfAbsent(basketKey, () => <String>{});
    basket
      ..add(entry.canonicalKey)
      ..add(nameKey);
    meta.putIfAbsent(
      entry.canonicalKey,
      () => _PairMeta(
        name: entry.name,
        aisleId: entry.aisleId,
        canonicalKey: entry.canonicalKey,
      ),
    );
  }
  if (baskets.isEmpty) return null;

  var aBaskets = 0;
  final coOccurrence = <String, int>{};
  for (final basket in baskets.values) {
    if (!basket.any(currentKeys.contains)) continue;
    aBaskets++;
    final seen = <String>{};
    for (final key in basket) {
      if (currentKeys.contains(key)) continue;
      final candidate = meta[key];
      if (candidate == null || !seen.add(candidate.canonicalKey)) continue;
      coOccurrence[candidate.canonicalKey] =
          (coOccurrence[candidate.canonicalKey] ?? 0) + 1;
    }
  }
  if (aBaskets < 3) return null;

  BoughtTogetherSuggestion? best;
  for (final entry in coOccurrence.entries) {
    final count = entry.value;
    if (count < 3) continue;
    final candidate = meta[entry.key];
    if (candidate == null || candidate.aisleId != aisleId) continue;
    final nameKey = candidate.name.toLowerCase().trim();
    if (currentKeys.contains(candidate.canonicalKey) ||
        currentKeys.contains(nameKey)) {
      continue;
    }
    final probability = count / aBaskets;
    if (probability < 0.6) continue;
    if (best == null || probability > best.confidence) {
      best = BoughtTogetherSuggestion(
        name: candidate.name,
        aisleId: candidate.aisleId,
        canonicalKey: candidate.canonicalKey,
        confidence: probability,
      );
    }
  }
  return best;
}

Iterable<String> _itemKeys({
  String? canonicalKey,
  required String name,
  String? nameEn,
}) sync* {
  if (canonicalKey != null && canonicalKey.isNotEmpty) yield canonicalKey;
  final nameKey = name.toLowerCase().trim();
  if (nameKey.isNotEmpty) yield nameKey;
  final englishKey = nameEn?.toLowerCase().trim();
  if (englishKey != null && englishKey.isNotEmpty) yield englishKey;
}
