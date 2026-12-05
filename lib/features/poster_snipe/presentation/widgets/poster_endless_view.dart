import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/poster_snipe_controller.dart';
import '../../data/poster_snipe_mock_deck.dart';
import '../../data/poster_snipe_repository.dart';
import '../../domain/poster_puzzle.dart';
import 'poster_end_panel.dart';
import 'poster_play_view.dart';

/// Endless random posters after the daily one, played on-device. The win run
/// lasts for this visit; daily streaks are untouched.
class PosterEndlessView extends ConsumerStatefulWidget {
  const PosterEndlessView({super.key, required this.first});

  final PosterPuzzle first;

  @override
  ConsumerState<PosterEndlessView> createState() => _PosterEndlessViewState();
}

class _PosterEndlessViewState extends ConsumerState<PosterEndlessView> {
  final _random = Random();
  late PosterPuzzle _puzzle = widget.first;

  /// Posters shown this visit, so Next stays fresh until the pool runs out.
  late final Set<String> _seen = {widget.first.id};
  List<String> _guesses = const [];
  bool _won = false;
  int _game = 0;
  int _run = 0;
  int _best = 0;

  bool get _finished => _won || _guesses.length >= kPosterAttempts;

  void _start(PosterPuzzle puzzle) => setState(() {
    _puzzle = puzzle;
    _guesses = const [];
    _won = false;
    _game++;
  });

  void _next() {
    if (_seen.length >= PosterSnipeMockDeck.titles.length) _seen.clear();
    final next = PosterSnipeMockDeck.random(
      _random,
      exclude: {..._seen, _puzzle.id},
    );
    _seen.add(next.id);
    _start(next);
  }

  void _replay() => _start(PosterSnipeMockDeck.replay(_puzzle, _puzzle.title!));

  Future<PosterOutcome> _submit(String guess) async {
    if (_finished) return PosterOutcome.ignored;
    final game = _game;
    final result = await ref
        .read(posterSnipeRepositoryProvider)
        .submitGuess(
          puzzle: _puzzle,
          guess: guess,
          attempt: _guesses.length + 1,
        );
    if (!mounted || game != _game || _finished) return PosterOutcome.ignored;
    setState(() {
      _guesses = [..._guesses, guess];
      _won = result.correct;
      if (_won) {
        _run++;
        _best = max(_best, _run);
      } else if (_finished) {
        _run = 0;
      }
    });
    if (_won) return PosterOutcome.correct;
    return _finished ? PosterOutcome.lost : PosterOutcome.wrong;
  }

  @override
  Widget build(BuildContext context) {
    if (!_finished) {
      return PosterPlayView(
        key: ValueKey(_game),
        session: PosterSnipeSession(puzzle: _puzzle),
        guesses: _guesses,
        onSubmit: _submit,
      );
    }
    return PosterEndPanel(
      key: ValueKey('end-$_game'),
      puzzle: _puzzle,
      won: _won,
      guessCount: _guesses.length,
      answerTitle: _puzzle.title,
      footer: 'Endless run $_run · Best $_best',
      onNext: _next,
      onReplay: _replay,
    );
  }
}
