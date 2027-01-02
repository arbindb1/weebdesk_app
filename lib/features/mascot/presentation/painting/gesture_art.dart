import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'mascot_brush.dart';
import 'mascot_regions.dart';

/// The two sleeves of the artwork. Either one can be worn on either shoulder.
enum ArmArt { low, high }

/// What the paw at the end of a sleeve does. [open] is the artwork's own paw.
enum HandPose { none, open, fist, peace, point, thumb, seal }

/// One arm of a gesture: a sleeve of the artwork turned about the shoulder.
class ArmPose {
  const ArmPose(
    this.art, {
    this.hand = HandPose.none,
    this.turn = 0,
    this.across = false,
    this.front = false,
  });

  final ArmArt art;
  final HandPose hand;

  /// Degrees, as seen on the right shoulder; the left one mirrors them.
  final double turn;

  /// Reaches over the body instead of away from it.
  final bool across;

  /// Drawn over the head and everything on it.
  final bool front;

  static const _pivots = {
    ArmArt.low: Offset(32.5, 56.5),
    ArmArt.high: Offset(63.9, 57),
  };

  /// From the artwork to this pose, in art units.
  Matrix4 matrix({required bool left}) {
    final pivot = _pivots[art]!;
    final flip = (left != (art == ArmArt.low)) != across;
    return Matrix4.identity()
      ..translateByDouble(left ? 32.8 : 62.4, 56.8, 0, 1)
      ..rotateZ((left ? -turn : turn) * math.pi / 180)
      ..scaleByDouble(flip ? -1 : 1, 1, 1, 1)
      ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1);
  }

  Path get sleeve =>
      art == ArmArt.low ? MascotRegion.sleeveLow : MascotRegion.sleeveHigh;

  /// Puts a hand drawn round the origin, fingers up, at the end of the sleeve.
  Matrix4 get cuff =>
      art == ArmArt.low ? _place(21.2, 84.6, 206) : _place(80, 47.4, 16);

  /// Moves the artwork's own paw from the raised sleeve to this one.
  Matrix4 get paw => art == ArmArt.high
      ? Matrix4.identity()
      : (cuff..multiply(Matrix4.inverted(_place(80, 47.4, 20))));

  static Matrix4 _place(double x, double y, double degrees) =>
      Matrix4.identity()
        ..translateByDouble(x, y, 0, 1)
        ..rotateZ(degrees * math.pi / 180);
}

/// Where both arms go. No gesture keeps the wave of the artwork.
class MascotPose {
  const MascotPose(this.left, this.right, {this.heart = false});

  final ArmPose left;
  final ArmPose right;

  /// A heart held between the paws.
  final bool heart;

  /// The raised right paw can hold a prop where the artwork's paw would.
  bool get holdsProp => right.art == ArmArt.high && !right.across;

  /// The same gesture with an open paw round a prop.
  MascotPose get gripping =>
      MascotPose(left, ArmPose(right.art, hand: HandPose.open), heart: heart);

  static const _rest = ArmPose(ArmArt.low);

  static MascotPose? of(String? key) => switch (key) {
    'pose_relaxed' => const MascotPose(_rest, _rest),
    'pose_cheer' => const MascotPose(
      ArmPose(ArmArt.high, hand: HandPose.open),
      ArmPose(ArmArt.high, hand: HandPose.open),
    ),
    'pose_peace' => const MascotPose(
      _rest,
      ArmPose(ArmArt.high, hand: HandPose.peace),
    ),
    'pose_thumbs_up' => const MascotPose(
      _rest,
      ArmPose(ArmArt.high, hand: HandPose.thumb),
    ),
    'pose_point' => const MascotPose(
      _rest,
      ArmPose(ArmArt.high, hand: HandPose.point),
    ),
    'pose_double_peace' => const MascotPose(
      ArmPose(ArmArt.high, hand: HandPose.peace),
      ArmPose(ArmArt.high, hand: HandPose.peace),
    ),
    'pose_fist_pump' => const MascotPose(
      _rest,
      ArmPose(ArmArt.low, hand: HandPose.fist, turn: -128),
    ),
    'pose_shy' => const MascotPose(
      ArmPose(ArmArt.low, hand: HandPose.fist, turn: 52, front: true),
      ArmPose(ArmArt.low, hand: HandPose.fist, turn: 52, front: true),
    ),
    'pose_folded' => const MascotPose(
      ArmPose(ArmArt.low, turn: 88, front: true),
      ArmPose(ArmArt.low, turn: 96, front: true),
    ),
    'pose_hug' => const MascotPose(
      ArmPose(ArmArt.low, hand: HandPose.open, turn: -44),
      ArmPose(ArmArt.low, hand: HandPose.open, turn: -44),
    ),
    'pose_battle' => const MascotPose(
      ArmPose(
        ArmArt.high,
        hand: HandPose.fist,
        turn: -26,
        across: true,
        front: true,
      ),
      ArmPose(ArmArt.high, hand: HandPose.fist),
    ),
    'pose_thinking' => const MascotPose(
      ArmPose(ArmArt.low, turn: 84, front: true),
      ArmPose(
        ArmArt.high,
        hand: HandPose.point,
        turn: -14,
        across: true,
        front: true,
      ),
    ),
    'pose_ninja_seal' => const MascotPose(
      ArmPose(
        ArmArt.high,
        hand: HandPose.fist,
        turn: -34,
        across: true,
        front: true,
      ),
      ArmPose(
        ArmArt.high,
        hand: HandPose.seal,
        turn: -30,
        across: true,
        front: true,
      ),
    ),
    'pose_heart' => const MascotPose(
      ArmPose(
        ArmArt.high,
        hand: HandPose.fist,
        turn: -44,
        across: true,
        front: true,
      ),
      ArmPose(
        ArmArt.high,
        hand: HandPose.fist,
        turn: -44,
        across: true,
        front: true,
      ),
      heart: true,
    ),
    'pose_dab' => const MascotPose(
      ArmPose(ArmArt.low, hand: HandPose.fist, turn: 146, front: true),
      ArmPose(ArmArt.low, hand: HandPose.fist, turn: -118),
    ),
    _ => null,
  };
}

