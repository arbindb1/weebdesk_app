import 'package:flutter/material.dart';

import '../../domain/mascot_models.dart';
import '../painting/mascot_palette.dart';
import '../painting/move_art.dart';
import 'mascot_avatar.dart';

/// The dressed mascot in motion: its idle style on a loop, and its special
/// move whenever [plays] goes up or another move is put on.
///
/// Draws the body only. Stands still when animations are turned off.
class AnimatedMascot extends StatefulWidget {
  const AnimatedMascot({
    super.key,
    required this.loadout,
    required this.size,
    this.metadataByKey,
    this.plays = 0,
    this.idles = true,
    this.playsAtStart = false,
    this.avatarKey,
  });

  final MascotLoadout loadout;
  final double size;
  final Map<String, Map<String, dynamic>>? metadataByKey;
  final int plays;

  /// Off where many mascots share the screen, or one is only passing.
  final bool idles;
  final bool playsAtStart;
  final Key? avatarKey;

  @override
  State<AnimatedMascot> createState() => _AnimatedMascotState();
}

class _AnimatedMascotState extends State<AnimatedMascot>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _move;
  bool _started = false;
  bool _still = false;

  /// The move being performed.
  String? _playing;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _move = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _playing = null);
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _move.stop();
      _playing = null;
    }
    if (_still || !widget.idles) {
      _idle
        ..stop()
        ..value = 0;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
    if (!_started && widget.playsAtStart) _play();
    _started = true;
  }

  @override
  void didUpdateWidget(AnimatedMascot old) {
    super.didUpdateWidget(old);
    final move = widget.loadout[MascotSlot.move];
    if (widget.plays != old.plays || move != old.loadout[MascotSlot.move]) {
      _playing = null;
      _play();
    }
  }

  /// Called before a build, so it only changes fields.
  void _play() {
    final key = widget.loadout[MascotSlot.move];
    final move = MascotMove.all[key];
    if (move == null || _still) return;
    _playing = key;
    _move
      ..duration = Duration(milliseconds: move.milliseconds)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _idle.dispose();
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playing = _playing;
    final move = MascotMove.all[playing];
    final avatar = MascotAvatar(
      key: widget.avatarKey,
      loadout: move == null
          ? widget.loadout
          : widget.loadout.feeling(move.expression, move.gesture),
      size: widget.size,
      metadataByKey: widget.metadataByKey,
      parts: const {MascotPart.body},
    );
    final idle = widget.loadout[MascotSlot.idle];

    return AnimatedBuilder(
      animation: playing == null ? _idle : _move,
      // Only moved about, so it need not be painted again each frame.
      child: RepaintBoundary(child: avatar),
      builder: (context, child) => MascotFrameView(
        size: widget.size,
        frame: playing != null
            ? moveFrame(playing, _move.value)
            : _still || !widget.idles
            ? MascotFrame.still
            : idleFrame(idle, _idle.value),
        move: playing,
        palette: playing == null
            ? null
            : MascotPalette.resolve(playing, widget.metadataByKey?[playing]),
        t: _move.value,
        child: child!,
      ),
    );
  }
}

/// One moment of an animation: effects behind, copies, the mascot, effects in
/// front.
class MascotFrameView extends StatelessWidget {
  const MascotFrameView({
    super.key,
    required this.size,
    required this.frame,
    required this.child,
    this.move,
    this.palette,
    this.t = 0,
  });

  final double size;
  final MascotFrame frame;
  final Widget child;

  /// Null when there are no effects to draw.
  final String? move;
  final MascotPalette? palette;
  final double t;

  @override
  Widget build(BuildContext context) {
    final k = size / 100;
    Widget effect({required bool behind}) => Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _EffectPainter(move!, palette!, t, behind: behind),
        ),
      ),
    );
    Widget placed({double aside = 0}) => Transform(
      // About the feet.
      origin: Offset(48 * k, 92 * k),
      transform: Matrix4.identity()
        ..translateByDouble((frame.dx + aside) * k, frame.dy * k, 0, 1)
        ..rotateZ(frame.turn)
        ..scaleByDouble(frame.scaleX, frame.scaleY, 1, 1),
      child: child,
    );

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (move != null) effect(behind: true),
          for (final (aside, opacity) in frame.ghosts)
            Opacity(
              opacity: opacity,
              child: placed(aside: aside),
            ),
          Opacity(
            key: const ValueKey('mascot-in-motion'),
            opacity: frame.opacity,
            child: placed(),
          ),
          if (move != null) effect(behind: false),
        ],
      ),
    );
  }
}

class _EffectPainter extends CustomPainter {
  const _EffectPainter(this.move, this.palette, this.t, {required this.behind});

  final String move;
  final MascotPalette palette;
  final double t;
  final bool behind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    paintMoveEffect(canvas, move, palette, t, behind: behind);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EffectPainter old) =>
      old.t != t ||
      old.move != move ||
      old.palette != palette ||
      old.behind != behind;
}

/// A still of an idle style or a move, for its card in the wardrobe.
class MascotMotionStill extends StatelessWidget {
  const MascotMotionStill({super.key, required this.item, required this.size});

  final MascotItem item;
  final double size;

  /// The most telling moment of each move.
  static const _moments = {
    'move_hero_jump': 0.3,
    'move_dance': 0.6,
    'move_speed_dash': 0.2,
    'move_ninja_vanish': 0.27,
    'move_blade_slash': 0.5,
    'move_transform': 0.8,
  };

  @override
  Widget build(BuildContext context) {
    final key = item.assetKey;
    final move = MascotMove.all[key];
    final palette = MascotPalette.resolve(key, item.metadata);
    final own = MascotLoadout({
      MascotSlot.base: MascotLoadout.starter[MascotSlot.base],
    });
    final t = _moments[key] ?? 0.45;
    // Smaller and cut off at the edges: moves reach beyond the avatar.
    return ClipRect(
      child: Transform.scale(
        scale: move == null ? 1 : 0.84,
        child: Stack(
          children: [
            if (move == null)
              Positioned.fill(
                child: CustomPaint(painter: _HintPainter(key, palette)),
              ),
            MascotFrameView(
              size: size,
              frame: move == null ? idleFrame(key, 0.1) : moveFrame(key, t),
              move: move == null ? null : key,
              palette: palette,
              t: t,
              child: MascotAvatar(
                loadout: move == null
                    ? own
                    : own.feeling(move.expression, move.gesture),
                size: size,
                parts: const {MascotPart.body},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HintPainter extends CustomPainter {
  const _HintPainter(this.idle, this.palette);

  final String idle;
  final MascotPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    paintIdleHint(canvas, idle, palette);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HintPainter old) =>
      old.idle != idle || old.palette != palette;
}
