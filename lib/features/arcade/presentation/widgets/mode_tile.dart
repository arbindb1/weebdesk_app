import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/arcade_mode.dart';
import '../arcade_mode_style.dart';

/// Numbered mode row: index, name, tagline, and a status tag.
class ModeTile extends StatelessWidget {
  const ModeTile({
    super.key,
    required this.mode,
    required this.number,
    required this.status,
    required this.stamped,
    this.onTap,
  });

  final ArcadeMode mode;
  final int number;
  final String status;
  final bool stamped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final accent = mode.accent(t);
    final available = onTap != null;

    return ArcadeTile(
      accent: accent,
      enabled: available,
      onTap: onTap,
      semanticLabel: '${mode.label}. $status',
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              number.toString().padLeft(2, '0'),
              style: text.headlineMedium!.copyWith(color: accent).tabular,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mode.label.toUpperCase(),
                  style: text.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  mode.tagline,
                  style: text.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                _StatusTag(label: status, accent: accent, stamped: stamped),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            available ? Icons.arrow_forward_rounded : Icons.lock_outline,
            color: available ? accent : t.paperMuted,
          ),
        ],
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.label, required this.accent, required this.stamped});

  final String label;
  final Color accent;
  final bool stamped;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: stamped ? accent : null,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: accent, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stamped) ...[
            Icon(Icons.check_rounded, size: 12, color: t.ink),
            const SizedBox(width: 2),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: context.arcadeText.labelSmall!
                  .copyWith(color: stamped ? t.ink : accent, fontWeight: FontWeight.w700)
                  .tabular,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
