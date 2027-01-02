import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_icon_tile.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';
import '../../application/charades_game_controller.dart';
import '../../domain/tilt_detector.dart';
import 'charades_card_face.dart';
import 'charades_flash.dart';
import 'charades_swipe_area.dart';
import 'charades_tap_half.dart';

/// The card, readable across a room. Left half taps pass, right half correct.
class CharadesPlayView extends StatelessWidget {
  const CharadesPlayView({
    super.key,
    required this.game,
    required this.accent,
    required this.secondsLeft,
    required this.flash,
    required this.onMark,
  });

  final CharadesGameState game;
  final Color accent;
  final int secondsLeft;
  final CharadesAction? flash;
  final ValueChanged<CharadesAction> onMark;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    final board = Stack(
      fit: StackFit.expand,
      children: [
        CharadesCardFace(game.card!),
        Row(
          children: [
            CharadesTapHalf(
              key: const Key('charades-tap-pass'),
              action: CharadesAction.pass,
              onMark: onMark,
            ),
            CharadesTapHalf(
              key: const Key('charades-tap-correct'),
              action: CharadesAction.correct,
              onMark: onMark,
            ),
          ],
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(t.gutter),
            // Only the close button takes taps; the rest fall through.
            child: Align(
              alignment: Alignment.topCenter,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: ArcadeIconTile(
                        icon: Icons.close_rounded,
                        label: 'Quit round',
                        accent: accent,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ),
                  _Pill(
                    color: accent,
                    child: Text(
                      '${secondsLeft}s',
                      style: text.headlineLarge!.tabular,
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: _Pill(
                        color: t.surface,
                        child: Text(
                          'Score ${game.correct}',
                          style: text.titleLarge!.tabular,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (game.offline)
          const SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: IgnorePointer(child: ArcadePillTag('Offline deck')),
              ),
            ),
          ),
        if (flash != null) CharadesFlash(flash!),
      ],
    );

    return CharadesSwipeArea(
      enabled: game.swipeEnabled,
      locked: flash != null,
      onMark: onMark,
      child: board,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: t.pillRadius,
          border: t.outline,
        ),
        child: child,
      ),
    );
  }
}
