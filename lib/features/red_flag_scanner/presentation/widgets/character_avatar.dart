import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/scan_character.dart';

/// Square portrait with an initial as the fallback. Fills its parent.
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({super.key, required this.character});

  final ScanCharacter character;

  static ImageProvider? artFor(ScanCharacter character) =>
      character.imageUrl == null
      ? null
      : CachedNetworkImageProvider(character.imageUrl!);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final art = artFor(character);
    final fallback = Center(
      child: Text(
        character.name.characters.take(1).toString().toUpperCase(),
        style: context.arcadeText.titleLarge,
        textScaler: TextScaler.noScaling,
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: t.borderRadius,
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: art == null
          ? fallback
          : Image(
              image: art,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
