import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Rounded ticket silhouette with a half-moon notch bitten out of each side.
/// Shapes shorter than [minNotchHeight] render as a plain rounded badge.
class ArcadeTicketBorder extends OutlinedBorder {
  const ArcadeTicketBorder({
    super.side,
    this.radius = 18,
    this.notchRadius = 7,
    this.minNotchHeight = 72,
  });

  final double radius;
  final double notchRadius;
  final double minNotchHeight;

  Path _path(Rect rect) {
    final r = math.min(radius, rect.shortestSide / 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(r));
    final body = Path()..addRRect(rrect);
    if (rect.height < minNotchHeight) return body;

    final n = notchRadius;
    final cy = rect.center.dy;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(rect.left, cy), radius: n))
      ..addOval(Rect.fromCircle(center: Offset(rect.right, cy), radius: n));
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.strokeInset));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    // Inside (-1) deflates by half the stroke, outside (+1) inflates.
    final inset = -side.width / 2 * side.strokeAlign;
    canvas.drawPath(_path(rect.deflate(inset)), side.toPaint());
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  ArcadeTicketBorder copyWith({BorderSide? side}) => ArcadeTicketBorder(
    side: side ?? this.side,
    radius: radius,
    notchRadius: notchRadius,
    minNotchHeight: minNotchHeight,
  );

  @override
  ShapeBorder scale(double t) => ArcadeTicketBorder(
    side: side.scale(t),
    radius: radius * t,
    notchRadius: notchRadius * t,
    minNotchHeight: minNotchHeight * t,
  );

  @override
  bool operator ==(Object other) =>
      other is ArcadeTicketBorder &&
      other.side == side &&
      other.radius == radius &&
      other.notchRadius == notchRadius &&
      other.minNotchHeight == minNotchHeight;

  @override
  int get hashCode => Object.hash(side, radius, notchRadius, minNotchHeight);
}
