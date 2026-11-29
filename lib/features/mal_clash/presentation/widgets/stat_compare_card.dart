import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/clash_round.dart';
import '../clash_colors.dart';
import 'stat_value.dart';

/// One full-bleed half of the split: cover art, title, and either the stat
/// [value] or the [actions] to guess it.
class StatCompareCard extends StatelessWidget {
  const StatCompareCard({
    super.key,
    required this.anime,
    required this.stat,
    this.value,
    this.correct,
    this.actions,
    this.padding = EdgeInsets.zero,
  });

  final ClashAnime anime;
  final ClashStat stat;

  /// `null` keeps the stat hidden.
  final num? value;

  /// Verdict for the guessed half; tints and labels it.
  final bool? correct;
  final Widget? actions;

  /// Keeps content clear of the VS badge.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final verdict = switch (correct) {
      true => t.clashCorrect,
      false => t.clashWrong,
      null => null,
    };

    return Stack(
      fit: StackFit.expand,
      children: [
        _Cover(url: anime.imageUrl),
        // Scrim keeps text readable over any art.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                t.surface.withValues(alpha: 0.2),
                t.surface.withValues(alpha: 0.94),
              ],
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: verdict?.withValues(alpha: 0.22),
            border: verdict == null
                ? null
                : Border.all(color: verdict, width: 4),
          ),
        ),
        Padding(
          padding: padding + EdgeInsets.symmetric(horizontal: t.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _Info(this)),
              if (actions != null) ...[const SizedBox(height: 8), actions!],
            ],
          ),
        ),
      ],
    );
  }
}

/// Title, verdict, and stat; shrinks as a block on short screens.
class _Info extends StatelessWidget {
  const _Info(this.card);

  final StatCompareCard card;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final correct = card.correct;
    final verdict = correct == true ? t.clashCorrect : t.clashWrong;

    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: SizedBox(
          width: constraints.maxWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (correct != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      correct ? Icons.check_circle : Icons.cancel,
                      color: verdict,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      correct ? 'CORRECT' : 'WRONG',
                      style: text.labelLarge!.copyWith(color: verdict),
                    ),
                  ],
                ),
              Text(
                card.anime.title.toUpperCase(),
                style: text.headlineSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              StatValue(stat: card.stat, value: card.value),
              Text(card.stat.label.toUpperCase(), style: text.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final fallback = ColoredBox(
      color: t.surface,
      child: Icon(Icons.image_not_supported_outlined, color: t.inkMuted),
    );
    final url = this.url;
    if (url == null) return fallback;

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      // Cover art is portrait; keep faces in the wide crop.
      alignment: const Alignment(0, -0.4),
      placeholder: (_, _) => ColoredBox(color: t.surface),
      errorWidget: (_, _, _) => fallback,
    );
  }
}
