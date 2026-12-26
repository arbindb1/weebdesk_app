import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../../poster_snipe/presentation/widgets/pulse_badge.dart';
import '../../domain/anime_chain_models.dart';

/// Whose turn it is, the target letter, the speed badge, the draining timer
/// bar and the timeout toast.
class ChainTurnBanner extends StatelessWidget {
  const ChainTurnBanner({super.key, required this.read});

  /// Reads the latest controller state each frame.
  final AnimeChainMatchState Function() read;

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
            _Toast(message: s.lastTimeoutBanner),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.s});

  final AnimeChainMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final mine = s.isMyTurn;
    final fast = s.turnDurationSeconds <= 10;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            mine ? 'YOUR TURN' : "OPPONENT'S TURN...",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall!.copyWith(
              color: mine ? t.ink : t.inkMuted,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Text(
          'START WITH',
          style: text.labelSmall!.copyWith(
            color: t.inkMuted,
            fontWeight: FontWeight.w800,
          ),
        ),
        _LetterPill(letter: s.requiredLetter, glow: mine),
        DecoratedBox(
          decoration: BoxDecoration(
            color: fast ? ArcadePalette.slashRed : t.surface,
            borderRadius: t.pillRadius,
            border: Border.all(color: t.ink, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Text(
              '${s.turnDurationSeconds}s${fast ? ' ⚡' : ''}',
              style: text.labelMedium!
                  .copyWith(
                    color: fast ? t.surface : t.ink,
                    fontWeight: FontWeight.w900,
                  )
                  .tabular,
            ),
          ),
        ),
      ],
    );
  }
}

class _LetterPill extends StatelessWidget {
  const _LetterPill({required this.letter, required this.glow});

  final String letter;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ArcadePalette.dailyDrop,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.ink, width: 2.5),
        boxShadow: [
          if (glow)
            BoxShadow(
              color: ArcadePalette.dailyDrop.withValues(alpha: 0.85),
              blurRadius: 14,
              spreadRadius: 1,
            ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Text(
          letter.isEmpty ? '?' : letter,
          key: ValueKey(letter),
          style: text.headlineSmall!.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _TimerBar extends StatelessWidget {
  const _TimerBar({required this.s});

  final AnimeChainMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final active = s.phase == AnimeChainPhase.turnActive;
    final ms = active ? s.remainingMs : 0;
    final secs = ms / 1000;
    final left = active ? 1 - s.phaseProgress : 0.0;
    final urgent = active && secs < 3.0;
    var color = active && secs < 5.0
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

class _Toast extends StatelessWidget {
  const _Toast({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      child: message == null
          ? const SizedBox(width: double.infinity)
          : PulseBadge(label: message!, color: t.dailyDrop),
    );
  }
}
