import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/character_matcher.dart';

/// Matched character portrait in an ink-outlined frame. Falls back to the
/// character's initial on [AnimeTwin.accent] when the image is unreachable.
class TwinPhoto extends StatelessWidget {
  const TwinPhoto({
    super.key,
    required this.twin,
    required this.width,
    required this.height,
  });

  final AnimeTwin twin;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final fallback = ColoredBox(
      color: twin.accent,
      child: Center(
        child: Text(
          twin.name.characters.first,
          style: context.arcadeText.displayMedium,
        ),
      ),
    );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: twin.accent,
        borderRadius: BorderRadius.circular(t.radius - 4),
        border: Border.all(color: t.ink, width: t.borderWidth),
        boxShadow: t.hardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: CachedNetworkImage(
        imageUrl: twin.imageUrl,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
        fadeInDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
      ),
    );
  }
}
