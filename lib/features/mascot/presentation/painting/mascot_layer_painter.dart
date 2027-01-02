import 'package:flutter/rendering.dart';

import '../../domain/mascot_models.dart';
import 'accessory_art.dart';
import 'aura_art.dart';
import 'background_art.dart';
import 'cloth_art.dart';
import 'expression_art.dart';
import 'face_art.dart';
import 'footwear_art.dart';
import 'frame_art.dart';
import 'hair_art.dart';
import 'headwear_art.dart';
import 'hood_art.dart';
import 'mascot_palette.dart';
import 'mascot_regions.dart';
import 'outfit_art.dart';
import 'skin_art.dart';

/// Draws one layer, scaled from the 100 x 100 art canvas to the paint size.
class MascotLayerPainter extends CustomPainter {
  const MascotLayerPainter({
    required this.slot,
    required this.assetKey,
    required this.palette,
    required this.circular,
    this.behind = false,
    this.cloth = false,
    this.hood = HoodStyle.controllers,
    this.underHat = false,
    this.part,
    this.skin = kDrawnSkin,
  });

  final MascotSlot slot;
  final String assetKey;
  final MascotPalette palette;
  final bool circular;

  /// Draws the part of a cosmetic that sits under the mascot.
  final bool behind;

  /// Draws the outfit's garment rather than the pieces over it.
  final bool cloth;

  /// What the head wears, which decides where hats, masks and hair may go.
  final HoodStyle hood;

  /// Presses full hair flat under a hat.
  final bool underHat;

  /// With the arms posed: the piece of the garment to draw.
  final ClothPart? part;

  /// For clothes that leave the arms bare.
  final Color skin;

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
          if (part?.path case final path?) canvas.clipPath(path);
          paintCloth(
            canvas,
            assetKey,
            palette,
            style: hood,
            part: part,
            skin: skin,
          );
        } else {
          paintOutfit(canvas, assetKey, palette, behind: behind);
        }
      case MascotSlot.hood:
        paintHood(canvas, assetKey, palette, behind: behind);
      case MascotSlot.footwear:
        paintFootwear(canvas, assetKey, palette);
      // These change how other layers are drawn.
      case MascotSlot.skin ||
          MascotSlot.gesture ||
          MascotSlot.dye ||
          MascotSlot.idle ||
          MascotSlot.move:
        break;
      // Drawn together by [MascotFacePainter].
      case MascotSlot.expression || MascotSlot.eyes:
        break;
      case MascotSlot.hair:
        if (hood == HoodStyle.off) {
          paintFullHair(
            canvas,
            assetKey,
            palette,
            behind: behind,
            flat: underHat,
          );
        } else {
          paintHair(canvas, assetKey, palette, behind: behind);
        }
      case MascotSlot.face:
        paintFace(canvas, assetKey, palette, behind: behind, hood: hood);
      case MascotSlot.headwear:
        paintHeadwear(canvas, assetKey, palette, behind: behind, hood: hood);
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
      old.cloth != cloth ||
      old.hood != hood ||
      old.underHat != underHat ||
      old.part != part ||
      old.skin != skin;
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
