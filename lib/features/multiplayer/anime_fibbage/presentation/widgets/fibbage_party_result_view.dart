import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../domain/anime_fibbage_models.dart';
import 'fibbage_common.dart';
import '../../../presentation/widgets/rematch_widgets.dart';

/// Party podium, standings, superlative awards and rewards.
class FibbagePartyResultView extends StatelessWidget {
  const FibbagePartyResultView({super.key, required this.s});

  final FibbageMatchState s;

  List<FibbageStanding> _standings() {
    final st = s.settlement?.standings ?? const [];
    if (st.isNotEmpty) return st;
    final ids = s.scores.keys.toList()
      ..sort((a, b) => (s.scores[b] ?? 0) - (s.scores[a] ?? 0));
    return [
      for (var i = 0; i < ids.length; i++)
        FibbageStanding(
          rank: i + 1,
          progressionId: ids[i],
          score: s.scores[ids[i]] ?? 0,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final st = s.settlement;
    final standings = _standings();
    final top = standings.take(3).toList();
    final rest = standings.skip(3).toList();
    final mine = st?.standingOf(s.myId);
    final awards = st?.awards;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, t.gutter),
      children: [
        if (s.room != null) RematchBanner(code: s.room!.code),
        _Banner(endedEarly: st?.endedEarly ?? false),
        const SizedBox(height: 16),
        _Podium(s: s, top: top),
        const SizedBox(height: 16),
        if (standings.length > 3 || st != null)
          for (final row in (rest.isEmpty ? <FibbageStanding>[] : rest)) ...[
            _StandingRow(s: s, row: row),
            const SizedBox(height: 8),
          ],
        if (awards != null && !awards.isEmpty) ...[
          _Awards(s: s, awards: awards),
          const SizedBox(height: 16),
        ],
        _Rewards(xp: mine?.xpEarned ?? 0, coins: mine?.coinsEarned ?? 0),
        const SizedBox(height: 20),
        if (s.room != null) ...[
          RematchButton(code: s.room!.code, isRanked: s.room!.isRanked),
          const SizedBox(height: 10),
        ],
        ArcadeButton(
          label: 'Back to Multiplayer Hub',
          icon: Icons.home_rounded,
          accent: t.malClash,
          onPressed: () => context.go('/arcade/multiplayer'),
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          label: 'Match History',
          icon: Icons.history_rounded,
          accent: t.surface,
          variant: ArcadeButtonVariant.outline,
          onPressed: () => context.push('/passport/matches'),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.endedEarly});

  final bool endedEarly;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Column(
      spacing: 6,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: t.dailyDrop,
            borderRadius: t.borderRadius,
            border: t.outline,
            boxShadow: t.hardShadow,
          ),
          child: Text(
            'PARTY COMPLETE!',
            textAlign: TextAlign.center,
            style: context.arcadeText.headlineMedium!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        if (endedEarly)
          FibbagePill(
            label: 'Ended early — fewer than 2 players left',
            color: t.surface,
            bold: false,
          ),
      ],
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.s, required this.top});

  final FibbageMatchState s;
  final List<FibbageStanding> top;

