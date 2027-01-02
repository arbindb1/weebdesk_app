import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../mascot/domain/mascot_models.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../progression/domain/player_progression.dart';
import '../../../progression/presentation/match_reward_banner.dart';
import '../../domain/seal_game.dart';
import 'seal_style.dart';

/// The rules, before the first wave.
class SealIntro extends StatelessWidget {
  const SealIntro({
    super.key,
    required this.loadout,
    required this.best,
    required this.onStart,
  });

  final MascotLoadout loadout;
  final int best;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, 12),
            children: [
              Center(
                child: MascotAvatar(
                  loadout: loadout.feeling('expr_determined', 'pose_battle'),
                  size: 150,
                ),
              ),
              const SizedBox(height: 12),
              ArcadeTile(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    for (final (seal, line) in const [
                      (Seal.moon, 'Watch the chain of seals.'),
                      (
                        Seal.bolt,
                        'Cast it back before time runs out. Fast is a critical hit.',
                      ),
                      (
                        Seal.fire,
                        'Some foes mirror the chain or hide its colours.',
                      ),
                      (
                        Seal.water,
                        'A boss every 4th wave. Beat it and pick a perk.',
                      ),
                    ])
                      Row(
                        spacing: 10,
                        children: [
                          SealStone(seal: seal, size: 32),
                          Expanded(child: Text(line, style: text.bodyMedium)),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, 12),
          child: ArcadeButton(
            key: const Key('seal-start'),
            label: best > 0 ? 'Fight! (best $best)' : 'Fight!',
            icon: Icons.auto_awesome_rounded,
            accent: t.groupPurple,
            onPressed: onStart,
          ),
        ),
      ],
    );
  }
}

/// Three perks to choose from after a boss.
class PerkPicker extends StatelessWidget {
  const PerkPicker({super.key, required this.perks, required this.onPick});

  final List<Perk> perks;
  final ValueChanged<Perk> onPick;

  static IconData _icon(Perk p) => switch (p) {
    Perk.heart => Icons.favorite_rounded,
    Perk.focus => Icons.visibility_rounded,
    Perk.tempo => Icons.hourglass_bottom_rounded,
    Perk.ward => Icons.shield_rounded,
    Perk.power => Icons.local_fire_department_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 16, t.gutter, 24),
      children: [
        Text(
          'Boss down! Pick a perk',
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        const SizedBox(height: 16),
        for (final p in perks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ArcadeTile(
              key: Key('perk-${p.name}'),
              filled: true,
              accent: t.groupYellow,
              semanticLabel: '${p.label}. ${p.detail}',
              onTap: () => onPick(p),
              child: Row(
                spacing: 12,
                children: [
                  Icon(_icon(p), size: 30, color: t.ink),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.label, style: text.titleMedium),
                        Text(p.detail, style: text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Final score, the reward and the way on.
class SealResult extends StatelessWidget {
  const SealResult({
    super.key,
    required this.game,
    required this.loadout,
    required this.best,
    required this.newBest,
    required this.reward,
    required this.onAgain,
  });

  final SealGame game;
  final MascotLoadout loadout;
  final int best;
  final bool newBest;

  /// Null until the server answers, and while offline.
  final RecordMatchResult? reward;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final reward = this.reward;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, 24),
      children: [
        Center(
          child: MascotAvatar(
            loadout: newBest
                ? loadout.feeling('expr_starry', 'pose_cheer')
                : loadout.feeling('expr_dizzy'),
            size: 140,
          ),
        ),
        Text(
          newBest ? 'NEW BEST!' : 'KNOCKED OUT',
          textAlign: TextAlign.center,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 8,
          children: [
            _stat(context, 'SCORE', '${game.score}'),
            _stat(context, 'WAVE', '${game.wave}'),
            _stat(context, 'COMBO', '${game.bestCombo}'),
            _stat(context, 'BEST', '$best'),
          ],
        ),
        if (reward != null) ...[
          const SizedBox(height: 12),
          MatchRewardBanner(
            award: reward.awarded,
            progression: reward.progression,
          ),
        ],
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('play-again'),
          label: 'Fight Again',
          icon: Icons.replay_rounded,
          accent: t.groupPurple,
          onPressed: onAgain,
        ),
        const SizedBox(height: 10),
        NextGameButton(current: ArcadeMode.sealClash, accent: t.dailyDrop),
      ],
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    final t = context.arcade;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(12),
          border: t.outline,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(value, style: context.arcadeText.titleLarge!.tabular),
              Text(label, style: context.arcadeText.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}
