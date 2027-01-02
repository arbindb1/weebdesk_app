import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'mascot_brush.dart';
import 'mascot_palette.dart';

/// Corner radius of the square (non-circular) avatar, in canvas units.
const double kMascotCorner = 16;

/// The avatar outline, [inset] units inside the edge.
Path mascotShape({required bool circular, double inset = 0}) {
  if (circular) return circlePath(kMascotCenter, 50 - inset);
  return Path()..addRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 100, 100).deflate(inset),
      Radius.circular(math.max(0, kMascotCorner - inset)),
    ),
  );
}

void paintFrame(
  Canvas canvas,
  String key,
  MascotPalette p, {
  required bool circular,
}) {
  void ring(double inset, double width, Color color) => canvas.drawPath(
    mascotShape(circular: circular, inset: inset),
    strokePaint(color, width),
  );

  // Points evenly spaced along the outline.
  List<Offset> around(double inset, int count) {
    final metric = mascotShape(
      circular: circular,
      inset: inset,
    ).computeMetrics().first;
    return [
      for (var i = 0; i < count; i++)
        metric.getTangentForOffset(metric.length * i / count)!.position,
    ];
  }

  Offset inward(Offset at) =>
      (kMascotCenter - at) / (kMascotCenter - at).distance;

  switch (key) {
    case 'frame_sakura_ring':
      ring(3, 6, p.primary);
      for (final at in around(5, 8)) {
        for (var i = 0; i < 5; i++) {
          canvas.drawCircle(
            at + Offset.fromDirection(i * 2 * math.pi / 5, 2.8),
            2.4,
            fillPaint(p.primary),
          );
        }
        canvas.drawCircle(at, 1.8, fillPaint(p.accent));
      }
    case 'frame_manga_panel':
      ring(4, 8, p.primary);
      ring(9, 2, p.accent);
      for (final at in around(4, 28)) {
        canvas.drawLine(at, at + inward(at) * 3, strokePaint(p.accent, 1));
      }
    case 'frame_obsidian_flame':
      for (final at in around(5, 16)) {
        final d = inward(at);
        final side = Offset(-d.dy, d.dx) * 4;
        canvas.drawPath(
          polygon([at + side, at + d * 9 + side * 0.4, at - side]),
          fillPaint(p.accent),
        );
      }
      ring(3.5, 7, p.primary);
      ring(7, 1.2, p.accent);
    case 'frame_bamboo':
      ring(3.5, 7, kMascotInk);
      ring(3.5, 4.6, p.primary);
      for (final at in around(3.5, 20)) {
        final d = inward(at) * 2.6;
        canvas.drawLine(at - d, at + d, strokePaint(p.accent, 1.3));
      }
    case 'frame_pixel_quest':
      ring(3.5, 7, p.primary);
      for (final (i, at) in around(4, 32).indexed) {
        canvas.drawRect(
          Rect.fromCenter(center: at, width: 3.4, height: 3.4),
          fillPaint(i.isEven ? p.accent : kMascotPaper),
        );
      }
    case 'frame_starry_gold':
      ring(3, 6, p.primary);
      ring(6, 1.2, p.accent);
      for (final (i, at) in around(4.5, 12).indexed) {
        sticker(
          canvas,
          starPath(at, i.isEven ? 4.2 : 2.6, points: i.isEven ? 5 : 4),
          p.accent,
          0.8,
        );
      }
    case 'frame_wave_crest':
      ring(3, 6, p.primary);
      for (final at in around(5, 18)) {
        canvas
          ..drawCircle(at, 4, fillPaint(p.accent))
          ..drawCircle(at, 2.8, fillPaint(p.primary))
          ..drawCircle(at, 1.5, fillPaint(p.accent));
      }
    case 'frame_guild_basic':
      ring(2.5, 5, p.primary);
      ring(5.5, 1.8, p.accent);
    default:
      ring(3, 6, p.primary);
      ring(6, 1.5, p.accent);
  }
}
