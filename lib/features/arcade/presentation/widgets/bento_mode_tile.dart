import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_sticker.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/arcade_mode.dart';
import '../arcade_mode_style.dart';

/// Sticker or emoji badge over a two-word label. Progress such as "Best 12" shows only
/// once there is something to report.
class BentoModeTile extends StatelessWidget {
  const BentoModeTile({
    super.key,
    required this.mode,
    required this.status,
    required this.stamped,
    required this.onTap,
    this.big = false,
  });

  final ArcadeMode mode;
  final String status;
  final bool stamped;
  final VoidCallback? onTap;

  /// Larger emoji and label for the tall bento slot.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final look = _lookFor(mode, t);
    final sticker = _stickerFor(mode);

    return ArcadeTile(
      accent: look.color,
      filled: true,
      padding: const EdgeInsets.all(10),
      semanticLabel: [look.label, status, if (stamped) 'stamped'].join(', '),
      enabled: onTap != null,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (sticker != null)
                ArcadeSticker(sticker, size: big ? 72 : 44)
              else
                Container(
                  width: big ? 72 : 44,
                  height: big ? 72 : 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.ink, width: 2),
                  ),
                  child: Text(
                    look.emoji,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: big ? 38 : 22),
                  ),
                ),
              if (stamped) Icon(Icons.check_circle, size: 20, color: t.ink),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  look.label.replaceFirst(' ', '\n').toUpperCase(),
                  style: big ? text.headlineLarge : text.titleLarge,
                ),
              ),
              if (status != 'Play')
                Text(
                  status,
                  style: text.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ],
      ),
    );
  }

  static ArcadeStickerKind? _stickerFor(ArcadeMode mode) =>
      switch (mode.route?.split('/').last) {
        'mal-clash' => ArcadeStickerKind.swords,
        'arena' => ArcadeStickerKind.crown,
        'red-flag-scanner' => ArcadeStickerKind.redFlag,
        _ => null,
      };

  /// Keyed by the route's last segment, as declared in the app router.
  static ({String emoji, String label, Color color}) _lookFor(
    ArcadeMode mode,
    ArcadeTokens t,
  ) => switch (mode.route?.split('/').last) {
    'mal-clash' => (emoji: '⚔️', label: 'MAL Clash', color: t.malClash),
    'arena' => (emoji: '🥊', label: '1v1 Arena', color: t.arena),
    'red-flag-scanner' => (emoji: '🚩', label: 'Red Flag Scanner', color: t.redFlag),
    'tier-list' => (emoji: '📊', label: 'Tier List', color: t.tierList),
    'blind-rank' => (emoji: '🙈', label: 'Blind Rank 5', color: t.blindRank),
    'chrono-drop' => (emoji: '⏳', label: 'Chrono Drop', color: t.chronoDrop),
    'poster-snipe' => (
      emoji: '🎯',
      label: 'Poster Snipe',
      color: t.posterSnipe,
    ),
    'anigrid' => (emoji: '🧩', label: 'Ani Grid', color: t.aniGrid),
    'character-wordle' => (
      emoji: '🔤',
      label: 'Chara Wordle',
      color: t.characterWordle,
    ),
    'connections' => (emoji: '🔗', label: 'Ani Links', color: t.connections),
    'emoji-plot' => (emoji: '🤔', label: 'Emoji Plot', color: t.emojiPlot),
    'real-or-fake' => (emoji: '🕵️', label: 'Real Fake', color: t.tierList),
    'squad-builder' => (
      emoji: '🛡️',
      label: 'Squad Auction',
      color: t.malClash,
    ),
    'keep-bench-cut' => (emoji: '✂️', label: 'Keep Bench Cut', color: t.blindRank),
    'would-you-rather' => (emoji: '⚖️', label: 'Would You Rather', color: t.arena),
    'blitz' => (emoji: '⚡', label: '4-Button Blitz', color: t.dailyDrop),
    // No known route: derive a label from the enum name.
    _ => (
      emoji: '🎮',
      label: mode.name.replaceAllMapped(
        RegExp('(?<=[a-z])[A-Z]'),
        (m) => ' ${m[0]}',
      ),
      color: t.surface,
    ),
  };
}
