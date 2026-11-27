import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

Color aisleTint(String aisleId) {
  return switch (aisleId) {
    'produce' => const Color(0xFF7CB86A),
    'dairy_eggs' => const Color(0xFF8FBAD3),
    'bakery' => const Color(0xFFD9A65C),
    'deli_cheese' => const Color(0xFFD8B36A),
    'meat_poultry' => const Color(0xFFDE8578),
    'seafood' => const Color(0xFF7FB7C7),
    'pantry' => const Color(0xFFC2A15A),
    'breakfast' => const Color(0xFFD3AE72),
    'baking' => const Color(0xFFD9A0A7),
    'condiments_spices' => const Color(0xFFC9865B),
    'international' => const Color(0xFF9FA9C9),
    'snacks_sweets' => const Color(0xFFE0B45C),
    'beverages' => const Color(0xFF7FA9C9),
    'household_cleaning' => const Color(0xFF8BBE9B),
    'paper_goods' => const Color(0xFFA9C3B7),
    'personal_care' => const Color(0xFFB4A0C9),
    'health_pharmacy' => const Color(0xFF9DB7D0),
    'baby' => const Color(0xFFE3A7B6),
    'pet' => const Color(0xFFC2A47A),
    'kitchen_home' => const Color(0xFFA8B8A2),
    'electronics' => const Color(0xFF90A2B5),
    'school_office' => const Color(0xFFB4B08A),
    'frozen' => const Color(0xFF8FC7D4),
    _ => const Color(0xFF9CAFA2),
  };
}

class ImportanceDots extends StatelessWidget {
  const ImportanceDots({super.key, this.level, this.compact = false});
  final String? level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final (filled, color, label, icon) = switch (level) {
      'must' => (
        3,
        AppColors.coral,
        l10n.must,
        Icons.local_fire_department_rounded,
      ),
      'should' => (2, scheme.primary, l10n.should, Icons.arrow_upward_rounded),
      'nice' => (1, scheme.outline, l10n.nice, Icons.remove_rounded),
      _ => (0, scheme.outline, '', Icons.remove_rounded),
    };
    if (compact) {
      return Semantics(
        label: label,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 2),
            for (var i = 0; i < 3; i++)
              Container(
                width: 4.5,
                height: 4.5,
                margin: const EdgeInsetsDirectional.only(end: 2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled ? color : scheme.outlineVariant,
                ),
              ),
          ],
        ),
      );
    }
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (filled > 0) ...[
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 3),
            ],
            for (var i = 0; i < 3; i++)
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsetsDirectional.only(end: 2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled ? color : scheme.outlineVariant,
                ),
              ),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AisleAvatar extends StatelessWidget {
  const AisleAvatar({
    super.key,
    required this.aisleId,
    this.size = 44,
    this.photoUrl,
  });
  final String aisleId;
  final double size;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = aisleTint(aisleId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint.withValues(alpha: 0.24), tint.withValues(alpha: 0.10)],
        ),
        border: Border.all(color: tint.withValues(alpha: 0.22)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.30),
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _emoji(scheme),
              )
            : _emoji(scheme),
      ),
    );
  }

  Widget _emoji(ColorScheme scheme) => Center(
    child: Text(aisleEmoji(aisleId), style: TextStyle(fontSize: size * 0.48)),
  );
}

class AisleSectionHeader extends StatelessWidget {
  const AisleSectionHeader({
    super.key,
    required this.aisleId,
    this.count,
    this.total,
    this.locale = 'en',
    this.collapsed,
    this.onTap,
    this.trailing,
  });

  final String aisleId;
  final int? count;
  final String? total;
  final String locale;
  final bool? collapsed;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = aisleTint(aisleId);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  tint.withValues(alpha: 0.13),
                  tint.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: tint.withValues(alpha: 0.16)),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(9, 8, 10, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      aisleEmoji(aisleId),
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      aisleName(aisleId, locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (count != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        AppLocalizations.of(context).itemsCount(count ?? 0),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  if (total != null && total!.isNotEmpty) ...[
                    const SizedBox(width: 7),
                    Text(
                      total!,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  ?trailing,
                  if (collapsed != null) ...[
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: collapsed! ? 0 : 0.5,
                      duration: AppMotion.base,
                      curve: AppMotion.gentle,
                      child: Icon(
                        Icons.expand_more_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ImportanceBadge extends StatelessWidget {
  const ImportanceBadge({super.key, required this.level});
  final String? level;

  @override
  Widget build(BuildContext context) {
    if (level == null) return const SizedBox.shrink();
    final (color, icon) = switch (level) {
      'must' => (AppColors.coral, Icons.local_fire_department_rounded),
      'should' => (
        Theme.of(context).colorScheme.primary,
        Icons.arrow_upward_rounded,
      ),
      _ => (Theme.of(context).colorScheme.outline, Icons.remove_rounded),
    };
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 14, color: color, semanticLabel: level),
    );
  }
}
