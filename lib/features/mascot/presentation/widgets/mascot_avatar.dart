import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../domain/mascot_models.dart';
import '../painting/frame_art.dart';
import '../painting/mascot_layer_painter.dart';
import '../painting/mascot_palette.dart';

/// The real WeebDesk mascot, cut out of `assets/mascot/mascot.jpg` onto a
/// transparent square canvas.
const String kMascotCutoutAsset = 'assets/mascot/mascot_cutout.png';

/// `asset_key` to a bundled PNG that replaces the vector art for that layer.
/// PNGs are square, full-canvas and transparent. Empty until art exists.
const Map<String, String> kMascotLayerAssets = {};

/// Share of the avatar kept as breathing room around the mascot.
const double _kMascotInset = 0.05;

/// Where a cosmetic sits on the real mascot. The vector art is drawn on a
/// 100 x 100 canvas, so each slot is scaled about [pivot] and nudged by
/// ([dx], [dy]), all in canvas units.
class _Anchor {
  const _Anchor(
    this.scaleX,
    this.scaleY,
    this.pivot, {
    this.dx = 0,
    this.dy = 0,
  });

  final double scaleX;
  final double scaleY;
  final Offset pivot;
  final double dx;
  final double dy;

  Matrix4 matrix(double unit) =>
      Matrix4.translationValues(
          (pivot.dx + dx) * unit,
          (pivot.dy + dy) * unit,
          0,
        )
        ..multiply(Matrix4.diagonal3Values(scaleX, scaleY, 1))
        ..multiply(
          Matrix4.translationValues(-pivot.dx * unit, -pivot.dy * unit, 0),
        );
}

const Map<MascotSlot, _Anchor> _anchors = {
  // Over the hood top, between the two controller ears, clear of the eyes.
  MascotSlot.headwear: _Anchor(0.7, 0.7, Offset(50, 30), dy: -12),
  // Narrowed to the hoodie torso, hem near the feet.
  MascotSlot.outfit: _Anchor(0.62, 1.0, Offset(50, 90), dx: -3, dy: -2),
  // Floats beside the waving arm.
  MascotSlot.accessory: _Anchor(0.95, 0.95, Offset(50, 50), dx: 4, dy: 6),
};

/// Which parts of the mascot to draw, so a parent can put each on its own
/// parallax plane. The default draws all of them.
enum MascotPart { background, body, frame }

/// The player's cosplay mascot, back to front: background, the real mascot
/// (tinted by its `base_*` variant), outfit, headwear, accessory, frame.
class MascotAvatar extends StatelessWidget {
  const MascotAvatar({
    super.key,
    required this.loadout,
    this.size = 56,
    this.circular = false,
    this.metadataByKey,
    this.parts = const {
      MascotPart.background,
      MascotPart.body,
      MascotPart.frame,
    },
  });

  final MascotLoadout loadout;
  final double size;
  final bool circular;

  /// Palette hints from the catalog, keyed by asset key.
  final Map<String, Map<String, dynamic>>? metadataByKey;

  /// `body` is the mascot plus outfit, headwear and accessory.
  final Set<MascotPart> parts;

  MascotPalette _palette(String key) =>
      MascotPalette.resolve(key, metadataByKey?[key]);

  @override
  Widget build(BuildContext context) {
    final background = loadout[MascotSlot.background];
    final frame = loadout[MascotSlot.frame];

    final stack = Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (parts.contains(MascotPart.background) && background != null)
          _clipped(_vector(MascotSlot.background, background)),
        if (parts.contains(MascotPart.body)) ...[
          Padding(
            padding: EdgeInsets.all(size * _kMascotInset),
            child: _MascotBody(
              baseKey: loadout[MascotSlot.base] ?? 'base_classic',
              palette: _palette(loadout[MascotSlot.base] ?? 'base_classic'),
              size: size * (1 - 2 * _kMascotInset),
            ),
          ),
          for (final slot in const [
            MascotSlot.outfit,
            MascotSlot.headwear,
            MascotSlot.accessory,
          ])
            if (loadout[slot] case final key?) _overlay(slot, key),
        ],
        if (parts.contains(MascotPart.frame) && frame != null)
          _clipped(_vector(MascotSlot.frame, frame)),
      ],
    );

    return Semantics(
      image: true,
      label: 'Mascot',
      child: RepaintBoundary(
        child: SizedBox.square(dimension: size, child: stack),
      ),
    );
  }

  Widget _clipped(Widget child) => circular
      ? ClipOval(child: child)
      : ClipRRect(
          borderRadius: BorderRadius.circular(size * kMascotCorner / 100),
          child: child,
        );

  Widget _vector(MascotSlot slot, String key) => CustomPaint(
    key: ValueKey('mascot-${slot.name}-$key'),
    painter: MascotLayerPainter(
      slot: slot,
      assetKey: key,
      palette: _palette(key),
      circular: circular,
    ),
  );

  Widget _overlay(MascotSlot slot, String key) {
    final asset = kMascotLayerAssets[key];
    final art = asset == null
        ? _vector(slot, key)
        : Image.asset(
            asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, _, _) => _vector(slot, key),
          );
    final anchor = _anchors[slot];
    if (anchor == null || asset != null) return art;
    // The art is a 100-unit canvas inside the mascot's inset box.
    final inner = size * (1 - 2 * _kMascotInset);
    return Padding(
      padding: EdgeInsets.all(size * _kMascotInset),
      child: Transform(transform: anchor.matrix(inner / 100), child: art),
    );
  }
}

/// The unmodified artwork for `base_classic`; other `base_*` keys add a soft
/// accent rim glow and a faint tint that never covers the linework.
class _MascotBody extends StatelessWidget {
  const _MascotBody({
    required this.baseKey,
    required this.palette,
    required this.size,
  });

  final String baseKey;
  final MascotPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      kMascotCutoutAsset,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) =>
          Icon(Icons.face_rounded, size: size * 0.6, color: palette.accent),
    );
    if (baseKey == 'base_classic') return image;

    final glow = palette.accent;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Rim glow: the silhouette, flooded with the accent, blurred.
        ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: size * 0.035,
            sigmaY: size * 0.035,
          ),
          child: Opacity(
            opacity: 0.75,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(glow, BlendMode.srcIn),
              child: Image.asset(
                kMascotCutoutAsset,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
        // srcATop tints only where the mascot has pixels.
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            palette.primary.withValues(alpha: 0.22),
            BlendMode.srcATop,
          ),
          child: image,
        ),
      ],
    );
  }
}
