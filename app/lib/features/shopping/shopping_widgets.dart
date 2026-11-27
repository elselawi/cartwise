import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/database.dart';
import '../../core/db/database_mutations.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/pricing.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aisle_widgets.dart';
import 'shopping_logic.dart';

const Color _mustColor = Color(0xFFD84315);
const Color _amber = Color(0xFFB26A00);

Color memberColor(Member? member) {
  final value = member?.color;
  if (value != null && value.isNotEmpty) {
    try {
      return Color(int.parse(value.replaceFirst('#', '0xFF')));
    } catch (_) {
      // Fall through to the seed colour for malformed hex values.
    }
  }
  return kSeed;
}

class MemberDot extends StatelessWidget {
  const MemberDot({super.key, required this.member, this.radius = 12});

  final Member? member;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final value = member;
    if (value == null) return const SizedBox.shrink();
    final initial = value.displayName.trim().isEmpty
        ? '?'
        : value.displayName.trim().characters.first.toUpperCase();
    return Tooltip(
      message: value.displayName,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: memberColor(value),
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontSize: radius * 0.85,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A shopping row: >= 72 dp, big check target, price tap opens the shelf-price
/// sheet, long-press opens the item sheet.
class ShoppingItemRow extends StatelessWidget {
  const ShoppingItemRow({
    super.key,
    required this.item,
    required this.house,
    required this.apiOrigin,
    required this.onToggle,
    required this.onLongPress,
    required this.onPrice,
    this.checker,
    this.deferred = false,
  });

  final Item item;
  final House house;
  final String apiOrigin;
  final Member? checker;
  final bool deferred;
  final VoidCallback onToggle;
  final VoidCallback onLongPress;
  final VoidCallback onPrice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final checked = item.status == 'checked';
    final quantity = quantityText(
      item.quantity,
      item.unit,
      locale: localeFor(house),
    );
    final estimate = item.lineTypMinor;
    final paid = item.pricePaidMinor;

    final priceLine = paid != null
        ? (estimate == null
              ? moneyText(house, paid)
              : l10n.estToActual(
                  moneyText(house, estimate, approximate: item.isEstimate),
                  moneyText(house, paid),
                ))
        : (estimate == null
              ? null
              : moneyText(house, estimate, approximate: item.isEstimate));

    final semantics = <String>[
      item.name,
      if (quantity.isNotEmpty) quantity,
      if (item.mustBuy) l10n.mustBuy,
      checked ? l10n.checkedLabel : l10n.notChecked,
    ].join(', ');

    return Semantics(
      container: true,
      button: true,
      label: semantics,
      child: Opacity(
        opacity: checked ? 0.55 : 1,
        child: Material(
          color: checked
              ? scheme.primaryContainer.withValues(alpha: 0.35)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: onToggle,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              constraints: const BoxConstraints(minHeight: 80),
              padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: checked
                      ? scheme.primary.withValues(alpha: 0.25)
                      : scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: [
                  AisleAvatar(
                    aisleId: item.aisleId,
                    size: 58,
                    photoUrl: imageUrlFor(house, item.photoKey, apiOrigin),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.5,
                                  letterSpacing: -0.2,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : null,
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
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (quantity.isNotEmpty)
                              Text(
                                quantity,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            if (priceLine != null)
                              InkWell(
                                onTap: onPrice,
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    priceLine,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: item.isEstimate && paid == null
                                          ? FontStyle.italic
                                          : FontStyle.normal,
                                      color: paid != null
                                          ? scheme.onSurface
                                          : scheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            if (item.mustBuy)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _mustColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.local_fire_department,
                                      size: 13,
                                      color: _mustColor,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      l10n.mustBuy,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: _mustColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (deferred)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _amber.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  l10n.overBudget,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: _amber,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (checked && checker != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: MemberDot(member: checker, radius: 11),
                    ),
                  _CheckTarget(checked: checked),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckTarget extends StatelessWidget {
  const _CheckTarget({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: AppMotion.base,
      curve: AppMotion.spring,
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? scheme.primary : Colors.transparent,
        border: Border.all(
          color: checked ? scheme.primary : scheme.outlineVariant,
          width: 1.8,
        ),
        boxShadow: checked ? AppShadows.glow(scheme.primary) : null,
      ),
      child: AnimatedScale(
        scale: checked ? 1 : 0.4,
        duration: AppMotion.base,
        curve: AppMotion.spring,
        child: Icon(Icons.check_rounded, size: 23, color: scheme.onPrimary),
      ),
    );
  }
}

class SectionChip extends StatelessWidget {
  const SectionChip({
    super.key,
    required this.aisleId,
    required this.remaining,
    required this.selected,
    required this.onTap,
    this.emoji,
    this.label,
    this.claimant,
    this.pulse = false,
  });

  final String aisleId;
  final int remaining;
  final bool selected;
  final VoidCallback onTap;
  final String? emoji;
  final String? label;
  final Member? claimant;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode == 'ar'
        ? 'ar'
        : 'en';
    final finished = remaining == 0 && label == null;
    final background = selected
        ? AppGradients.hero
        : pulse
        ? AppGradients.citrusPop
        : null;
    final foreground = selected ? Colors.white : scheme.onSurface;
    final text = label ?? (finished ? '✓' : '$remaining');
    final semantics = label != null
        ? '$label, ${l10n.itemsCount(remaining)}'
        : (finished
              ? '${aisleName(aisleId, locale)}, ${l10n.done}'
              : '${aisleName(aisleId, locale)}, ${l10n.itemsCount(remaining)}');
    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      child: AnimatedScale(
        scale: selected ? 1.02 : 1,
        duration: AppMotion.fast,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.gentle,
          decoration: BoxDecoration(
            gradient: background,
            color: background == null
                ? (finished
                      ? scheme.surfaceContainerLow.withValues(alpha: 0.55)
                      : scheme.surfaceContainerHigh.withValues(alpha: 0.7))
                : null,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : scheme.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: selected
                ? AppShadows.soft(Theme.of(context).brightness)
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.16)
                            : scheme.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        emoji ?? aisleEmoji(aisleId),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 7),
                    if (label == null && finished)
                      Text(
                        text,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: selected
                              ? Colors.white
                              : scheme.onSurfaceVariant,
                        ),
                      )
                    else ...[
                      if (label != null)
                        Text(
                          text,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: foreground,
                          ),
                        ),
                      if (label != null) const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.white.withValues(alpha: 0.18)
                              : scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$remaining',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            color: selected
                                ? Colors.white
                                : (remaining == 0
                                      ? scheme.onSurfaceVariant
                                      : scheme.onSurface),
                          ),
                        ),
                      ),
                    ],
                    if (claimant != null) ...[
                      const SizedBox(width: 7),
                      MemberDot(member: claimant, radius: 10),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionRailTile extends StatelessWidget {
  const SectionRailTile({
    super.key,
    required this.aisleId,
    required this.remaining,
    required this.selected,
    required this.onTap,
    required this.locale,
    this.emoji,
    this.label,
    this.claimant,
    this.pulse = false,
  });

  final String aisleId;
  final int remaining;
  final bool selected;
  final VoidCallback onTap;
  final String locale;
  final String? emoji;
  final String? label;
  final Member? claimant;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final finished = remaining == 0 && label == null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : pulse
            ? scheme.tertiaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: [
                Text(
                  emoji ?? aisleEmoji(aisleId),
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label ?? aisleName(aisleId, locale),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  finished ? '✓' : '$remaining',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: finished
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
                if (claimant != null) ...[
                  const SizedBox(width: 6),
                  MemberDot(member: claimant, radius: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeaderBar extends StatelessWidget {
  const SectionHeaderBar({
    super.key,
    required this.aisleId,
    required this.remaining,
    required this.totalMinor,
    required this.house,
    required this.locale,
    required this.claimedByMe,
    required this.onClaim,
    this.claimant,
  });

  final String aisleId;
  final int remaining;
  final int totalMinor;
  final House house;
  final String locale;
  final Member? claimant;
  final bool claimedByMe;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final claim = claimant;
    final tint = aisleTint(aisleId);
    final subtitle = <String>[
      remaining == 0 ? '✓ ${l10n.done}' : '${l10n.left} $remaining',
      if (totalMinor > 0) moneyText(house, totalMinor, approximate: true),
      if (claim != null)
        claimedByMe ? l10n.youOnSection : l10n.claimedBy(claim.displayName),
    ].join(' · ');

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint.withValues(alpha: 0.15), scheme.surfaceContainerLow],
        ),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: tint.withValues(alpha: 0.18)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          onTap: onClaim,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    aisleEmoji(aisleId),
                    style: const TextStyle(fontSize: 23),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        aisleName(aisleId, locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (claim != null) MemberDot(member: claim, radius: 13),
                IconButton(
                  tooltip: claimedByMe ? l10n.releaseSection : l10n.illTakeThis,
                  onPressed: onClaim,
                  style: IconButton.styleFrom(
                    backgroundColor: claimedByMe
                        ? scheme.primary
                        : Colors.white.withValues(alpha: 0.45),
                    foregroundColor: claimedByMe
                        ? scheme.onPrimary
                        : scheme.onSurface,
                  ),
                  icon: Icon(
                    claimedByMe
                        ? Icons.person_remove_outlined
                        : Icons.person_add_alt_1_outlined,
                    size: 19,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OfflineChip extends StatelessWidget {
  const OfflineChip({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off, size: 13, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            AppLocalizations.of(context).offlineSyncing,
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class MissingTrayView extends StatelessWidget {
  const MissingTrayView({
    super.key,
    required this.house,
    required this.items,
    required this.onSubstitutes,
    required this.onRestore,
    this.shrinkWrap = true,
  });

  final House house;
  final List<Item> items;
  final ValueChanged<Item> onSubstitutes;
  final ValueChanged<Item> onRestore;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          l10n.nothingMissing,
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        ),
      );
    }
    final list = ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final quantity = quantityText(
          item.quantity,
          item.unit,
          locale: localeFor(house),
        );
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            gradient: AppGradients.citrusPop,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: AppShadows.soft(Theme.of(context).brightness),
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.restoreToList,
                    onPressed: () => onRestore(item),
                    icon: const Icon(Icons.undo, size: 19),
                  ),
                ],
              ),
              if (quantity.isNotEmpty || item.lineTypMinor != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 6),
                  child: Text(
                    [
                      if (quantity.isNotEmpty) quantity,
                      if (item.lineTypMinor != null)
                        moneyText(house, item.lineTypMinor, approximate: true),
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => onSubstitutes(item),
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: Text(l10n.substitutes),
              ),
            ],
          ),
        );
      },
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: list,
    );
  }
}

// ────────────────────────────── sheets ──────────────────────────────

Future<void> showShelfPriceSheet(
  BuildContext context, {
  required House house,
  required Item item,
  required Future<void> Function(int? minor) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 520,
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (context) =>
        _ShelfPriceSheet(house: house, item: item, onSave: onSave),
  );
}

class _ShelfPriceSheet extends StatefulWidget {
  const _ShelfPriceSheet({
    required this.house,
    required this.item,
    required this.onSave,
  });

  final House house;
  final Item item;
  final Future<void> Function(int? minor) onSave;

  @override
  State<_ShelfPriceSheet> createState() => _ShelfPriceSheetState();
}

class _ShelfPriceSheetState extends State<_ShelfPriceSheet> {
  late final TextEditingController _controller;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final paid = widget.item.pricePaidMinor;
    _controller = TextEditingController(
      text: paid == null
          ? ''
          : fromMinor(
              paid,
              widget.house.currencyExp,
            ).toStringAsFixed(widget.house.currencyExp),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save({bool clear = false}) async {
    if (_saving) return;
    int? minor;
    if (!clear) {
      final text = _controller.text.trim();
      if (text.isNotEmpty) {
        minor = parseMoneyToMinor(text, widget.house.currencyExp);
        if (minor == null) {
          setState(
            () => _error = AppLocalizations.of(context).enterValidAmount,
          );
          return;
        }
      }
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await widget.onSave(minor);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final estimate = widget.item.lineTypMinor;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.shelfPrice,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: l10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              widget.item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            if (estimate != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${l10n.estimatedShort} ${moneyText(widget.house, estimate, approximate: true)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.pricePaid,
                suffixText: widget.house.currency,
                errorText: _error,
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.item.pricePaidMinor != null)
                  TextButton(
                    onPressed: _saving ? null : () => _save(clear: true),
                    child: Text(l10n.clear),
                  ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _saving ? null : () => _save(),
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(l10n.savePrice),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showClaimSheet(
  BuildContext context, {
  required String aisleId,
  required String locale,
  required List<Member> members,
  required String? claimantId,
  required String currentUserId,
  required ValueChanged<String?> onClaim,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 520,
      maxHeight: MediaQuery.sizeOf(context).height * 0.7,
    ),
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      Member? claimant;
      for (final member in members) {
        if (member.userId == claimantId) claimant = member;
      }
      final claimedByMe = claimantId != null && claimantId == currentUserId;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 4),
                child: Row(
                  children: [
                    Text(
                      aisleEmoji(aisleId),
                      style: const TextStyle(fontSize: 22),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        aisleName(aisleId, locale),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              if (claimant != null)
                ListTile(
                  leading: MemberDot(member: claimant, radius: 16),
                  title: Text(
                    claimedByMe
                        ? l10n.youOnSection
                        : l10n.claimedBy(claimant.displayName),
                  ),
                  subtitle: Text(l10n.claimLive),
                )
              else
                ListTile(
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(l10n.nobodyClaimed),
                  subtitle: Text(l10n.unclaimedOpen),
                ),
              if (!claimedByMe)
                ListTile(
                  leading: const Icon(Icons.person_add_alt_1_outlined),
                  title: Text(l10n.illTakeThis),
                  onTap: () {
                    Navigator.of(context).pop();
                    onClaim(currentUserId);
                  },
                ),
              if (claimant != null)
                ListTile(
                  leading: const Icon(Icons.person_remove_outlined),
                  title: Text(l10n.releaseSection),
                  onTap: () {
                    Navigator.of(context).pop();
                    onClaim(null);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showFitSheet(
  BuildContext context, {
  required House house,
  required FitPlan plan,
  required VoidCallback onApply,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 560,
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final scheme = Theme.of(context).colorScheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.fitToBudget,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (plan.isEmpty)
                  Text(
                    plan.fits ? l10n.everythingFitsBudget : l10n.nothingToDefer,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  )
                else ...[
                  Text(
                    l10n.deferItems(
                      plan.deferred.length,
                      moneyText(
                        house,
                        plan.deferredTotalMinor,
                        approximate: true,
                      ),
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final item in plan.deferred)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Text(
                            aisleEmoji(item.aisleId),
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            moneyText(
                              house,
                              item.lineTypMinor,
                              approximate: true,
                            ),
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.deferredNextTrip,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (!plan.fits)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.essentialsOverBudgetAmount(
                        moneyText(house, plan.overByMinor),
                      ),
                      style: TextStyle(
                        color: scheme.onErrorContainer,
                        fontSize: 13,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: plan.isEmpty
                            ? null
                            : () {
                                Navigator.of(context).pop();
                                onApply();
                              },
                        child: Text(l10n.apply),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showFinishSheet(
  BuildContext context, {
  required House house,
  required List<Item> items,
  required List<String> order,
  required Future<void> Function(bool carryMissing) onFinish,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 560,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder: (context) => _FinishSheet(
      house: house,
      items: items,
      order: order,
      onFinish: onFinish,
    ),
  );
}

class _FinishSheet extends StatefulWidget {
  const _FinishSheet({
    required this.house,
    required this.items,
    required this.order,
    required this.onFinish,
  });

  final House house;
  final List<Item> items;
  final List<String> order;
  final Future<void> Function(bool carryMissing) onFinish;

  @override
  State<_FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends State<_FinishSheet> {
  bool _carryMissing = true;
  bool _saving = false;

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    await widget.onFinish(_carryMissing);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bought = widget.items
        .where((item) => item.status == 'checked')
        .toList();
    final missing = widget.items
        .where((item) => item.status == 'not_found')
        .length;
    final estimated = bought.fold<int>(
      0,
      (sum, item) => sum + (item.lineTypMinor ?? 0),
    );
    final actual = bought.fold<int>(
      0,
      (sum, item) => sum + lineActualMinor(item),
    );
    final errorPct = estimated > 0
        ? (actual - estimated).abs() / estimated * 100
        : null;

    final byAisle = <String, int>{};
    for (final item in bought) {
      byAisle[item.aisleId] =
          (byAisle[item.aisleId] ?? 0) + lineActualMinor(item);
    }
    final aisles = byAisle.keys.toList()
      ..sort((a, b) {
        final indexA = widget.order.indexOf(a);
        final indexB = widget.order.indexOf(b);
        if (indexA == -1 && indexB == -1) return a.compareTo(b);
        if (indexA == -1) return 1;
        if (indexB == -1) return -1;
        return indexA.compareTo(indexB);
      });

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.tripSummary,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text('${l10n.bought} ${bought.length}'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.search_off, size: 18),
                    label: Text('${l10n.missingTray} $missing'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SummaryRow(
                label: l10n.estimated,
                value: moneyText(widget.house, estimated),
              ),
              _SummaryRow(
                label: l10n.actual,
                value: moneyText(widget.house, actual),
              ),
              if (errorPct != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.offBy(errorPct.round().toString()),
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (aisles.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.perSection,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                for (final aisle in aisles)
                  _SummaryRow(
                    label:
                        '${aisleEmoji(aisle)} ${aisleName(aisle, widget.house.language == 'ar' ? 'ar' : 'en')}',
                    value: moneyText(widget.house, byAisle[aisle]),
                    dense: true,
                  ),
              ],
              if (missing > 0)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.carryMissing,
                    style: const TextStyle(fontSize: 14),
                  ),
                  value: _carryMissing,
                  onChanged: (value) => setState(() => _carryMissing = value),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _saving ? null : _finish,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.done_all),
                label: Text(l10n.finishTrip),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.keepShopping),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.dense = false,
  });

  final String label;
  final String value;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: dense ? 2 : 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: dense ? 13 : 15,
                color: dense ? scheme.onSurfaceVariant : scheme.onSurface,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: dense ? 13 : 15,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showSubstitutesSheet(
  BuildContext context, {
  required String houseId,
  required House house,
  required String listId,
  required Item item,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 560,
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (context) => _SubstitutesSheet(
      houseId: houseId,
      house: house,
      listId: listId,
      item: item,
    ),
  );
}

class _SubstitutesSheet extends ConsumerStatefulWidget {
  const _SubstitutesSheet({
    required this.houseId,
    required this.house,
    required this.listId,
    required this.item,
  });

  final String houseId;
  final House house;
  final String listId;
  final Item item;

  @override
  ConsumerState<_SubstitutesSheet> createState() => _SubstitutesSheetState();
}

class _SubstitutesSheetState extends ConsumerState<_SubstitutesSheet> {
  Future<Map<String, dynamic>>? _future;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ref
        .read(apiClientProvider)
        .substitutes(widget.houseId, widget.item.id);
  }

  Future<void> _add(Map<String, dynamic> option) async {
    final l10n = AppLocalizations.of(context);
    if (_adding || widget.listId.isEmpty) return;
    setState(() => _adding = true);
    final name = (option['displayName'] ?? option['nameEn'] ?? '')
        .toString()
        .trim();
    if (name.isEmpty) {
      setState(() => _adding = false);
      return;
    }
    final session = ref.read(sessionControllerProvider).value;
    final engine = ref.read(syncEngineProvider);
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(databaseProvider)
        .createLocalItem(
          houseId: widget.houseId,
          listId: widget.listId,
          rawText: name,
          name: name,
          createdBy: session?.user?.id ?? '',
          hlc: engine.nextHlc(),
          aisleId: widget.item.aisleId,
          note: l10n.forItem(widget.item.name),
        );
    engine.schedulePush();
    if (mounted) Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.addedToList(name))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.substitutes,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                widget.item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              FutureBuilder<Map<String, dynamic>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.substitutesOffline,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => setState(_load),
                          child: Text(l10n.retry),
                        ),
                      ],
                    );
                  }
                  final options =
                      ((snapshot.data?['options'] as List?) ?? const [])
                          .whereType<Map>()
                          .map((raw) => raw.cast<String, dynamic>())
                          .toList();
                  if (options.isEmpty) {
                    return Text(
                      l10n.noSubstitutes,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    );
                  }
                  return Column(
                    children: [
                      for (final option in options)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.alt_route),
                          title: Text((option['displayName'] ?? '').toString()),
                          subtitle: Text((option['reason'] ?? '').toString()),
                          trailing: _PriceRelation(
                            relation: option['priceRelation']?.toString(),
                          ),
                          onTap: _adding ? null : () => _add(option),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceRelation extends StatelessWidget {
  const _PriceRelation({this.relation});

  final String? relation;

  @override
  Widget build(BuildContext context) {
    final value = relation;
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (value) {
      'cheaper' => (l10n.cheaper, const Color(0xFF2E7D5B)),
      'pricier' => (l10n.pricier, scheme.error),
      _ => (l10n.similar, scheme.onSurfaceVariant),
    };
    return Text(
      label,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
    );
  }
}

Future<void> showMissingTraySheet(
  BuildContext context, {
  required String houseId,
  required House house,
  required String tripId,
  required String listId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(
      maxWidth: 560,
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (context) => _MissingTraySheet(
      houseId: houseId,
      house: house,
      tripId: tripId,
      listId: listId,
    ),
  );
}

class _MissingTraySheet extends ConsumerWidget {
  const _MissingTraySheet({
    required this.houseId,
    required this.house,
    required this.tripId,
    required this.listId,
  });

  final String houseId;
  final House house;
  final String tripId;
  final String listId;

  Future<void> _restore(BuildContext context, WidgetRef ref, Item item) async {
    final engine = ref.read(syncEngineProvider);
    await ref
        .read(databaseProvider)
        .patchLocalItem(
          houseId: houseId,
          itemId: item.id,
          hlc: engine.nextHlc(),
          userId: ref.read(sessionControllerProvider).value?.user?.id,
          fields: {'status': 'open'},
        );
    engine.schedulePush();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripItems =
        ref
            .watch(tripItemsProvider((houseId: houseId, tripId: tripId)))
            .value ??
        const <Item>[];
    final open = listId.isEmpty
        ? const <Item>[]
        : ref
                  .watch(openItemsProvider((houseId: houseId, listId: listId)))
                  .value ??
              const <Item>[];
    final missing = <Item>[
      for (final item in mergeTripItems(open, tripItems))
        if (item.status == 'not_found') item,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.search_off, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${l10n.missingTray} (${missing.length})',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              MissingTrayView(
                house: house,
                items: missing,
                onSubstitutes: (item) => showSubstitutesSheet(
                  context,
                  houseId: houseId,
                  house: house,
                  listId: listId,
                  item: item,
                ),
                onRestore: (item) => _restore(context, ref, item),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.shoppingMissingNote,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
