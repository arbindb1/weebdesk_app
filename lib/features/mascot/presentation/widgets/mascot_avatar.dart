import 'package:flutter/material.dart';

import '../../domain/mascot_models.dart';
import '../painting/frame_art.dart';
import '../painting/mascot_layer_painter.dart';
import '../painting/mascot_palette.dart';

/// `asset_key` to a bundled PNG that replaces the vector art for that layer.
/// PNGs are square, full-canvas and transparent. Empty until art exists.
const Map<String, String> kMascotLayerAssets = {};

/// The player's cosplay mascot: up to six layers, back to front.
class MascotAvatar extends StatelessWidget {
  const MascotAvatar({
    super.key,
    required this.loadout,
    this.size = 56,
    this.circular = false,
    this.metadataByKey,
  });

  final MascotLoadout loadout;
  final double size;
  final bool circular;

  /// Palette hints from the catalog, keyed by asset key.
  final Map<String, Map<String, dynamic>>? metadataByKey;

  @override
  Widget build(BuildContext context) {
    final layers = Stack(
      fit: StackFit.expand,
      children: [
        for (final slot in MascotSlot.values)
          if (loadout[slot] case final key?) _layer(slot, key),
      ],
    );

    return Semantics(
      image: true,
      label: 'Mascot',
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: circular
              ? ClipOval(child: layers)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(
                    size * kMascotCorner / 100,
                  ),
                  child: layers,
                ),
        ),
      ),
    );
  }

  Widget _layer(MascotSlot slot, String assetKey) {
    final vector = CustomPaint(
      key: ValueKey('mascot-${slot.name}-$assetKey'),
      painter: MascotLayerPainter(
        slot: slot,
        assetKey: assetKey,
        palette: MascotPalette.resolve(assetKey, metadataByKey?[assetKey]),
        circular: circular,
      ),
    );
    final asset = kMascotLayerAssets[assetKey];
    if (asset == null) return vector;
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => vector,
    );
  }
}
