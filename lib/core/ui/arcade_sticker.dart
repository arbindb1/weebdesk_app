import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

enum ArcadeStickerKind {
  headphones('headphones', Icons.headphones_rounded),
  swords('swords', Icons.sports_martial_arts_rounded),
  crown('crowns', Icons.emoji_events_rounded),
  redFlag('red_flag', Icons.flag_rounded);

  const ArcadeStickerKind(this.file, this.fallbackIcon);

  final String file;
  final IconData fallbackIcon;

  String get asset => 'assets/stickers/$file.jpg';
}

/// Rounded-square manga sticker badge.
class ArcadeSticker extends StatelessWidget {
  const ArcadeSticker(this.kind, {super.key, this.size = 44});

  final ArcadeStickerKind kind;
  final double size;

  static const double _border = 1.5;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final radius = BorderRadius.circular(size * 0.26);

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: t.surface, borderRadius: radius),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: t.ink, width: _border),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Image.asset(
            kind.asset,
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
            errorBuilder: (_, _, _) =>
                Icon(kind.fallbackIcon, size: size * 0.55, color: t.ink),
          ),
        ),
      ),
    );
  }
}
