import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../domain/match_models.dart';
import '../match_style.dart';

/// One finished match: result accent, game, mode, time, opponent, rewards.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.item});

  final MatchHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final meta = gameMeta(item.gameType);
    final color = resultColor(item.result);
    final opp = item.opponent;
    final delta = item.eloDelta;

    return Semantics(
      label:
          '${meta.title}, ${item.result.name}, ${modeLabel(item.mode)}, '
          '${relativeTime(item.playedAt)}, ${item.xpEarned} XP'
          '${delta != null && item.isRanked ? ', Elo ${signed(delta)}' : ''}',
      excludeSemantics: true,
      child: Container(
        margin: EdgeInsets.only(right: t.offset, bottom: 8),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: t.borderRadius,
          border: Border.all(color: t.divider, width: t.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(key: const Key('match-accent'), width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Icon(meta.icon, color: t.ink),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Info(item: item, meta: meta, opp: opp),
                      ),
                      const SizedBox(width: 8),
                      _Rewards(item: item, text: text),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.item, required this.meta, required this.opp});

  final MatchHistoryItem item;
  final ({String title, IconData icon}) meta;
  final MatchOpponent? opp;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          meta.title,
          style: text.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '${modeLabel(item.mode)} · ${relativeTime(item.playedAt)}',
          style: text.labelSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (opp != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Text('vs', style: text.labelSmall),
                const SizedBox(width: 6),
                MascotAvatar(
                  size: 26,
                  circular: true,
                  loadout: opp!.mascotLoadout,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    opp!.displayName,
                    style: text.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards({required this.item, required this.text});

  final MatchHistoryItem item;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final delta = item.eloDelta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (item.isRanked && delta != null)
          _Tag(
            key: const Key('elo-delta'),
            label: '${signed(delta)} Elo',
            color: delta >= 0 ? kWinColor : kLossColor,
            bold: true,
          ),
        if (item.xpEarned > 0) _Tag(label: '+${item.xpEarned} XP'),
        if (item.coinsEarned > 0) _Tag(label: '+${item.coinsEarned} Coins'),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({super.key, required this.label, this.color, this.bold = false});

  final String label;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final fg = color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fg == null ? t.canvas : fg.withValues(alpha: 0.15),
        borderRadius: t.pillRadius,
        border: Border.all(color: fg ?? t.divider),
      ),
      child: Text(
        label,
        style: (bold ? text.labelLarge : text.labelSmall)!.tabular.copyWith(
          color: fg,
        ),
      ),
    );
  }
}
