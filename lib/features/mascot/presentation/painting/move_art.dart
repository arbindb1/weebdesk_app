import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

/// How the whole mascot is placed at one moment of an animation. Distances are
/// in art units; it turns and squashes about its feet.
class MascotFrame {
  const MascotFrame({
    this.dx = 0,
    this.dy = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.turn = 0,
    this.opacity = 1,
    this.ghosts = const [],
  });

  static const still = MascotFrame();

  final double dx;
  final double dy;
  final double scaleX;
  final double scaleY;

  /// Radians.
  final double turn;
  final double opacity;

  /// Faint copies: how far to the side, and how solid.
  final List<(double, double)> ghosts;
}

/// The face, gesture and length of a special move.
class MascotMove {
  const MascotMove(this.expression, this.gesture, this.milliseconds);

  final String expression;
  final String gesture;
  final int milliseconds;

  static const Map<String, MascotMove> all = {
    'move_hero_jump': MascotMove('expr_joy', 'pose_cheer', 1200),
    'move_dance': MascotMove('expr_squee', 'pose_double_peace', 2400),
    'move_speed_dash': MascotMove('expr_determined', 'pose_battle', 1300),
    'move_ninja_vanish': MascotMove('expr_determined', 'pose_ninja_seal', 1900),
    'move_shadow_clones': MascotMove('expr_smug', 'pose_ninja_seal', 2100),
    'move_blade_slash': MascotMove('expr_determined', 'pose_battle', 1400),
    'move_petal_storm': MascotMove('expr_joy', 'pose_hug', 2400),
    'move_levitate': MascotMove('expr_deadpan', 'pose_folded', 2600),
    'move_power_up': MascotMove('expr_angry', 'pose_battle', 2400),
    'move_transform': MascotMove('expr_wink', 'pose_peace', 2200),
  };
}

double _ramp(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0, 1).toDouble();

/// 0 at both ends and 1 in between, with soft edges.
double _hold(double t, double rise, double fall) =>
    math.min(_ease(_ramp(t, 0, rise)), 1 - _ease(_ramp(t, fall, 1)));

double _ease(double v) => v * v * (3 - 2 * v);

double _wave(double t, [double times = 1]) => math.sin(2 * math.pi * t * times);

/// The loop played while nothing happens. [t] runs from 0 to 1.
MascotFrame idleFrame(String? key, double t) => switch (key) {
  'idle_float' => MascotFrame(dy: -4 - 3 * _wave(t), dx: 1.2 * _wave(t, 2)),
  'idle_bounce' => () {
    // Two hops a loop, squashed on landing.
    final hop = math.sin(math.pi * ((t * 2) % 1));
    final squash = math.pow(1 - hop, 4) * 0.07;
    return MascotFrame(dy: -6 * hop, scaleX: 1 + squash, scaleY: 1 - squash);
  }(),
  'idle_sway' => MascotFrame(turn: 0.07 * _wave(t), dx: 1.5 * _wave(t)),
  'idle_heartbeat' => () {
    final beat =
        math.exp(-math.pow((t * 2 % 1 - 0.15) * 14, 2)) +
        0.6 * math.exp(-math.pow((t * 2 % 1 - 0.36) * 14, 2));
    return MascotFrame(scaleX: 1 + 0.045 * beat, scaleY: 1 + 0.045 * beat);
  }(),
  // Hard steps, like a sprite with four frames.
  'idle_pixel_step' => MascotFrame(
    dy: (t * 4).floor().isOdd ? -2.5 : 0,
    dx: const [-1.5, 0.0, 1.5, 0.0][(t * 4).floor() % 4],
  ),
  'idle_battle_ready' => MascotFrame(
    dx: 1.4 * _wave(t, 2),
    dy: -1.6 * _wave(t, 4).abs(),
    turn: 0.025 * _wave(t, 2),
  ),
  // The gentle breathing everyone starts with.
  _ => MascotFrame(
    dy: -2.2 * _wave(t),
    scaleX: 1 + 0.012 * _wave(t),
    scaleY: 1 + 0.012 * _wave(t),
  ),
};

