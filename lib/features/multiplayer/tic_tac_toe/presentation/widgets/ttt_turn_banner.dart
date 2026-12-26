import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../domain/tic_tac_toe_models.dart';

/// Whose turn it is, the draining timer bar and the latest-action strip.
class TttTurnBanner extends StatelessWidget {
  const TttTurnBanner({super.key, required this.read});

  /// Reads the latest controller state each frame.
  final TicTacToeMatchState Function() read;

  @override
  Widget build(BuildContext context) {
    return FrameTicker(
      builder: (context) {
        final s = read();
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            _Header(s: s),
            _TimerBar(s: s),
            _ActivityStrip(s: s),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.s});

  final TicTacToeMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final mine = s.isMyTurn;
    return Text(
      mine ? 'YOUR TURN — Tap any open square' : "OPPONENT'S TURN...",
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.titleSmall!.copyWith(
        color: mine ? t.ink : t.inkMuted,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _TimerBar extends StatelessWidget {
  const _TimerBar({required this.s});

  final TicTacToeMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final active = s.phase == TicTacToePhase.turnActive;
    final ms = active ? s.remainingMs : 0;
    final secs = ms / 1000;
    final left = active ? 1 - s.phaseProgress : 0.0;
    final urgent = active && secs < 4.0;
    var color = active && secs < 8.0
        ? ArcadePalette.dailyDrop
        : ArcadePalette.blindRank;
    if (urgent) {
      color = ArcadePalette.slashRed.withValues(
        alpha: 0.65 + 0.35 * math.sin(ms / 70),
      );
    }
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: t.pillRadius,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: t.surface,
                border: Border.all(color: t.ink, width: 2),
                borderRadius: t.pillRadius,
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: left.clamp(0.0, 1.0),
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 46,
          child: Text(
            '${secs.toStringAsFixed(1)}s',
            textAlign: TextAlign.end,
            style: text.labelLarge!
                .copyWith(
                  color: urgent ? ArcadePalette.slashRed : t.ink,
                  fontWeight: FontWeight.w800,
                )
                .tabular,
          ),
        ),
      ],
    );
  }
}

/// Short sentence describing the last action, from my point of view.
String? tttActionText(TicTacToeMatchState s) {
  final a = s.lastAction;
  if (a == null) return null;
  final mine = a.progressionId == s.myId;
  final idx = a.cellIndex;
  final where = idx != null && s.hasGrid
      ? '(${s.rows[idx ~/ 3].shortLabel} × ${s.cols[idx % 3].shortLabel})'
      : 'that square';
  return switch (a.type) {
    TicTacToeActionType.claimed =>
      mine
          ? 'You claimed with ${a.animeTitle ?? 'an anime'}!'
          : 'Opponent claimed with ${a.animeTitle ?? 'an anime'}!',
    TicTacToeActionType.wrongGuess =>
      mine
          ? 'Wrong criteria on $where — turn switched!'
          : 'Opponent missed on $where — your turn!',
    TicTacToeActionType.timeout =>
      mine
          ? "Time's up — turn switched!"
          : "Opponent's time ran out — your turn!",
    _ => a.message.isEmpty ? null : a.message,
  };
}

class _ActivityStrip extends StatelessWidget {
  const _ActivityStrip({required this.s});

  final TicTacToeMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final message = tttActionText(s);
    final bad = s.lastAction?.type != TicTacToeActionType.claimed;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SizeTransition(sizeFactor: a, child: c),
              ),
              child: Container(
                key: ValueKey('${s.turnNumber}:$message'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: (bad ? ArcadePalette.redFlag : ArcadePalette.blindRank)
                      .withValues(alpha: 0.35),
                  borderRadius: t.pillRadius,
                  border: Border.all(color: t.ink, width: 1.5),
                ),
                child: Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.arcadeText.labelMedium!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
    );
  }
}
