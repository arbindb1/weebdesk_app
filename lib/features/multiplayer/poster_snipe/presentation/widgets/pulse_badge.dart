import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';

/// Small pill whose glow pulses; used for the live "LOCKED IN" signal.
class PulseBadge extends StatefulWidget {
  const PulseBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  State<PulseBadge> createState() => _PulseBadgeState();
}

class _PulseBadgeState extends State<PulseBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: t.pillRadius,
          border: Border.all(color: t.ink, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.35 + 0.4 * _c.value),
              blurRadius: 4 + 8 * _c.value,
            ),
          ],
        ),
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Text(
          widget.label,
          maxLines: 1,
          style: context.arcadeText.labelSmall!.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}