/// Where a special move has the mascot at [t]. Every move starts and ends
/// standing still.
MascotFrame moveFrame(String key, double t) {
  switch (key) {
    case 'move_hero_jump':
      final crouch = _hold(_ramp(t, 0, 0.22), 0.6, 0.8);
      final air = _ramp(t, 0.2, 0.72);
      final land = _hold(_ramp(t, 0.7, 0.95), 0.2, 0.3);
      final up = math.sin(math.pi * air);
      return MascotFrame(
        dy: -34 * up,
        scaleX: 1 + 0.12 * crouch + 0.16 * land - 0.06 * up,
        scaleY: 1 - 0.16 * crouch - 0.18 * land + 0.08 * up,
      );
    case 'move_dance':
      final on = _hold(t, 0.1, 0.9);
      return MascotFrame(
        dx: 9 * _wave(t, 2) * on,
        dy: -5 * _wave(t, 4).abs() * on,
        turn: 0.16 * _wave(t, 2) * on,
      );
    case 'move_speed_dash':
      // Off to the right, back in from the left.
      final out = math.pow(_ramp(t, 0.12, 0.45), 3) * 140;
      final back = (1 - _ease(_ramp(t, 0.5, 0.85))) * -140;
      final gone = t >= 0.47;
      final dx = gone ? back : out.toDouble();
      // Fades on the way, so it does not fly across the whole screen.
      final seen = (1 - dx.abs() / 75).clamp(0.0, 1.0);
      return MascotFrame(
        dx: dx,
        turn: 0.12 * _hold(t, 0.1, 0.8),
        opacity: seen,
        ghosts: dx.abs() > 2
            ? [(-12, 0.35 * seen), (-24, 0.18 * seen)]
            : const [],
      );
    case 'move_ninja_vanish':
      final away = t > 0.3 && t < 0.68;
      return MascotFrame(
        opacity: away ? 0 : 1,
        dy: t >= 0.68 ? -8 * (1 - _ease(_ramp(t, 0.68, 0.84))) : 0,
      );
    case 'move_shadow_clones':
      final out = _hold(t, 0.25, 0.78);
      return MascotFrame(
        scaleX: 1 + 0.03 * out,
        scaleY: 1 + 0.03 * out,
        ghosts: out == 0 ? const [] : [(-34 * out, 0.85), (34 * out, 0.85)],
      );
    case 'move_blade_slash':
      final lunge = _hold(t, 0.35, 0.6);
      return MascotFrame(
        dx: 7 * lunge * (t < 0.5 ? 1 : -1) * _hold(t, 0.2, 0.75),
        turn: 0.14 * _hold(t, 0.25, 0.5),
      );
    case 'move_petal_storm':
      final on = _hold(t, 0.2, 0.8);
      return MascotFrame(dy: -6 * on, turn: 0.05 * _wave(t, 2) * on);
    case 'move_levitate':
      final on = _hold(t, 0.28, 0.76);
      return MascotFrame(dy: (-16 - 2 * _wave(t, 2)) * on);
    case 'move_power_up':
      final on = _hold(t, 0.15, 0.85);
      return MascotFrame(
        dx: 1.3 * math.sin(t * 190) * on,
        dy: -3 * on,
        scaleX: 1 + 0.07 * on,
        scaleY: 1 + 0.07 * on,
      );
    case 'move_transform':
      // Two turns on the spot, faster in the middle.
      final spin = math.cos(4 * math.pi * _ease(_ramp(t, 0.1, 0.72)));
      return MascotFrame(
        scaleX: spin.abs() < 0.08 ? 0.08 : spin,
        dy: -12 * _hold(t, 0.35, 0.65),
      );
  }
  return MascotFrame.still;
}

