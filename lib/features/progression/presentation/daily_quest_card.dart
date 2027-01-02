import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/ui/arcade_pressable.dart';
import '../../../core/ui/arcade_tile.dart';
import '../application/progression_controller.dart';
import '../domain/daily_quests.dart';

/// Where a quest's "Go" button leads. Keys are server source names.
const Map<String, String> _questRoutes = {
  'poster_snipe': '/arcade/poster-snipe',
  'guild_gatekeeper': '/arcade/gatekeeper',
  'anime_blitz': '/arcade/blitz',
  'blind_rank': '/arcade/blind-rank',
  'seal_clash': '/arcade/seal-clash',
};

/// Today's three quests with progress, coin claims and the all-clear bonus.
class DailyQuestCard extends ConsumerStatefulWidget {
  const DailyQuestCard({super.key, required this.quests, required this.onPlay});

  final DailyQuests quests;
  final ValueChanged<String> onPlay;

  @override
  ConsumerState<DailyQuestCard> createState() => _DailyQuestCardState();
}

class _DailyQuestCardState extends ConsumerState<DailyQuestCard> {
  /// Key of the claim in flight.
  String? _claiming;

  Future<void> _claim(String key) async {
    if (_claiming != null) return;
    setState(() => _claiming = key);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(progressionControllerProvider.notifier)
        .claimQuest(key);
    if (!mounted) return;
    setState(() => _claiming = null);
    if (result.error == null && result.coins > 0) {
      playArcadeSfx(context, ArcadeSound.win);
      HapticFeedback.mediumImpact();
    }
    final message =
        result.error ?? (result.coins > 0 ? '+${result.coins} coins!' : null);
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final q = widget.quests;

    return ArcadeTile(
      key: const Key('daily-quests'),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Daily Quests', style: text.titleLarge)),
              Text(
                '${q.doneCount}/${q.quests.length}',
                style: text.labelLarge!.tabular,
              ),
            ],
          ),
          for (final quest in q.quests)
            _QuestRow(
              title: quest.title,
              progress: quest.progress,
              target: quest.target,
              coins: quest.coins,
              claimed: quest.claimed,
              buttonKey: Key('quest-${quest.key}'),
              onClaim: quest.claimable ? () => _claim(quest.key) : null,
              onPlay: switch (_questRoutes[quest.source]) {
                final route? when !quest.completed => () => widget.onPlay(
                  route,
                ),
                _ => null,
              },
            ),
          Divider(color: t.divider, height: 12, thickness: 2),
          _QuestRow(
            title: 'Clear all three',
            progress: q.doneCount,
            target: q.quests.length,
            coins: q.bonusCoins,
            claimed: q.bonusClaimed,
            buttonKey: const Key('quest-all_clear'),
            onClaim: q.bonusClaimable
                ? () => _claim(DailyQuests.bonusKey)
                : null,
          ),
        ],
      ),
    );
  }
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({
    required this.title,
    required this.progress,
    required this.target,
    required this.coins,
    required this.claimed,
    required this.buttonKey,
    this.onClaim,
    this.onPlay,
  });

  final String title;
  final int progress;
  final int target;
  final int coins;
  final bool claimed;
  final Key buttonKey;
  final VoidCallback? onClaim;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(title, style: text.bodyMedium, maxLines: 2),
                ClipRRect(
                  borderRadius: t.pillRadius,
                  child: LinearProgressIndicator(
                    value: target == 0 ? 0 : progress / target,
                    minHeight: 8,
                    color: t.blindRank,
                    backgroundColor: t.divider,
                    semanticsLabel: '$progress of $target',
                  ),
                ),
              ],
            ),
          ),
          _action(context),
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    final t = context.arcade;
    if (claimed) {
      return SizedBox(
        width: 48,
        child: Icon(
          Icons.check_circle_rounded,
          key: buttonKey,
          color: t.ink,
          semanticLabel: 'Claimed',
        ),
      );
    }
    final onTap = onClaim ?? onPlay;
    final pill = _CoinPill(
      label: onClaim != null ? 'Claim $coins' : '$coins',
      fill: onClaim != null ? t.dailyDrop : t.surface,
      arrow: onClaim == null && onPlay != null,
    );
    if (onTap == null) return KeyedSubtree(key: buttonKey, child: pill);
    return ArcadePressable(
      key: buttonKey,
      semanticLabel: onClaim != null
          ? 'Claim $coins coins: $title'
          : 'Play: $title, $coins coins',
      onTap: onTap,
      child: Center(widthFactor: 1, heightFactor: 1, child: pill),
    );
  }
}

class _CoinPill extends StatelessWidget {
  const _CoinPill({
    required this.label,
    required this.fill,
    required this.arrow,
  });

  final String label;
  final Color fill;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fill,
        border: t.outline,
        borderRadius: t.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(Icons.monetization_on_rounded, size: 16, color: t.ink),
          Text(label, style: context.arcadeText.labelLarge!.tabular),
          if (arrow) Icon(Icons.chevron_right_rounded, size: 16, color: t.ink),
        ],
      ),
    );
  }
}
