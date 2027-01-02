import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/tilt_detector.dart';

/// Horizontal swipes over the card: right scores, left passes. While a finger
/// drags, a tinted cue shows which way the card will count. One drag marks at
/// most once, and a drag begun while a verdict is showing is ignored.
class CharadesSwipeArea extends StatefulWidget {
  const CharadesSwipeArea({
    super.key,
    required this.enabled,
    required this.locked,
    required this.onMark,
    required this.child,
  });

  /// Drag distance, in logical pixels, that commits a verdict.
  static const double threshold = 80;

  /// A quicker, shorter flick in the same direction also commits.
  static const double flingVelocity = 700;
  static const double _minFlingDistance = 32;

  final bool enabled;
  final bool locked;
  final ValueChanged<CharadesAction> onMark;
  final Widget child;

  @override
  State<CharadesSwipeArea> createState() => _CharadesSwipeAreaState();
}

class _CharadesSwipeAreaState extends State<CharadesSwipeArea> {
  double _dx = 0;
  bool _ignoring = false;

  void _start(DragStartDetails _) {
    _ignoring = widget.locked;
    _dx = 0;
  }

  void _update(DragUpdateDetails details) {
    if (_ignoring) return;
    setState(() => _dx += details.delta.dx);
  }

  void _end(DragEndDetails details) {
    final dx = _dx;
    final velocity = details.primaryVelocity ?? 0;
    final flung =
        velocity.abs() >= CharadesSwipeArea.flingVelocity &&
        velocity.sign == dx.sign &&
        dx.abs() >= CharadesSwipeArea._minFlingDistance;
    final commit = !_ignoring && (dx.abs() >= CharadesSwipeArea.threshold || flung);
    _cancel();
    if (commit) {
      widget.onMark(dx > 0 ? CharadesAction.correct : CharadesAction.pass);
    }
  }

  void _cancel() {
    if (mounted) setState(() => _dx = 0);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Measure from where the finger landed, not from where the drag won.
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragStart: enabled ? _start : null,
      onHorizontalDragUpdate: enabled ? _update : null,
      onHorizontalDragEnd: enabled ? _end : null,
      onHorizontalDragCancel: enabled ? _cancel : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_dx != 0 && !widget.locked) _DragCue(dx: _dx),
        ],
      ),
    );
  }
}

class _DragCue extends StatelessWidget {
  const _DragCue({required this.dx});

  final double dx;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final correct = dx > 0;
    final pull = (dx.abs() / CharadesSwipeArea.threshold).clamp(0.0, 1.0);

    return IgnorePointer(
      child: Align(
        alignment: correct ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: 0.15 + 0.2 * pull,
          heightFactor: 1,
          child: ColoredBox(
            key: Key('charades-cue-${correct ? 'correct' : 'pass'}'),
            // Emerald right, amber left; the icon and word carry it too.
            color: (correct ? t.blindRank : t.arena).withValues(
              alpha: 0.35 + 0.55 * pull,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Icon(
                      correct
                          ? Icons.check_circle_rounded
                          : Icons.skip_next_rounded,
                      size: 48,
                      color: t.ink,
                    ),
                    Text(
                      correct ? 'CORRECT' : 'PASS',
                      style: context.arcadeText.titleLarge,
                    ),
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
