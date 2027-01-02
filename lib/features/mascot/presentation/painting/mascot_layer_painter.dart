import 'package:flutter/rendering.dart';

import '../../domain/mascot_models.dart';
import 'accessory_art.dart';
import 'aura_art.dart';
import 'background_art.dart';
import 'cloth_art.dart';
import 'expression_art.dart';
import 'face_art.dart';
import 'frame_art.dart';
import 'hair_art.dart';
import 'headwear_art.dart';
import 'mascot_palette.dart';
import 'outfit_art.dart';

/// Draws one layer, scaled from the 100 x 100 art canvas to the paint size.
class MascotLayerPainter extends CustomPainter {
  const MascotLayerPainter({
    required this.slot,
    required this.assetKey,
    required this.palette,
    required this.circular,
    this.behind = false,
    this.cloth = false,
  });

  final MascotSlot slot;
  final String assetKey;
  final MascotPalette palette;
  final bool circular;

  /// Draws the part of a cosmetic that sits under the mascot.
  final bool behind;

  /// Draws the outfit's garment rather than the pieces over it.
  final bool cloth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    switch (slot) {
      case MascotSlot.background:
        paintBackground(canvas, assetKey, palette);
      // The body is the mascot image, not vector art.
      case MascotSlot.base:
        break;
      case MascotSlot.outfit:
        if (cloth) {
          paintCloth(canvas, assetKey, palette);
        } else {
          paintOutfit(canvas, assetKey, palette, behind: behind);
        }
      // Drawn together by [MascotFacePainter].
      case MascotSlot.expression || MascotSlot.eyes:
        break;
      case MascotSlot.hair:
        paintHair(canvas, assetKey, palette, behind: behind);
      case MascotSlot.face:
        paintFace(canvas, assetKey, palette, behind: behind);
      case MascotSlot.headwear:
        paintHeadwear(canvas, assetKey, palette, behind: behind);
      case MascotSlot.accessory:
        paintAccessory(canvas, assetKey, palette, behind: behind);
      case MascotSlot.aura:
        paintAura(canvas, assetKey, palette, behind: behind);
      case MascotSlot.frame:
        paintFrame(canvas, assetKey, palette, circular: circular);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MascotLayerPainter old) =>
      old.slot != slot ||
      old.assetKey != assetKey ||
      old.palette != palette ||
      old.circular != circular ||
      old.behind != behind ||
      old.cloth != cloth;
}

/// The expression with its eye colour, or only the brows, which go on last so
/// that a fringe never hides the mood.
class MascotFacePainter extends CustomPainter {
  const MascotFacePainter({
    required this.expressionKey,
    required this.eyesKey,
    required this.eyes,
    this.browsOnly = false,
  });

  final String? expressionKey;
  final String? eyesKey;
  final MascotPalette eyes;
  final bool browsOnly;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    if (browsOnly) {
      paintBrows(canvas, expressionKey);
    } else {
      paintExpression(canvas, expressionKey, eyesKey, eyes);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MascotFacePainter old) =>
      old.expressionKey != expressionKey ||
      old.eyesKey != eyesKey ||
      old.eyes != eyes ||
      old.browsOnly != browsOnly;
}
