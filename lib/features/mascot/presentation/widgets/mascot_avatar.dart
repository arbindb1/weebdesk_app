import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../domain/mascot_models.dart';
import '../painting/cloth_art.dart';
import '../painting/expression_art.dart';
import '../painting/frame_art.dart';
import '../painting/mascot_anchors.dart';
import '../painting/mascot_layer_painter.dart';
import '../painting/mascot_palette.dart';

/// The real WeebDesk mascot, cut out of `assets/mascot/mascot.jpg` onto a
/// transparent square canvas.
const String kMascotCutoutAsset = 'assets/mascot/mascot_cutout.png';

/// Skin that covers the painted-on eyes, brows and mouth, so that another
/// expression can be drawn there.
const String kMascotBlankFaceAsset = 'assets/mascot/mascot_face_blank.png';

/// The hoodie's ink lines, folds and shine on a transparent canvas. Laid over
/// redyed cloth it keeps every outfit in the style of the drawing.
const String kMascotClothShadeAsset = 'assets/mascot/mascot_cloth_shade.png';

/// `asset_key` to a bundled PNG that replaces the vector art for that layer.
/// PNGs are square, full-canvas and transparent. Empty until art exists.
const Map<String, String> kMascotLayerAssets = {};

/// Share of the avatar kept as breathing room around the mascot.
const double _kMascotInset = 0.05;

/// Which parts of the mascot to draw, so a parent can put each on its own
/// parallax plane. The default draws all of them.
enum MascotPart { background, body, frame }

/// The player's cosplay mascot, back to front: background, whatever hangs
/// behind the body, the real mascot (tinted by its `base_*` variant), its
/// expression, outfit, hair, face, headwear, prop, aura, frame.
///
/// Cosmetics share the mascot image's box and are drawn from [MascotAnchor],
/// so one layout serves every size.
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

  /// `body` is the mascot plus everything worn.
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
        if (parts.contains(MascotPart.body))
          circular ? ClipOval(child: _body()) : _body(),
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

  Widget _vector(
    MascotSlot slot,
    String key, {
    bool behind = false,
    bool cloth = false,
  }) => CustomPaint(
    key: ValueKey(
      'mascot-${behind ? 'behind-' : ''}${cloth ? 'cloth-' : ''}'
      '${slot.name}-$key',
    ),
    painter: MascotLayerPainter(
      slot: slot,
      assetKey: key,
      palette: _palette(key),
      circular: circular,
      behind: behind,
      cloth: cloth,
    ),
  );

  Widget _face({bool browsOnly = false}) {
    final eyes = loadout[MascotSlot.eyes];
    return CustomPaint(
      key: ValueKey('mascot-${browsOnly ? 'brows' : 'expression'}'),
      painter: MascotFacePainter(
        expressionKey: loadout[MascotSlot.expression],
        eyesKey: eyes,
        eyes: eyes == null ? kDefaultEyes : _palette(eyes),
        browsOnly: browsOnly,
      ),
    );
  }

  Widget _body() {
    final base = loadout[MascotSlot.base] ?? 'base_classic';
    // Aura first, so capes and back gear sit in front of it.
    const backToFront = [
      MascotSlot.aura,
      MascotSlot.accessory,
      MascotSlot.outfit,
      MascotSlot.hair,
    ];
    const front = [
      MascotSlot.outfit,
      MascotSlot.hair,
      MascotSlot.face,
      MascotSlot.headwear,
      MascotSlot.accessory,
      MascotSlot.aura,
    ];
    final outfit = loadout[MascotSlot.outfit];
    final hasCloth = outfit != null && outfitHasCloth(outfit);
    final hasHair = loadout[MascotSlot.hair] != null;
    // The artwork's own face is kept until something changes it.
    final newFace =
        loadout[MascotSlot.expression] != null ||
        loadout[MascotSlot.eyes] != null;
    return Padding(
      padding: EdgeInsets.all(size * _kMascotInset),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          for (final slot in backToFront)
            if (loadout[slot] case final key?) _vector(slot, key, behind: true),
          _MascotBody(
            baseKey: base,
            palette: _palette(base),
            size: size * (1 - 2 * _kMascotInset),
            blankFace: newFace,
          ),
          if (hasCloth) ...[
            _vector(MascotSlot.outfit, outfit, cloth: true),
            Image.asset(
              kMascotClothShadeAsset,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ],
          if (newFace) _face(),
          for (final slot in front) ...[
            if (loadout[slot] case final key?) _vector(slot, key),
            if (slot == MascotSlot.hair && (newFace || hasHair))
              _face(browsOnly: true),
          ],
        ],
      ),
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
    required this.blankFace,
  });

  final String baseKey;
  final MascotPalette palette;
  final double size;
  final bool blankFace;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      kMascotCutoutAsset,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) =>
          Icon(Icons.face_rounded, size: size * 0.6, color: palette.accent),
    );
    if (blankFace) {
      image = Stack(
        fit: StackFit.expand,
        children: [
          image,
          Image.asset(
            kMascotBlankFaceAsset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ],
      );
    }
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
