import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/anime_fibbage_models.dart';
import 'fibbage_common.dart';

/// "Who Fooled Whom?": the truth, every bluff, who fell for what.
class FibbageRevealView extends StatelessWidget {
  const FibbageRevealView({super.key, required this.s});

  final FibbageMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final r = s.lastReveal;
    if (r == null) return const Center(child: CircularProgressIndicator());
    final truthPts = r.isFinalRound ? 2000 : 1000;
    final truth = r.truth;
    final lies = [...r.lies]
      ..sort(
        (a, b) => b.voterProgressionIds.length - a.voterProgressionIds.length,
      );
    final mine = r.roundDeltas[s.myId];
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 8),
            children: [
              _TruthBanner(text: r.truthText, points: truthPts),
              const SizedBox(height: 12),
              if (truth != null) ...[
                _RevealCard(
                  s: s,
                  choice: truth,
                  isTruth: true,
                  pointsEach: r.roundDeltas.values
                      .map((d) => d.truthPoints)
                      .fold(0, (a, b) => a > b ? a : b)
                      .clamp(truthPts, 1 << 30),
                  delta: null,
                ),
                const SizedBox(height: 10),
              ],
              for (final c in lies) ...[
                _RevealCard(
                  s: s,
                  choice: c,
                  isTruth: false,
                  pointsEach: 0,
                  delta: c.authorProgressionId == null
                      ? null
                      : r.roundDeltas[c.authorProgressionId],
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, t.gutter),
          child: _MySummary(delta: mine?.totalDelta ?? 0, text: text),
        ),
      ],
    );
  }
}

class _TruthBanner extends StatelessWidget {
  const _TruthBanner({required this.text, required this.points});

  final String text;
  final int points;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ArcadePalette.blindRank,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        spacing: 4,
        children: [
          Text(
            'THE TRUTH',
            style: context.arcadeText.labelLarge!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.arcadeText.titleLarge!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          FibbagePill(label: '+${fibbagePoints(points)}', color: t.surface),
        ],
      ),
    );
  }
}

class _RevealCard extends StatelessWidget {
  const _RevealCard({
    required this.s,
    required this.choice,
    required this.isTruth,
    required this.pointsEach,
    required this.delta,
  });

  final FibbageMatchState s;
  final FibbageChoice choice;
  final bool isTruth;
  final int pointsEach;
  final FibbageRoundDelta? delta;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final voters = choice.voterProgressionIds;
    final author = choice.authorProgressionId;
    final house = choice.isAutoFilled == true || author == null;
    final fooled = !isTruth && voters.isNotEmpty;
    final foolPts = delta?.foolPoints ?? 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: Border.all(
          color: isTruth ? ArcadePalette.blindRank : t.ink,
          width: isTruth ? 4 : t.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  choice.text,
                  style: text.titleMedium!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isTruth)
                const FibbagePill(
                  label: '✓ THE TRUTH',
                  color: ArcadePalette.blindRank,
                ),
            ],
          ),
          if (!isTruth)
            Row(
              spacing: 6,
              children: [
                Text(
                  house ? 'House Decoy' : 'Bluff by',
                  style: text.labelMedium!.copyWith(color: t.inkMuted),
                ),
                if (!house)
                  Flexible(
                    child: FibbagePlayerChip(
                      player: s.playerById(author),
                      showName: true,
                    ),
                  ),
              ],
            ),
          if (voters.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final id in voters)
                  FibbagePlayerChip(player: s.playerById(id)),
                if (isTruth)
                  FibbagePill(
                    label: '+${fibbagePoints(pointsEach)}',
                    color: ArcadePalette.blindRank,
                  ),
                if (fooled)
                  FibbagePill(
                    label: foolPts > 0
                        ? '+${fibbagePoints(foolPts)} FOOLED ${voters.length}!'
                        : 'FOOLED ${voters.length}!',
                    color: s.isFinalRound
                        ? ArcadePalette.tierList
                        : ArcadePalette.connections,
                  ),
              ],
            )
          else
            Text(
              isTruth ? 'Nobody found it!' : 'Nobody fell for it',
              style: text.labelMedium!.copyWith(color: t.inkMuted),
            ),
        ],
      ),
    );
  }
}

class _MySummary extends StatelessWidget {
  const _MySummary({required this.delta, required this.text});

  final int delta;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final gained = delta > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: gained ? ArcadePalette.blindRank : t.redFlag,
        borderRadius: t.pillRadius,
        border: t.outline,
      ),
      child: Text(
        gained
            ? '+${fibbagePoints(delta)} pts this round!'
            : '+0 pts — Fooled!',
        textAlign: TextAlign.center,
        style: text.titleMedium!
            .copyWith(color: t.ink, fontWeight: FontWeight.w900)
            .tabular,
      ),
    );
  }
}
