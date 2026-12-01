import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_error_card.dart';
import '../../application/poster_snipe_controller.dart';
import '../../data/poster_snipe_repository.dart';
import '../../domain/poster_puzzle.dart';
import 'blurred_poster.dart';
import 'poster_play_view.dart';

/// Endless posters after the daily one. Nothing here touches streaks.
class PosterPracticeView extends ConsumerStatefulWidget {
  const PosterPracticeView({super.key});

  @override
  ConsumerState<PosterPracticeView> createState() => _PosterPracticeViewState();
}

class _PosterPracticeViewState extends ConsumerState<PosterPracticeView> {
  /// Most already-finished rounds to skip over when returning the same day.
  static const int _maxSkips = 200;

  int _round = 0;
  PosterPuzzle? _puzzle;
  List<String> _guesses = const [];
  String? _answer;
  bool _finished = false;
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
      _answer = null;
      _error = null;
      _guesses = const [];
    });
    try {
      final repo = ref.read(posterSnipeRepositoryProvider);
      PosterPuzzle puzzle;
      var skips = 0;
      do {
        puzzle = await repo.fetchToday(round: ++_round);
        if (!mounted) return;
      } while (puzzle.finished && ++skips < _maxSkips);
      setState(() {
        _puzzle = puzzle;
        _guesses = List.filled(puzzle.attemptsUsed, kPosterSkip);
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

  Future<PosterOutcome> _submit(String guess) async {
    final puzzle = _puzzle;
    if (puzzle == null || _submitting || _finished) {
      return PosterOutcome.ignored;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final attempt = _guesses.length + 1;
    try {
      final result = await ref
          .read(posterSnipeRepositoryProvider)
          .submitGuess(
            puzzle: puzzle,
            guess: guess,
            attempt: attempt,
            round: _round,
          );
      if (!mounted) return PosterOutcome.ignored;
      final over = result.correct || attempt >= kPosterAttempts;
      setState(() {
        _submitting = false;
        _guesses = [..._guesses, guess];
        _finished = over;
        _answer = result.answerTitle;
        if (result.correct) _score++;
      });
      if (result.correct) return PosterOutcome.correct;
      return over ? PosterOutcome.lost : PosterOutcome.wrong;
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = apiErrorMessage(e);
        });
      }
      return PosterOutcome.failed;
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
        accent: t.posterSnipe,
        onRetry: _next,
      );
    }
    if (puzzle == null) {
      return Center(child: CircularProgressIndicator(color: t.posterSnipe));
    }
    if (!_finished) {
      return PosterPlayView(
        key: ValueKey(puzzle.id),
        session: PosterSnipeSession(
          puzzle: puzzle,
          submitting: _submitting,
          error: _error,
        ),
        guesses: _guesses,
        onSubmit: _submit,
      );
    }
    return ListView(
      padding: EdgeInsets.all(t.gutter),
      children: [
        Center(
          child: SizedBox(
            height: 340,
            child: BlurredPoster(
              puzzle: puzzle,
              sigma: 0,
              semanticLabel: 'Revealed poster',
            ),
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
          key: const Key('poster-next'),
          label: 'Next poster',
          icon: Icons.arrow_forward_rounded,
          accent: t.posterSnipe,
          onPressed: _next,
        ),
      ],
    );
  }
}
