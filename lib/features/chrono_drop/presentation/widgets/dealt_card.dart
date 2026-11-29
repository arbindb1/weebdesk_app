import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/chrono_anime.dart';
import 'chrono_thumb.dart';

/// The card waiting to be dropped. When [correct] is set it flips to show
/// the release year on a green (right) or red (wrong) face, with a label.
class DealtCard extends StatelessWidget {
  const DealtCard({super.key, required this.anime, this.correct});

  static const Duration flipDuration = Duration(milliseconds: 420);

  final ChronoAnime anime;
  final bool? correct;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final front = _Face(anime: anime);

    return TweenAnimationBuilder<double>(
      // A new card starts face up instead of flipping back.
      key: ValueKey(anime.id),
      tween: Tween(end: correct == null ? 0 : 1),
      duration: reduceMotion ? Duration.zero : flipDuration,
      curve: Curves.easeInOut,
      builder: (context, v, _) {
        final back = v >= 0.5;
        // Past halfway the back face is rotated the other way, so its text
        // is never mirrored.
        final angle = back ? (v - 1) * pi : v * pi;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(angle),
          child: back ? _Face(anime: anime, correct: correct) : front,
        );
      },
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.anime, this.correct});

  final ChronoAnime anime;
  final bool? correct;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final revealed = correct != null;

    return Container(
      key: Key(revealed ? 'chrono-card-back' : 'chrono-card-front'),
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: switch (correct) {
          true => t.blindRank,
          false => t.redFlag,
          null => t.surface,
        },
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Row(
        children: [
          ChronoThumb(anime: anime),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anime.title,
                  style: text.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: revealed
                      ? Row(
                          children: [
                            Icon(
                              correct!
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: t.ink,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${correct! ? 'RIGHT' : 'WRONG'} · '
                              '${anime.released.toUpperCase()}',
                              style: text.titleLarge!.tabular,
                            ),
                          ],
                        )
                      : Text('WHEN DID IT AIR?', style: text.titleLarge),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
