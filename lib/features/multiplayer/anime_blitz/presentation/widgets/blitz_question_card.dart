import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/domain/poster_snipe_models.dart';
import '../../domain/anime_blitz_models.dart';

String _fmt(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// Category badge, prompt, optional thumbnail, and the reveal callout.
class BlitzQuestionCard extends StatelessWidget {
  const BlitzQuestionCard({super.key, required this.s});

  final AnimeBlitzMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final round = s.activeRound;
    if (round == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final x2 = round.isDoublePoints;
    final reveal = s.phase == PosterSnipePhase.roundReveal
        ? s.lastReveal
        : null;
    final hasImage = round.imageUrl != null;

    final prompt = Text(
      round.prompt,
      maxLines: 5,
      overflow: TextOverflow.ellipsis,
      textAlign: hasImage ? TextAlign.start : TextAlign.center,
      style: text.titleLarge!.copyWith(
        color: t.ink,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: x2 ? const Color(0xFFFFF3C4) : t.surface,
        borderRadius: t.borderRadius,
        border: Border.all(
          color: x2 ? ArcadePalette.arena : t.ink,
          width: x2 ? 3 : t.borderWidth,
        ),
        boxShadow: x2
            ? [
                BoxShadow(
                  color: ArcadePalette.arena.withValues(alpha: 0.55),
                  blurRadius: 14,
                ),
              ]
            : t.hardShadow,
      ),
      child: Column(
        children: [
          Row(
            spacing: 8,
            children: [
              _Tag(label: round.badgeLabel.toUpperCase(), color: t.malClash),
              if (x2)
                const _Tag(
                  label: '⚡ 2X FINAL BLITZ',
                  color: ArcadePalette.arena,
                ),
            ],
          ),
          Expanded(
            child: Center(
              child: hasImage
                  ? Row(
                      spacing: 12,
                      children: [
                        _Thumb(url: round.imageUrl!),
                        Expanded(child: prompt),
                      ],
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: prompt,
                    ),
            ),
          ),
          SizedBox(
            height: 30,
            child: reveal == null
                ? null
                : _RevealCallout(s: s, reveal: reveal, x2: x2),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Flexible(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: t.pillRadius,
          border: Border.all(color: t.ink, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelSmall!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: 64,
      height: 88,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.ink, width: 2),
        color: t.surface,
      ),
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        fadeInDuration: Duration.zero,
        errorWidget: (_, _, _) =>
            Icon(Icons.image_not_supported_rounded, color: t.inkMuted),
      ),
    );
  }
}

class _RevealCallout extends StatelessWidget {
  const _RevealCallout({
    required this.s,
    required this.reveal,
    required this.x2,
  });

  final AnimeBlitzMatchState s;
  final AnimeBlitzReveal reveal;
  final bool x2;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final my = reveal.answers[s.myId];
    final oppId = s.room?.opponent?.progressionId;
    final opp = reveal.answers[oppId];
    final gained = my != null && my.isCorrect && my.pointsEarned > 0;
    final pts = gained
        ? '+${_fmt(my.pointsEarned)}${x2 ? ' (2X!)' : ''}'
        : 'MISS / TIME UP';
    final myFirst = my?.isFirstStrike ?? false;
    final oppFirst =
        !myFirst &&
        (opp?.isFirstStrike ?? false) &&
        reveal.firstStrikeProgressionId != s.myId;
    final bonus = x2 ? 300 : 150;
    final mt = my?.responseMs;
    final ot = opp?.responseMs;
    final times = mt != null && ot != null
        ? '${(mt / 1000).toStringAsFixed(1)}s vs ${(ot / 1000).toStringAsFixed(1)}s'
        : null;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        spacing: 6,
        children: [
          _Chip(
            label: pts,
            color: gained ? ArcadePalette.blindRank : ArcadePalette.redFlag,
            bold: true,
          ),
          if (myFirst)
            _Chip(
              label: '⚡ FIRST STRIKE +$bonus',
              color: ArcadePalette.dailyDrop,
              bold: true,
            )
          else if (oppFirst)
            _Chip(label: 'Opponent First Strike', color: t.surface),
          if (times != null) _Chip(label: times, color: t.surface),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color, this.bold = false});

  final String label;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          label,
          style: context.arcadeText.labelMedium!
              .copyWith(
                color: t.ink,
                fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              )
              .tabular,
        ),
      ),
    );
  }
}
