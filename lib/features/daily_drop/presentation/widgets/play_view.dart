import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../application/daily_drop_audio_controller.dart';
import '../../application/daily_drop_controller.dart';
import '../../domain/daily_drop_round.dart';
import 'clip_strip.dart';
import 'clue_panel.dart';
import 'guess_history.dart';
import 'guess_input.dart';

/// Playing state: clips, unlocked clues, past guesses, and the guess input
/// pinned at the bottom.
class PlayView extends ConsumerStatefulWidget {
  const PlayView({super.key, required this.round, required this.session});

  final DailyDropRound round;
  final DailyDropSession session;

  @override
  ConsumerState<PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends ConsumerState<PlayView> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<GuessOutcome> Function(DailyDropController c) action,
  ) async {
    final controller = ref.read(dailyDropControllerProvider.notifier);
    // Resolved before the await: a finished round replaces this view.
    final fx = ArcadeFx.of(context);
    final outcome = await action(controller);
    switch (outcome) {
      case GuessOutcome.correct:
        fx.celebrate(label: 'Nailed it!');
      case GuessOutcome.wrong:
        fx.miss(label: 'Not quite');
      case GuessOutcome.lost:
        fx.miss(label: 'So close!');
      case GuessOutcome.failed || GuessOutcome.ignored:
        return;
    }
    _input.clear();
  }

  String _status(DailyDropRound round) {
    final left = round.attemptsLeft;
    final tries = left == 1 ? 'Last try' : '$left tries left';
    final next = round.nextUnlock;
    return next == null ? tries : '$tries · a miss unlocks $next';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final round = widget.round;
    final puzzle = round.puzzle;
    final audio = ref.watch(dailyDropAudioProvider(puzzle));
    final audioCtl = ref.read(dailyDropAudioProvider(puzzle).notifier);
    // Guessing waits for the current clip so a load failure never costs a try.
    final canGuess =
        !widget.session.submitting &&
        (!round.hasClips || audio.isReady(round.unlockedClipIndex));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: t.gutter),
            children: [
              Text(
                round.hasClips ? 'Name the opening' : 'Name the anime',
                style: text.displayLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (round.hasClips) ...[
                const SizedBox(height: 16),
                ClipStrip(
                  clips: puzzle.clips,
                  audio: audio,
                  unlockedIndex: round.unlockedClipIndex,
                  onPlay: audioCtl.play,
                  onRetry: audioCtl.retry,
                ),
              ],
              if (round.revealedClues.isNotEmpty) ...[
                const SizedBox(height: 16),
                CluePanel(clues: round.revealedClues),
              ],
              if (round.guesses.isNotEmpty) ...[
                const SizedBox(height: 16),
                GuessHistory(guesses: round.guesses),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
          child: GuessInput(
            controller: _input,
            enabled: canGuess,
            submitting: widget.session.submitting,
            status: _status(round),
            error: widget.session.error,
            onGuess: () => _run((c) => c.guess(_input.text)),
            onSkip: () => _run((c) => c.skip()),
          ),
        ),
      ],
    );
  }
}
