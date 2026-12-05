import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_error_card.dart';
import '../../application/emoji_plot_controller.dart';
import '../../data/emoji_plot_repository.dart';
import '../../domain/emoji_puzzle.dart';
import 'emoji_play_view.dart';
import 'emoji_poster.dart';

/// More emoji puzzles after the daily one. Nothing here touches streaks.
class EmojiPracticeView extends ConsumerStatefulWidget {
  const EmojiPracticeView({super.key});

  @override
  ConsumerState<EmojiPracticeView> createState() => _EmojiPracticeViewState();
}

class _EmojiPracticeViewState extends ConsumerState<EmojiPracticeView> {
  /// The curated set is small; don't spin forever once all are played.
  static const int _maxSkips = 30;

  int _round = 0;
  EmojiPuzzle? _puzzle;
  List<String> _guesses = const [];
  String? _answer;
  String? _posterUrl;
  bool _finished = false;
  bool _won = false;
  bool _submitting = false;
  String? _error;
  Object? _loadError;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    setState(() {
      _puzzle = null;
      _loadError = null;
      _finished = false;
      _won = false;
      _answer = null;
      _posterUrl = null;
      _error = null;
      _guesses = const [];
    });
    try {
      final repo = ref.read(emojiPlotRepositoryProvider);
      EmojiPuzzle puzzle;
      var skips = 0;
      do {
        puzzle = await repo.fetchToday(round: ++_round);
        if (!mounted) return;
      } while (puzzle.finished && ++skips < _maxSkips);
      setState(() {
        _puzzle = puzzle;
        _guesses = List.filled(puzzle.attemptsUsed, '…');
        _finished = puzzle.finished;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e;
        _round--;
      });
    }
  }

  Future<EmojiOutcome> _submit(String guess) async {
    final puzzle = _puzzle;
    if (puzzle == null || _submitting || _finished) return EmojiOutcome.ignored;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final attempt = _guesses.length + 1;
    try {
      final result = await ref
          .read(emojiPlotRepositoryProvider)
          .submitGuess(
            puzzleId: puzzle.id,
            guess: guess,
            attempt: attempt,
            round: _round,
          );
      if (!mounted) return EmojiOutcome.ignored;
      final over = result.correct || attempt >= kEmojiAttempts;
      setState(() {
        _submitting = false;
        _guesses = [..._guesses, guess];
        _finished = over;
        _won = result.correct;
        _answer = result.answerTitle;
        _posterUrl = result.posterUrl;
        if (result.correct) _score++;
      });
      if (result.correct) return EmojiOutcome.correct;
      return over ? EmojiOutcome.lost : EmojiOutcome.wrong;
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = apiErrorMessage(e);
        });
      }
      return EmojiOutcome.failed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final puzzle = _puzzle;

    if (_loadError != null) {
      return ArcadeErrorView(
        message: apiErrorMessage(_loadError!),
        accent: t.emojiPlot,
        onRetry: _next,
      );
    }
    if (puzzle == null) {
      return Center(child: CircularProgressIndicator(color: t.emojiPlot));
    }
    if (!_finished) {
      return EmojiPlayView(
        key: ValueKey(puzzle.id),
        session: EmojiPlotSession(submitting: _submitting, error: _error),
        emojis: puzzle.emojis,
        guesses: _guesses,
        onSubmit: _submit,
      );
    }
    return ListView(
      padding: EdgeInsets.all(t.gutter),
      children: [
        Center(
          child: SizedBox(
            height: 300,
            child: EmojiPoster(url: _posterUrl, title: _answer),
          ),
        ),
        const SizedBox(height: 16),
        if (_answer != null)
          Text(
            _answer!,
            textAlign: TextAlign.center,
            style: text.headlineLarge,
          ),
        const SizedBox(height: 8),
        Text(
          'Practice score: $_score',
          textAlign: TextAlign.center,
          style: text.labelLarge,
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('emoji-next'),
          label: _won ? 'Next puzzle' : 'Try again',
          icon: _won ? Icons.arrow_forward_rounded : Icons.replay,
          accent: t.emojiPlot,
          onPressed: _next,
        ),
      ],
    );
  }
}
