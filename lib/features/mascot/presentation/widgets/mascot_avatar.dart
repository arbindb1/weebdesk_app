import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../domain/mascot_models.dart';
import '../painting/accessory_art.dart';
import '../painting/cloth_art.dart';
import '../painting/expression_art.dart';
import '../painting/frame_art.dart';
import '../painting/gesture_art.dart';
import '../painting/headwear_art.dart';
import '../painting/hood_art.dart';
import '../painting/mascot_anchors.dart';
import '../painting/mascot_layer_painter.dart';
import '../painting/mascot_palette.dart';
import '../painting/mascot_regions.dart';
import '../painting/skin_art.dart';
import 'mascot_arm.dart';

/// The real WeebDesk mascot, cut out of `assets/mascot/mascot.jpg` onto a
/// transparent square canvas.
const String kMascotCutoutAsset = 'assets/mascot/mascot_cutout.png';

/// Skin that covers the painted-on eyes, brows and mouth, so that another
/// expression can be drawn there.
const String kMascotBlankFaceAsset = 'assets/mascot/mascot_face_blank.png';

/// The hoodie's ink lines, folds and shine on a transparent canvas. Laid over
/// redyed cloth it keeps every outfit in the style of the drawing.
const String kMascotClothShadeAsset = 'assets/mascot/mascot_cloth_shade.png';

/// The artwork with the controllers taken off the hood, and its cloth shading.
const String kMascotPlainHoodAsset = 'assets/mascot/mascot_hood_plain.png';
const String kMascotPlainShadeAsset =
    'assets/mascot/mascot_cloth_shade_plain.png';

/// The artwork without a hood, in two parts so that hair and collars can go in
/// between.
const String kMascotBareBodyAsset = 'assets/mascot/mascot_body_bare.png';
const String kMascotBareHeadAsset = 'assets/mascot/mascot_head_bare.png';

/// The same three bodies with both arms taken off, for gestures.
const String kMascotArmlessAsset = 'assets/mascot/mascot_armless.png';
const String kMascotArmlessPlainAsset =
    'assets/mascot/mascot_armless_plain.png';
const String kMascotArmlessBareAsset = 'assets/mascot/mascot_armless_bare.png';

/// `asset_key` to a bundled PNG that replaces the vector art for that layer.
/// PNGs are square, full-canvas and transparent. Empty until art exists.
const Map<String, String> kMascotLayerAssets = {};

/// Share of the avatar kept as breathing room around the mascot.
const double _kMascotInset = 0.05;

