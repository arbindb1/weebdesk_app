import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Chunky label that springs in, floats up, and fades. Calls [onDone] once.
class ScorePop extends StatefulWidget {
  const ScorePop({
    super.key,
    required this.label,
    required this.color,
    required this.onDone,
  });

  final String label;
  final Color color;
  final VoidCallback onDone;

  static const Duration duration = Duration(milliseconds: 950);

  @override
  State<ScorePop> createState() => _ScorePopState();
}

class _ScorePopState extends State<ScorePop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: ScorePop.duration,
  )..forward().whenComplete(widget.onDone);

  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.4, end: 1.15), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
  ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));

  late final Animation<double> _rise = Tween(
    begin: 0.0,
    end: -70.0,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.65, 1, curve: Curves.easeIn),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(999),
        border: t.outline,
        boxShadow: [BoxShadow(color: t.ink, offset: const Offset(4, 4))],
      ),
      child: Text(
        widget.label.toUpperCase(),
        style: context.arcadeText.headlineMedium,
        maxLines: 1,
      ),
    );

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, _rise.value),
          child: Opacity(
            opacity: 1 - _fade.value,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
        ),
        child: pill,
      ),
    );
  }
}