/// What a move draws under ([behind]) or over the mascot.
void paintMoveEffect(
  Canvas canvas,
  String key,
  MascotPalette p,
  double t, {
  required bool behind,
}) {
  const body = Offset(48, 52);
  const ground = Offset(48, 93);
  Paint soft(Color color, double alpha) =>
      fillPaint(color.withValues(alpha: alpha.clamp(0, 1).toDouble()));

  void ring(double v, double reach) {
    if (v <= 0 || v >= 1) return;
    canvas.drawOval(
      Rect.fromCenter(
        center: ground,
        width: reach * 2 * v,
        height: reach * 0.5 * v,
      ),
      strokePaint(p.primary.withValues(alpha: 1 - v), 4 * (1 - v) + 0.6),
    );
  }

  void smoke(double v) {
    if (v <= 0 || v >= 1) return;
    final fade = 1 - _ease(_ramp(v, 0.5, 1));
    for (var i = 0; i < 11; i++) {
      final a = i * 2 * math.pi / 11;
      final at =
          body +
          Offset(math.cos(a) * 26, math.sin(a) * 30) * (0.4 + 0.7 * _ease(v));
      final r = (11 + i % 3 * 3) * (0.5 + 0.6 * math.sin(math.pi * v));
      canvas
        ..drawCircle(at, r, soft(p.primary, fade))
        ..drawCircle(
          at + Offset(-r * 0.2, r * 0.2),
          r * 0.72,
          soft(p.accent, fade * 0.7),
        );
    }
    canvas.drawCircle(body, 24 * (1 - v * 0.4), soft(p.primary, fade));
  }

  switch (key) {
    case 'move_hero_jump' when behind:
      ring(_ramp(t, 0.7, 1), 52);
      ring(_ramp(t, 0.18, 0.45), 30);
    case 'move_dance' when !behind:
      final on = _hold(t, 0.1, 0.85);
      for (var i = 0; i < 5; i++) {
        final v = (t * 2 + i / 5) % 1;
        final at = Offset(
          (i.isEven ? 6 : 90) + 5 * math.sin(v * 7 + i),
          74 - 62 * v,
        );
        final note = strokePaint(
          kMascotInk.withValues(alpha: on * (1 - v)),
          1.6,
        );
        canvas
          ..drawCircle(at, 3, soft(i.isEven ? p.primary : p.accent, on))
          ..drawLine(
            at + const Offset(2.8, 0),
            at + const Offset(2.8, -9),
            note,
          )
          ..drawLine(
            at + const Offset(2.8, -9),
            at + const Offset(6.6, -6.6),
            note,
          );
      }
    case 'move_speed_dash' when behind:
      final on = _hold(t, 0.2, 0.75);
      for (var i = 0; i < 14; i++) {
        final x = -40 + ((i * 53 + t * 900) % 190);
        final y = 12.0 + i * 31 % 82;
        canvas.drawLine(
          Offset(x - 26, y),
          Offset(x, y),
          strokePaint(
            (i.isEven ? p.primary : p.accent).withValues(alpha: 0.8 * on),
            i % 3 + 1,
          ),
        );
      }
    case 'move_ninja_vanish' when !behind:
      smoke(_ramp(t, 0.18, 0.5));
      smoke(_ramp(t, 0.58, 0.92));
    case 'move_shadow_clones' when !behind:
      for (final side in const [-1.0, 1.0]) {
        for (final v in [_ramp(t, 0.1, 0.34), _ramp(t, 0.74, 0.98)]) {
          if (v <= 0 || v >= 1) continue;
          for (var i = 0; i < 6; i++) {
            final a = i * math.pi / 3;
            canvas.drawCircle(
              body + Offset(side * 34, 8) + Offset.fromDirection(a, 18 * v),
              9 * math.sin(math.pi * v),
              soft(i.isEven ? p.primary : p.accent, 0.9 * (1 - v * 0.6)),
            );
          }
        }
      }
    case 'move_blade_slash' when !behind:
      for (final (from, lean) in const [(0.3, 1.0), (0.46, -1.0)]) {
        final v = _ramp(t, from, from + 0.3);
        if (v <= 0 || v >= 1) continue;
        final head = _ease(math.min(1, v * 2.2)), tail = _ease(v);
        Offset at(double s, double bulge) => Offset(
          48 + lean * (-52 + 104 * s),
          16 + 68 * s - bulge * math.sin(math.pi * s),
        );
        final cut = Path()..moveTo(at(tail, 0).dx, at(tail, 0).dy);
        for (var i = 1; i <= 12; i++) {
          final o = at(tail + (head - tail) * i / 12, 16);
          cut.lineTo(o.dx, o.dy);
        }
        for (var i = 12; i >= 0; i--) {
          final o = at(tail + (head - tail) * i / 12, 7);
          cut.lineTo(o.dx, o.dy);
        }
        cut.close();
        canvas
          ..drawPath(cut, strokePaint(p.accent, 3))
          ..drawPath(cut, fillPaint(p.primary));
      }
    case 'move_petal_storm':
      final on = _hold(t, 0.15, 0.85);
      for (var i = 0; i < 22; i++) {
        final a = i * 0.9 + t * 4 * math.pi;
        // The far half of the ring passes behind.
        if ((math.sin(a) < 0) != behind) continue;
        final y = 8.0 + (i * 37 % 84);
        final at = Offset(
          48 + math.cos(a) * (44 + i % 4 * 4),
          y + 8 * math.sin(a),
        );
        canvas
          ..save()
          ..translate(at.dx, at.dy)
          ..rotate(a * 1.7);
        final petal = Path()
          ..moveTo(0, -4)
          ..quadraticBezierTo(4, -1, 0, 4)
          ..quadraticBezierTo(-4, -1, 0, -4)
          ..close();
        canvas
          ..drawPath(petal, soft(i.isEven ? p.primary : p.accent, on))
          ..restore();
      }
    case 'move_levitate' when behind:
      final on = _hold(t, 0.22, 0.8);
      canvas
        ..save()
        ..translate(ground.dx, ground.dy)
        ..scale(1, 0.32)
        ..rotate(t * 2 * math.pi);
      final line = strokePaint(p.primary.withValues(alpha: on), 1.8);
      canvas
        ..drawCircle(Offset.zero, 44 * on, soft(p.accent, 0.35 * on))
        ..drawCircle(Offset.zero, 44 * on, line)
        ..drawCircle(Offset.zero, 35 * on, line);
      for (final turn in const [0.0, math.pi]) {
        canvas.drawPath(
          polygon([
            for (var i = 0; i < 3; i++)
              Offset.fromDirection(turn + i * 2 * math.pi / 3, 35 * on),
          ]),
          line,
        );
      }
      canvas.restore();
    case 'move_power_up' when behind:
      final on = _hold(t, 0.15, 0.85);
      for (final (grow, color) in [(1.0, p.primary), (0.72, p.accent)]) {
        // A drop around the body whose upper edge licks upwards.
        final flame = Path();
        for (var i = 0; i <= 28; i++) {
          final a = math.pi / 2 + i * 2 * math.pi / 28;
          final up = math.max(0.0, -math.sin(a));
          final lick = i.isOdd
              ? (14 + 7 * math.sin(t * 60 + i * 2.1)) * up + 3
              : 0.0;
          final at = Offset(
            48 + math.cos(a) * 46 * grow * on,
            58 + (math.sin(a) * 40 * grow - lick - 8 * up) * on,
          );
          i == 0 ? flame.moveTo(at.dx, at.dy) : flame.lineTo(at.dx, at.dy);
        }
        flame.close();
        canvas.drawPath(flame, soft(color, 0.72 * on));
      }
      ring((t * 3) % 1, 54 * on);
    case 'move_power_up':
      final on = _hold(t, 0.2, 0.8);
      for (var i = 0; i < 7; i++) {
        final v = (t * 3 + i / 7) % 1;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(6 + i * 14.0, 96 - 90 * v),
            width: 2.6,
            height: 2.6,
          ),
          soft(p.accent, on * (1 - v)),
        );
      }
    case 'move_transform':
      final on = _hold(t, 0.15, 0.85);
      if (behind) {
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6 + t * 2;
          canvas.drawPath(
            polygon([
              body,
              body + Offset.fromDirection(a - 0.09, 74 * on),
              body + Offset.fromDirection(a + 0.09, 74 * on),
            ]),
            soft(i.isEven ? p.primary : p.accent, 0.5 * on),
          );
        }
        return;
      }
      for (var i = 0; i < 10; i++) {
        final a = i * 0.63 + t * 7;
        final y = 90 - ((t * 1.6 + i / 10) % 1) * 84;
        canvas.drawPath(
          starPath(
            Offset(48 + math.cos(a) * 42, y),
            (3 + i % 3) * on,
            points: 4,
          ),
          soft(i.isEven ? p.accent : p.primary, on),
        );
      }
  }
}