/// The white cut-out edge of both arms, drawn under the whole mascot.
void paintArmHalo(Canvas canvas, MascotPose pose) {
  final edge = strokePaint(const Color(0xFFFFFFFF), 2.9);
  for (final (arm, left) in [(pose.left, true), (pose.right, false)]) {
    canvas
      ..save()
      ..transform(arm.matrix(left: left).storage)
      ..drawPath(arm.sleeve, edge);
    if (arm.hand == HandPose.open) {
      canvas
        ..transform(arm.paw.storage)
        ..drawPath(MascotRegion.paw, edge);
    } else if (arm.hand != HandPose.none) {
      canvas
        ..transform(arm.cuff.storage)
        ..drawPath(_shape(arm.hand), edge);
    }
    canvas.restore();
  }
}

/// A drawn paw, in the frame of its sleeve. It tucks in behind the cuff.
void paintHand(Canvas canvas, ArmPose arm, Color skin) {
  if (arm.hand == HandPose.none || arm.hand == HandPose.open) return;
  canvas
    ..save()
    ..transform(arm.cuff.storage);
  final shape = _shape(arm.hand);
  canvas
    ..drawPath(shape, strokePaint(kMascotInk, 2))
    ..drawPath(shape, fillPaint(skin));
  final crease = strokePaint(
    Color.lerp(skin, const Color(0xFFB4526A), 0.45)!,
    0.7,
  );
  if (arm.hand == HandPose.thumb) {
    // Fingers curled sideways under the thumb.
    for (final y in const [-4.6, -2.0]) {
      canvas.drawLine(Offset(0.4, y), Offset(4.4, y), crease);
    }
  } else {
    for (final x in const [-1.6, 1.6]) {
      canvas.drawLine(Offset(x, -4.6), Offset(x, -2.4), crease);
    }
  }
  if (arm.hand == HandPose.seal) {
    canvas.drawLine(const Offset(0, -12.6), const Offset(0, -5), crease);
  }
  canvas.restore();
}

/// The heart between the paws.
void paintHeldHeart(Canvas canvas) {
  const x = 47.6, y = 57.0, r = 5.6;
  outlined(
    canvas,
    Path()
      ..moveTo(x, y + r)
      ..cubicTo(x - r * 2.1, y - r * 0.3, x - r, y - r * 1.6, x, y - r * 0.4)
      ..cubicTo(x + r, y - r * 1.6, x + r * 2.1, y - r * 0.3, x, y + r)
      ..close(),
    const Color(0xFFFB7185),
    1.3,
  );
  canvas.drawCircle(
    const Offset(x - 3, y - 2.4),
    1.1,
    fillPaint(const Color(0xCCFFFFFF)),
  );
}

Path _shape(HandPose hand) {
  final List<(Offset, Offset, double)> fingers = switch (hand) {
    HandPose.peace => const [
      (Offset(-1.6, -5), Offset(-3.9, -12), 1.75),
      (Offset(1.6, -5), Offset(3.5, -12), 1.75),
    ],
    HandPose.point => const [(Offset(0, -5), Offset(0, -12.6), 1.9)],
    HandPose.seal => const [
      (Offset(-1.3, -5), Offset(-1.3, -12), 1.6),
      (Offset(1.3, -5), Offset(1.3, -12), 1.6),
    ],
    HandPose.thumb => const [(Offset(-3, -4), Offset(-3.6, -9.8), 2.3)],
    _ => const [],
  };
  var path = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        hand == HandPose.thumb
            ? const Rect.fromLTRB(-5.2, -6.6, 5.6, 2.4)
            : const Rect.fromLTRB(-4.7, -7.6, 4.7, 2.4),
        const Radius.circular(3.8),
      ),
    );
  for (final (from, to, r) in fingers) {
    final side = Offset.fromDirection((to - from).direction + math.pi / 2, r);
    path = Path.combine(
      PathOperation.union,
      path,
      Path()
        ..moveTo((from + side).dx, (from + side).dy)
        ..lineTo((to + side).dx, (to + side).dy)
        ..arcToPoint(to - side, radius: Radius.circular(r), clockwise: false)
        ..lineTo((from - side).dx, (from - side).dy)
        ..close(),
    );
  }
  return path;
}