/// How much smaller a bare-headed mascot is drawn, so that tall hair stays
/// inside the frame.
const double _kBareScale = 0.92;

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
    MascotPalette? palette,
    ClothPart? part,
  }) => CustomPaint(
    key: ValueKey(
      'mascot-${behind ? 'behind-' : ''}${cloth ? 'cloth-' : ''}'
      '${slot.name}-$key',
    ),
    painter: MascotLayerPainter(
      slot: slot,
      assetKey: key,
      palette: palette ?? _palette(key),
      circular: circular,
      behind: behind,
      cloth: cloth,
      hood: HoodStyle.of(loadout[MascotSlot.hood]),
      underHat: hatFlattensHair(loadout[MascotSlot.headwear]),
      part: part,
      skin: _skin ?? kDrawnSkin,
    ),
  );

  Color? get _skin => switch (loadout[MascotSlot.skin]) {
    null => null,
    final key => _palette(key).primary,
  };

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
      MascotSlot.hood,
    ];
    const front = [
      MascotSlot.outfit,
      MascotSlot.hood,
      MascotSlot.hair,
      MascotSlot.face,
      MascotSlot.headwear,
      MascotSlot.accessory,
      MascotSlot.aura,
    ];
    final outfit = loadout[MascotSlot.outfit];
    final hasCloth = outfit != null && outfitHasCloth(outfit);
    final hood = HoodStyle.of(loadout[MascotSlot.hood]);
    final bare = hood == HoodStyle.off;
    // Nobody is bald under the hood.
    final hair =
        loadout[MascotSlot.hair] ?? (bare ? MascotPalette.kOwnHair : null);
    String? worn(MascotSlot slot) =>
        slot == MascotSlot.hair ? hair : loadout[slot];
    final dye = loadout[MascotSlot.dye];
    final skin = _skin;
    final shoes = loadout[MascotSlot.footwear];
    final prop = loadout[MascotSlot.accessory];
    var pose = MascotPose.of(loadout[MascotSlot.gesture]);
    if (pose != null && pose.holdsProp && propNeedsPaw(prop)) {
      pose = pose.gripping;
    }
    // The artwork's own face is kept until something changes it.
    final newFace =
        loadout[MascotSlot.expression] != null ||
        loadout[MascotSlot.eyes] != null ||
        skin != null;

    Widget layer(MascotSlot slot, String key, {bool behind = false}) {
      if (slot != MascotSlot.hood) {
        return _vector(
          slot,
          key,
          behind: behind,
          palette: slot == MascotSlot.hair && dye != null
              ? _palette(dye)
              : null,
        );
      }
      // No lowered hood on clothes that never had one.
      if (bare && hasCloth) return const SizedBox.shrink();
      return _vector(
        slot,
        key,
        behind: behind,
        palette: hasCloth
            ? MascotPalette(
                hoodColor(outfit, _palette(outfit)),
                _palette(key).accent,
              )
            : null,
      );
    }

    final room = size * (1 - 2 * _kMascotInset) * (bare ? _kBareScale : 1);
    final side = (size - room) / 2;
    Widget body(List<String> assets, {List<String>? glow}) => _MascotBody(
      baseKey: base,
      palette: _palette(base),
      size: room,
      assets: assets,
      glow: glow ?? assets,
    );
    final blank = [if (newFace) kMascotBlankFaceAsset];

    List<Widget> cloth([ClothPart? part]) {
      if (!hasCloth) return const [];
      final shade = _art(switch (hood) {
        HoodStyle.plain => kMascotPlainShadeAsset,
        _ => kMascotClothShadeAsset,
      });
      final cut = switch (part) {
        null => bare ? MascotRegion.bodyCloth : null,
        ClothPart.armless =>
          bare ? MascotRegion.torso : MascotRegion.armlessShade(hood.cloth!),
        _ => part.path,
      };
      return [
        _vector(MascotSlot.outfit, outfit, cloth: true, part: part),
        cut == null ? shade : ClipPath(clipper: _ArtClipper(cut), child: shade),
      ];
    }

    List<Widget> arms({required bool front}) => [
      if (pose != null)
        for (final (arm, left) in [(pose.left, true), (pose.right, false)])
          if (arm.front == front)
            MascotArm(
              key: ValueKey('mascot-arm-${left ? 'left' : 'right'}'),
              arm: arm,
              left: left,
              size: room,
              skin: skin,
              art: (asset) => body([asset], glow: const []),
              cloth: cloth(
                arm.art == ArmArt.low
                    ? ClothPart.sleeveLow
                    : ClothPart.sleeveHigh,
              ),
            ),
    ];

    Widget tone(List<SkinArea> areas) => skin == null
        ? const SizedBox.shrink()
        : CustomPaint(painter: MascotSkinPainter(skin, areas));
    final paw = [if (pose == null) SkinArea.paw];

    final posed = pose != null;
    return Padding(
      // The feet stay where they are.
      padding: EdgeInsets.fromLTRB(
        side,
        size * (1 - _kMascotInset) - room,
        side,
        size * _kMascotInset,
      ),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          for (final slot in backToFront)
            if (worn(slot) case final key?) layer(slot, key, behind: true),
          if (pose != null)
            CustomPaint(painter: MascotPosePainter(pose, halo: true)),
          switch (hood) {
            HoodStyle.controllers => body([
              posed ? kMascotArmlessAsset : kMascotCutoutAsset,
              ...blank,
            ]),
            HoodStyle.plain => body([
              posed ? kMascotArmlessPlainAsset : kMascotPlainHoodAsset,
              ...blank,
            ]),
            HoodStyle.off => body(
              [posed ? kMascotArmlessBareAsset : kMascotBareBodyAsset],
              glow: [
                posed ? kMascotArmlessBareAsset : kMascotBareBodyAsset,
                kMascotBareHeadAsset,
              ],
            ),
          },
          tone([bare ? SkinArea.body : SkinArea.hooded, ...paw]),
          if (shoes != null) _vector(MascotSlot.footwear, shoes),
          ...cloth(posed ? ClothPart.armless : null),
          ...arms(front: false),
          if (bare) ...[
            body([kMascotBareHeadAsset, ...blank], glow: const []),
            tone(const [SkinArea.head]),
          ],
          if (newFace) _face(),
          for (final slot in front) ...[
            // Arms over the face go on before anything held.
            if (slot == MascotSlot.accessory) ...[
              ...arms(front: true),
              if (pose != null && pose.heart)
                CustomPaint(painter: MascotPosePainter(pose)),
            ],
            if (worn(slot) case final key?) layer(slot, key),
            if (slot == MascotSlot.hair && (newFace || hair != null))
              _face(browsOnly: true),
          ],
        ],
      ),
    );
  }
}

/// One sheet of the artwork, over another one.
Widget _art(String name) => Image.asset(
  name,
  fit: BoxFit.contain,
  filterQuality: FilterQuality.high,
  excludeFromSemantics: true,
  errorBuilder: (_, _, _) => const SizedBox.shrink(),
);

/// Cuts a layer to a part of the artwork.
class _ArtClipper extends CustomClipper<Path> {
  const _ArtClipper(this.part);

  final Path part;

  @override
  Path getClip(Size size) => part.transform(
    Matrix4.diagonal3Values(size.width / 100, size.height / 100, 1).storage,
  );

  @override
  bool shouldReclip(_ArtClipper old) => old.part != part;
}

/// The unmodified artwork for `base_classic`; other `base_*` keys add a soft
/// accent rim glow and a faint tint that never covers the linework.
class _MascotBody extends StatelessWidget {
  const _MascotBody({
    required this.baseKey,
    required this.palette,
    required this.size,
    required this.assets,
    required this.glow,
  });

  final String baseKey;
  final MascotPalette palette;
  final double size;

  /// Drawn on top of each other. The first one is never missing.
  final List<String> assets;

  /// The silhouettes that glow for a tinted base.
  final List<String> glow;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      assets.first,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) =>
          Icon(Icons.face_rounded, size: size * 0.6, color: palette.accent),
    );
    if (assets.length > 1) {
      image = Stack(
        fit: StackFit.expand,
        children: [image, for (final name in assets.skip(1)) _art(name)],
      );
    }
    if (baseKey == 'base_classic') return image;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Rim glow: the silhouette, flooded with the accent, blurred.
        if (glow.isNotEmpty)
          ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: size * 0.035,
              sigmaY: size * 0.035,
            ),
            child: Opacity(
              opacity: 0.75,
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(palette.accent, BlendMode.srcIn),
                child: Stack(
                  fit: StackFit.expand,
                  children: [for (final name in glow) _art(name)],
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
