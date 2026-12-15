import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A card that tilts toward the touch, flips on the Y axis, and carries a
/// holographic foil sheen that follows the tilt.
///
/// Tilt uses raw pointer events so it never fights the page's scrolling.
class TiltFlipCard extends StatefulWidget {
  const TiltFlipCard({
    super.key,
    required this.front,
    required this.back,
    required this.flipped,
    required this.onDoubleTap,
    this.radius = 16,
  });

  final Widget front;
  final Widget back;
  final bool flipped;
  final VoidCallback onDoubleTap;
  final double radius;

  @override
  State<TiltFlipCard> createState() => _TiltFlipCardState();
}

class _TiltFlipCardState extends State<TiltFlipCard> {
  static const double _maxTilt = 0.16;

  /// Normalised pointer offset from the centre, each axis -1..1.
  Offset _pointer = Offset.zero;
  bool _dragging = false;

  void _track(PointerEvent event) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final local = box.globalToLocal(event.position);
    setState(() {
      _dragging = true;
      _pointer = Offset(
        ((local.dx / box.size.width) * 2 - 1).clamp(-1.0, 1.0),
        ((local.dy / box.size.height) * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  void _release(PointerEvent _) => setState(() {
    _dragging = false;
    _pointer = Offset.zero;
  });

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return Listener(
      onPointerDown: _track,
      onPointerMove: _track,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: widget.onDoubleTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: widget.flipped ? math.pi : 0),
          duration: still ? Duration.zero : const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
          builder: (context, angle, _) => TweenAnimationBuilder<Offset>(
            tween: Tween(end: still ? Offset.zero : _pointer),
            duration: _dragging
                ? const Duration(milliseconds: 90)
                : const Duration(milliseconds: 420),
            curve: Curves.easeOut,
            builder: (context, tilt, _) => _face(angle, tilt),
          ),
        ),
      ),
    );
  }

  Widget _face(double angle, Offset tilt) {
    final showBack = angle > math.pi / 2;
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(-tilt.dy * _maxTilt)
      ..rotateY(angle + tilt.dx * _maxTilt);

    // Foil position: slides with tilt and with the flip itself.
    final sweep = (angle / math.pi) * 2 - 1 + tilt.dx * 0.8;

    return Transform(
      alignment: Alignment.center,
      transform: transform,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Stack(
          children: [
            showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: widget.back,
                  )
                : widget.front,
            Positioned.fill(
              child: IgnorePointer(
                child: _HoloSheen(sweep: sweep, tilt: tilt),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Translucent rainbow foil band across the card surface.
class _HoloSheen extends StatelessWidget {
  const _HoloSheen({required this.sweep, required this.tilt});

  final double sweep;
  final Offset tilt;

  @override
  Widget build(BuildContext context) {
    // One-shot sweep each time the card appears, on top of the tilt motion.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -1.4, end: 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, intro, _) {
        final x = sweep + intro + tilt.dy * 0.4;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(x - 1.2, -1),
              end: Alignment(x + 1.2, 1),
              colors: const [
                Color(0x00FFFFFF),
                Color(0x33FF6EC7),
                Color(0x3358D3FF),
                Color(0x33FFE66D),
                Color(0x3374FFB2),
                Color(0x00FFFFFF),
              ],
              stops: const [0.0, 0.25, 0.42, 0.58, 0.75, 1.0],
            ),
          ),
        );
      },
    );
  }
}
