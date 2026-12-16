import 'package:flutter/rendering.dart';

import '../../domain/mascot_models.dart';
import 'accessory_art.dart';
import 'background_art.dart';
import 'base_art.dart';
import 'frame_art.dart';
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
  });

  final MascotSlot slot;
  final String assetKey;
  final MascotPalette palette;
  final bool circular;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    switch (slot) {
      case MascotSlot.background:
        paintBackground(canvas, assetKey, palette);
      case MascotSlot.base:
        paintBase(canvas, assetKey, palette);
      case MascotSlot.outfit:
        paintOutfit(canvas, assetKey, palette);
      case MascotSlot.headwear:
        paintHeadwear(canvas, assetKey, palette);
      case MascotSlot.accessory:
        paintAccessory(canvas, assetKey, palette);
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
      old.circular != circular;
}
