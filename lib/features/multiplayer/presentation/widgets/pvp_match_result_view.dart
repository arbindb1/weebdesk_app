import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../mascot/domain/mascot_models.dart';
import '../../../mascot/presentation/widgets/animated_mascot.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../domain/multiplayer_models.dart';
import 'rematch_widgets.dart';
import '../../anime_chain/presentation/widgets/chain_hud.dart' show ChainHearts;
import '../../poster_snipe/domain/poster_snipe_models.dart';

enum PvpOutcome { victory, defeat, draw }

PvpOutcome pvpOutcome(PosterSnipeSettlement? st, int myId) {
  if (st == null) return PvpOutcome.draw;
  final mine = st.players[myId]?.result;
  if (mine == 'win') return PvpOutcome.victory;
  if (mine == 'loss') return PvpOutcome.defeat;
  if (st.isDraw || st.winnerProgressionId == null) return PvpOutcome.draw;
  return st.winnerProgressionId == myId
      ? PvpOutcome.victory
      : PvpOutcome.defeat;
}

/// Post-match settlement shared by the 1v1 modes: banner, VS podium, Elo and
/// rewards, exits.
class PvpMatchResultView extends StatelessWidget {
  const PvpMatchResultView({
    super.key,
    required this.room,
    required this.myId,
    required this.scores,
    required this.settlement,
    required this.accent,
    this.reasonLabel,
    this.livesOf,
    this.footerBadge,
    this.extras = const [],
  });

  final GameRoom room;
  final int myId;
  final Map<int, int> scores;
  final PosterSnipeSettlement? settlement;
  final Color accent;

  /// Contextual chip under the banner (Anime Chain: knockout, turn limit).
  final String? reasonLabel;

  /// Hearts left per progression id; null hides hearts.
  final int? Function(int? id)? livesOf;

  /// Optional stat badge above the rewards (e.g. chain length).
  final String? footerBadge;

  /// Extra mode-specific widgets shown above the rewards card.
  final List<Widget> extras;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final outcome = pvpOutcome(settlement, myId);
    final st = settlement;
    final myWinner = outcome == PvpOutcome.victory;
    final (label, color) = switch (outcome) {
      PvpOutcome.victory => ('VICTORY', ArcadePalette.blindRank),
      PvpOutcome.defeat => ('DEFEAT', ArcadePalette.redFlag),
      PvpOutcome.draw => ('DRAW', ArcadePalette.dailyDrop),
    };
    String? forfeitNote;
    if (st != null && st.isForfeit) {
      forfeitNote = myWinner ? 'Opponent Forfeited' : 'Match Forfeited';
    }
    forfeitNote ??= reasonLabel;
    final me = room.me;
    final opp = room.opponent;
    int scoreOf(GameRoomPlayer? p) =>
        scores[p?.progressionId] ?? st?.players[p?.progressionId]?.score ?? 0;

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, t.gutter),
      children: [
        RematchBanner(code: room.code),
        _Banner(label: label, color: color, sub: forfeitNote),
        const SizedBox(height: 16),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: _PodiumCard(
                player: me,
                score: scoreOf(me),
                lives: livesOf?.call(me?.progressionId),
                winner: myWinner,
                decided: outcome != PvpOutcome.draw,
                accent: accent,
              ),
            ),
            Text(
              'VS',
              style: text.titleMedium!.copyWith(
                color: t.inkMuted,
                fontWeight: FontWeight.w900,
              ),
            ),
            Expanded(
              child: _PodiumCard(
                player: opp,
                score: scoreOf(opp),
                lives: livesOf?.call(opp?.progressionId),
                winner: outcome == PvpOutcome.defeat,
                decided: outcome != PvpOutcome.draw,
                accent: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (footerBadge != null) ...[
          Center(
            child: _Pill(label: footerBadge!, color: t.malClash, bold: true),
          ),
          const SizedBox(height: 12),
        ],
        for (final w in extras) ...[w, const SizedBox(height: 12)],
        _RewardsCard(isRanked: room.isRanked, mine: st?.players[myId]),
        const SizedBox(height: 20),
        RematchButton(code: room.code, isRanked: room.isRanked),
        const SizedBox(height: 10),
        ArcadeButton(
          label: 'Back to Multiplayer Hub',
          icon: Icons.home_rounded,
          accent: accent,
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
  const _Banner({required this.label, required this.color, this.sub});

  final String label;
  final Color color;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Column(
      spacing: 6,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: t.borderRadius,
            border: t.outline,
            boxShadow: t.hardShadow,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: text.headlineMedium!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        if (sub != null) _Pill(label: sub!, color: t.surface),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.bold = false});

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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          label,
          style: context.arcadeText.labelLarge!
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

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({
    required this.player,
    required this.score,
    required this.winner,
    required this.decided,
    required this.accent,
    this.lives,
  });

  final GameRoomPlayer? player;
  final int score;
  final bool winner;

  /// False on a draw: both keep their own face.
  final bool decided;
  final Color accent;
  final int? lives;

  /// The winner performs a special move, the loser takes it badly.
  Widget _mascot(MascotLoadout own) {
    const size = 64.0;
    if (!decided) return MascotAvatar(loadout: own, size: size);
    if (!winner) {
      return MascotAvatar(
        loadout: own.feeling('expr_tears', 'pose_shy'),
        size: size,
      );
    }
    final look = own
        .feeling('expr_joy', 'pose_cheer')
        .withSlot(MascotSlot.move, own[MascotSlot.move] ?? 'move_hero_jump');
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          MascotAvatar(
            loadout: look,
            size: size,
            parts: const {MascotPart.background, MascotPart.frame},
          ),
          AnimatedMascot(
            loadout: look,
            size: size,
            idles: false,
            playsAtStart: true,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: winner ? accent : t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          SizedBox(
            height: 22,
            child: winner
                ? const Icon(
                    Icons.workspace_premium_rounded,
                    color: ArcadePalette.connections,
                  )
                : null,
          ),
          if (player != null) _mascot(player!.mascotLoadout),
          Text(
            player?.displayName ?? '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelLarge!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: score),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              '$v',
              style: text.headlineSmall!
                  .copyWith(color: t.ink, fontWeight: FontWeight.w900)
                  .tabular,
            ),
          ),
          if (lives != null) ChainHearts(lives: lives!, size: 18),
        ],
      ),
    );
  }
}

class _RewardsCard extends StatelessWidget {
  const _RewardsCard({required this.isRanked, required this.mine});

  final bool isRanked;
  final PosterSnipeSettlementPlayer? mine;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final m = mine;
    Widget elo;
    if (!isRanked) {
      elo = _Pill(label: 'Unranked Friendly Duel', color: t.surface);
    } else if (m == null || m.eloBefore == null || m.eloAfter == null) {
      elo = Text(
        'Elo updating…',
        style: text.bodyMedium!.copyWith(color: t.inkMuted),
      );
    } else {
      final up = m.eloDelta >= 0;
      elo = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: m.eloBefore!, end: m.eloAfter!),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              '$v',
              style: text.displaySmall!
                  .copyWith(color: t.ink, fontWeight: FontWeight.w900)
                  .tabular,
            ),
          ),
          _Pill(
            label: '${up ? '+' : ''}${m.eloDelta} ELO',
            color: up ? ArcadePalette.blindRank : ArcadePalette.redFlag,
            bold: true,
          ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        spacing: 12,
        children: [
          elo,
          if (m != null)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _Pill(label: '+${m.xpEarned} XP', color: t.malClash),
                _Pill(label: '+${m.coinsEarned} Coins', color: t.dailyDrop),
              ],
            ),
        ],
      ),
    );
  }
}