  @override
  Widget build(BuildContext context) {
    // Visual order: 2nd, 1st, 3rd.
    final order = <int>[
      if (top.length > 1) 1,
      if (top.isNotEmpty) 0,
      if (top.length > 2) 2,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        for (final i in order)
          Expanded(
            child: _PodiumCard(s: s, row: top[i], place: top[i].rank),
          ),
      ],
    );
  }
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({required this.s, required this.row, required this.place});

  final FibbageMatchState s;
  final FibbageStanding row;
  final int place;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final p = s.playerById(row.progressionId);
    final first = place == 1;
    final medal = switch (place) {
      1 => ArcadePalette.dailyDrop,
      2 => const Color(0xFFD5DAE3),
      _ => const Color(0xFFE0A877),
    };
    return Container(
      padding: EdgeInsets.symmetric(vertical: first ? 14 : 10, horizontal: 6),
      decoration: BoxDecoration(
        color: medal,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(
            first
                ? Icons.workspace_premium_rounded
                : Icons.military_tech_rounded,
            color: t.ink,
            size: first ? 28 : 22,
          ),
          if (p != null)
            MascotAvatar(
              loadout: p.mascotLoadout,
              size: first ? 64 : 52,
              circular: true,
            ),
          Text(
            p?.displayName ?? 'Player',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelLarge!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            fibbagePoints(row.score),
            style: text.titleMedium!
                .copyWith(color: t.ink, fontWeight: FontWeight.w900)
                .tabular,
          ),
          Text('#$place', style: text.labelSmall!.copyWith(color: t.ink)),
        ],
      ),
    );
  }
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({required this.s, required this.row});

  final FibbageMatchState s;
  final FibbageStanding row;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final p = s.playerById(row.progressionId);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        spacing: 8,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#${row.rank}',
              style: text.labelLarge!
                  .copyWith(color: t.ink, fontWeight: FontWeight.w900)
                  .tabular,
            ),
          ),
          if (p != null)
            MascotAvatar(loadout: p.mascotLoadout, size: 32, circular: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p?.displayName ?? 'Player',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${row.truthsFound} truths · fooled ${row.playersFooled}',
                  style: text.labelSmall!.copyWith(color: t.inkMuted),
                ),
              ],
            ),
          ),
          Text(
            fibbagePoints(row.score),
            style: text.titleSmall!
                .copyWith(color: t.ink, fontWeight: FontWeight.w900)
                .tabular,
          ),
        ],
      ),
    );
  }
}

class _Awards extends StatelessWidget {
  const _Awards({required this.s, required this.awards});

  final FibbageMatchState s;
  final FibbageAwards awards;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final items = <Widget>[
      if (awards.masterLiar != null)
        _AwardCard(
          s: s,
          emoji: '🎭',
          title: 'Master Liar',
          detail: 'Fooled ${awards.masterLiar!.count} players',
          award: awards.masterLiar!,
          color: ArcadePalette.tierList,
        ),
      if (awards.truthSeeker != null)
        _AwardCard(
          s: s,
          emoji: '🔍',
          title: 'Truth Seeker',
          detail: 'Found ${awards.truthSeeker!.count} truths',
          award: awards.truthSeeker!,
          color: ArcadePalette.blindRank,
        ),
      if (awards.mostGullible != null)
        _AwardCard(
          s: s,
          emoji: '🤡',
          title: 'Most Gullible',
          detail: 'Fooled ${awards.mostGullible!.count} times',
          award: awards.mostGullible!,
          color: t.redFlag,
        ),
    ];
    return Column(spacing: 8, children: items);
  }
}

class _AwardCard extends StatelessWidget {
  const _AwardCard({
    required this.s,
    required this.emoji,
    required this.title,
    required this.detail,
    required this.award,
    required this.color,
  });

  final FibbageMatchState s;
  final String emoji;
  final String title;
  final String detail;
  final FibbageAward award;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      child: Row(
        spacing: 10,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(detail, style: text.labelMedium!.copyWith(color: t.ink)),
              ],
            ),
          ),
          FibbagePlayerChip(
            player: s.playerById(award.progressionId),
            size: 30,
            showName: true,
          ),
        ],
      ),
    );
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards({required this.xp, required this.coins});

  final int xp;
  final int coins;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        spacing: 10,
        children: [
          FibbagePill(label: 'Unranked Party Mode', color: t.surface),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FibbagePill(
                label: '+${fibbagePoints(xp)} XP',
                color: t.malClash,
                icon: Icons.bolt_rounded,
              ),
              FibbagePill(
                label: '+${fibbagePoints(coins)} Coins',
                color: t.dailyDrop,
                icon: Icons.monetization_on_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
