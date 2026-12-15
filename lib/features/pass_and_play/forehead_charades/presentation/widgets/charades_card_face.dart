import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/dual_anime_title.dart';
import '../../domain/charades_card.dart';

/// Huge auto-scaled label over a faint picture.
class CharadesCardFace extends StatelessWidget {
  const CharadesCardFace(this.card, {super.key});

  final CharadesCard card;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final url = card.imageUrl;
    final subtitle = card.subtitle;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (url != null && url.isNotEmpty)
          Opacity(
            // Faint enough that ink text stays fully legible on top.
            opacity: 0.16,
            child: CachedNetworkImage(
              key: ValueKey(url),
              imageUrl: url,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(40, 80, 40, 56),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    // Wraps at the card's width, then scales to fill it.
                    builder: (context, box) => FittedBox(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: box.maxWidth),
                        child: Text(
                          card.label,
                          textAlign: TextAlign.center,
                          style: text.displayLarge!.copyWith(fontSize: 96),
                        ),
                      ),
                    ),
                  ),
                ),
                if (secondaryAnimeTitle(card.label, card.japanese)
                    case final jp?)
                  Text(
                    jp,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineSmall,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
