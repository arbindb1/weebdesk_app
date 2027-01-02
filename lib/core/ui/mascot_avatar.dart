import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

enum MascotMood { idle, celebrate, panic }

/// The single mascot image in a round manga-sticker frame. [mood] picks the
/// motion and ring color; motion stops when animations are disabled.
class MascotAvatar extends StatefulWidget {
  const MascotAvatar({
    super.key,
    this.mood = MascotMood.idle,
    this.size = 56,
    this.picture,
  });

  static const String asset = 'assets/mascot/mascot.jpg';

  final MascotMood mood;

  /// Diameter of the framed circle.
  final double size;

  /// Shown in the frame instead of the plain mascot, e.g. a dressed one.
  final Widget? picture;

  @override
  State<MascotAvatar> createState() => _MascotAvatarState();
}

class _MascotAvatarState extends State<MascotAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(MascotAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) _restart();
  }

  void _restart() {
    _motion.duration = switch (widget.mood) {
      MascotMood.idle => const Duration(milliseconds: 2600),
      MascotMood.celebrate => const Duration(milliseconds: 900),
      MascotMood.panic => const Duration(milliseconds: 160),
    };
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion
        ..stop()
        ..value = 0;
    } else {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  /// Offset for loop position [v] in 0..1. Every mood rests at zero when 0.
  Offset _offsetAt(double v) => switch (widget.mood) {
    MascotMood.idle => Offset(0, -3 * math.sin(2 * math.pi * v)),
    // One hop in the first 60% of the loop, then a beat on the ground.
    MascotMood.celebrate => Offset(
      0,
      v < 0.6 ? -8 * math.sin(math.pi * v / 0.6) : 0,
    ),
    MascotMood.panic => Offset(2 * math.sin(2 * math.pi * v), 0),
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Mascot',
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, child) => Transform.translate(
            offset: _offsetAt(_motion.value),
            child: child,
          ),
          child: _Frame(
            mood: widget.mood,
            size: widget.size,
            picture: widget.picture,
          ),
        ),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.mood, required this.size, this.picture});

  final MascotMood mood;
  final double size;
  final Widget? picture;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final ring = switch (mood) {
      MascotMood.idle => null,
      MascotMood.celebrate => t.dailyDrop,
      MascotMood.panic => t.redFlag,
    };
    final outline = Border.all(color: t.ink, width: t.borderWidth);

    Widget face = Container(
      decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: outline,
      ),
      child: ClipOval(
        child:
            picture ??
            Image.asset(
              MascotAvatar.asset,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              errorBuilder: (_, _, _) =>
                  Icon(Icons.face_rounded, size: size * 0.55, color: t.ink),
            ),
      ),
    );

    if (ring != null) {
      face = Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: ring,
          shape: BoxShape.circle,
          border: outline,
        ),
        child: face,
      );
    }

    return Container(
      width: size,
      height: size,
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: t.hardShadow,
      ),
      child: face,
    );
  }
}
