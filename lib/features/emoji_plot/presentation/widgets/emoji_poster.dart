import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// 2:3 outlined answer poster. Offline rounds and failed loads get a lettered
/// stand-in.
class EmojiPoster extends StatelessWidget {
  const EmojiPoster({super.key, this.url, this.title});

  final String? url;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final url = this.url;
    final fallback = _LetteredPoster(title: title);

    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Semantics(
        image: true,
        label: 'Anime poster',
        child: Container(
          key: const Key('emoji-poster'),
          foregroundDecoration: BoxDecoration(
            borderRadius: t.borderRadius,
            border: t.outline,
          ),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.borderRadius,
          ),
          clipBehavior: Clip.antiAlias,
          child: url == null
              ? fallback
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (context, _) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _LetteredPoster extends StatelessWidget {
  const _LetteredPoster({this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.arcade.emojiPlot,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 140,
              child: Text(
                (title ?? '?').toUpperCase(),
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: context.arcadeText.headlineLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