/// Small motion marks, so that a still picture of an idle style reads.
void paintIdleHint(Canvas canvas, String key, MascotPalette p) {
  final mark = strokePaint(p.primary, 2.4);
  void arc(Rect rect, double from, double sweep) =>
      canvas.drawArc(rect, from, sweep, false, mark);
  switch (key) {
    case 'idle_float' || 'idle_bounce':
      for (final x in const [6.0, 90.0]) {
        canvas
          ..drawLine(Offset(x, 82), Offset(x, 66), mark)
          ..drawLine(Offset(x, 66), Offset(x - 3.6, 70.6), mark)
          ..drawLine(Offset(x, 66), Offset(x + 3.6, 70.6), mark);
      }
      if (key == 'idle_float') {
        canvas.drawOval(
          const Rect.fromLTRB(28, 92, 68, 99),
          fillPaint(p.accent.withValues(alpha: 0.7)),
        );
      }
    case 'idle_sway' || 'idle_battle_ready':
      for (final r in const [47.0, 52.0]) {
        final rect = Rect.fromCircle(center: const Offset(48, 50), radius: r);
        arc(rect, -0.35, 0.7);
        arc(rect, math.pi - 0.35, 0.7);
      }
    case 'idle_heartbeat':
      canvas.drawPath(
        Path()
          ..moveTo(0, 74)
          ..lineTo(22, 74)
          ..lineTo(28, 60)
          ..lineTo(36, 88)
          ..lineTo(42, 74)
          ..lineTo(98, 74),
        mark,
      );
    case 'idle_pixel_step':
      for (final (x, y) in const [
        (4.0, 70.0),
        (10.0, 76.0),
        (4.0, 82.0),
        (88.0, 70.0),
        (94.0, 76.0),
        (88.0, 82.0),
      ]) {
        canvas.drawRect(Rect.fromLTWH(x, y, 5, 5), fillPaint(p.primary));
      }
  }
}
