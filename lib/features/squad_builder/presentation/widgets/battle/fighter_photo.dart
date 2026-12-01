import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../domain/auction_models.dart';

/// Character art filling its box, with initials when there is none.
class FighterPhoto extends StatelessWidget {
  const FighterPhoto({
    super.key,
    required this.character,
    this.precached = false,
  });

  final AuctionCharacter character;

  /// Paints from the image cache with no fade, for off-screen export.
  final bool precached;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final url = character.imageUrl;
    final initials = character.name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join();
    final fallback = ColoredBox(
      color: t.divider,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(initials, style: context.arcadeText.headlineLarge),
          ),
        ),
      ),
    );

    if (url == null) return fallback;
    if (precached) {
      return Image(
        image: CachedNetworkImageProvider(url),
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}
