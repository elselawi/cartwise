import 'package:flutter/material.dart';

import '../core/format.dart';

class ImportanceDots extends StatelessWidget {
  const ImportanceDots({super.key, this.level, this.compact = false});
  final String? level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (filled, color, label) = switch (level) {
      'must' => (3, const Color(0xFFD84315), 'Must'),
      'should' => (2, scheme.primary, 'Should'),
      'nice' => (1, scheme.outline, 'Nice'),
      _ => (0, scheme.outline, ''),
    };
    return Semantics(
      label: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: compact ? 5 : 7,
              height: compact ? 5 : 7,
              margin: const EdgeInsetsDirectional.only(end: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < filled ? color : scheme.outlineVariant,
              ),
            ),
          if (!compact && label.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ],
        ],
      ),
    );
  }
}

class AisleAvatar extends StatelessWidget {
  const AisleAvatar({super.key, required this.aisleId, this.size = 44, this.photoUrl});
  final String aisleId;
  final double size;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: size,
        height: size,
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? Image.network(photoUrl!, fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _emoji(scheme))
            : _emoji(scheme),
      ),
    );
  }

  Widget _emoji(ColorScheme scheme) => ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Center(
          child: Text(aisleEmoji(aisleId), style: TextStyle(fontSize: size * 0.5)),
        ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Text(aisleEmoji(aisleId), style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                aisleName(aisleId, locale),
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14, color: scheme.onSurface),
              ),
            ),
            if (count != null)
              Text(
                locale == 'ar'
                    ? '$count عناصر'
                    : '$count ${count == 1 ? 'item' : 'items'}',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            if (total != null && total!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(total!, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            ],
            ?trailing,
            if (collapsed != null)
              Icon(collapsed! ? Icons.expand_more : Icons.expand_less, size: 18),
          ],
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
      'must' => (const Color(0xFFD84315), Icons.local_fire_department),
      'should' => (Theme.of(context).colorScheme.primary, Icons.arrow_upward),
      _ => (Theme.of(context).colorScheme.outline, Icons.remove),
    };
    return Icon(icon, size: 15, color: color, semanticLabel: level);
  }
}
