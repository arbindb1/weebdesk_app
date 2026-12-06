import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/dilemma.dart';

/// Slim outlined 48x48 button floating over the split (back, share).
class WyrIconButton extends StatelessWidget {
  const WyrIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: t.surface,
        shape: CircleBorder(
          side: BorderSide(color: t.ink, width: t.borderWidth),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Icon(icon, color: t.ink),
          ),
        ),
      ),
    );
  }
}

/// Chunky centered divider badge between the two option cards.
class OrBadge extends StatelessWidget {
  const OrBadge({super.key});

  static const double size = 52;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.dailyDrop,
        shape: BoxShape.circle,
        border: Border.all(color: t.ink, width: t.borderWidth + 1),
        boxShadow: t.hardShadow,
      ),
      child: Text(
        'OR',
        textScaler: TextScaler.noScaling,
        style: context.arcadeText.headlineSmall!.copyWith(fontSize: 20),
      ),
    );
  }
}

/// Sticker pill above the dilemma, e.g. `POWER TRADE`.
class CategoryPill extends StatelessWidget {
  const CategoryPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: t.ink,
        borderRadius: t.pillRadius,
        boxShadow: t.hardShadow,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.arcadeText.labelLarge!.copyWith(
          color: t.surface,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

/// Outlined verdict sticker, e.g. `🔥 UNPOPULAR PICK`.
class VerdictPill extends StatelessWidget {
  const VerdictPill(this.verdict, {super.key});

  final DilemmaVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final color = switch (verdict) {
      DilemmaVerdict.unpopular => t.arena,
      DilemmaVerdict.split => t.dailyDrop,
      DilemmaVerdict.hiveMind => t.blindRank,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: t.pillRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          verdict.label,
          maxLines: 1,
          style: context.arcadeText.titleMedium,
        ),
      ),
    );
  }
}
