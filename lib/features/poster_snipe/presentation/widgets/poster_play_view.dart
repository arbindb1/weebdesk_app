import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../application/poster_snipe_controller.dart';
import '../../data/poster_snipe_repository.dart';
import '../../domain/poster_puzzle.dart';
import 'attempt_meter.dart';
import 'blurred_poster.dart';
import 'poster_guess_input.dart';
import 'title_suggestions.dart';

/// Playing state: the blurred poster, attempt meter, and guess input.
class PosterPlayView extends ConsumerStatefulWidget {
  const PosterPlayView({
    super.key,
    required this.session,
    required this.guesses,
    this.onSubmit,
  });

  final PosterSnipeSession session;
  final List<String> guesses;

  /// Practice rounds judge their own guesses; null uses the daily controller.
  final Future<PosterOutcome> Function(String guess)? onSubmit;

  /// Below this height (keyboard up) the view scrolls instead of shrinking.
  static const double minHeight = 360;
  static const Duration searchDebounce = Duration(milliseconds: 300);

  @override
  ConsumerState<PosterPlayView> createState() => _PosterPlayViewState();
}

class _PosterPlayViewState extends ConsumerState<PosterPlayView> {
  final _input = TextEditingController();
  Timer? _debounce;
  List<String> _suggestions = const [];
  int _query = 0;
  bool _imageFailed = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _input.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = ++_query;
    final term = text.trim();
    if (term.length < 2) {
      setState(() => _suggestions = const []);
      return;
    }
    _debounce = Timer(PosterPlayView.searchDebounce, () async {
      final titles = await ref.read(posterSnipeRepositoryProvider).search(term);
      // A newer keystroke or selection makes this response stale.
      if (mounted && query == _query) setState(() => _suggestions = titles);
    });
  }

  void _clearSuggestions() {
    _debounce?.cancel();
    _query++;
    if (_suggestions.isNotEmpty) setState(() => _suggestions = const []);
  }

  void _select(String title) {
    _input.value = TextEditingValue(
      text: title,
      selection: TextSelection.collapsed(offset: title.length),
    );
    _clearSuggestions();
  }

  Future<PosterOutcome> _send(String guess) {
    final custom = widget.onSubmit;
    if (custom != null) {
      final text = guess.trim();
      // An empty skip is allowed; an empty typed guess is not.
      return custom(text);
    }
    final controller = ref.read(posterSnipeControllerProvider.notifier);
    return guess == kPosterSkip ? controller.skip() : controller.guess(guess);
  }

  Future<void> _run(String guess) async {
    _clearSuggestions();
    // Resolved before the await: a finished round replaces this view.
    final fx = ArcadeFx.of(context);
    switch (await _send(guess)) {
      case PosterOutcome.correct:
        fx.celebrate(label: 'Sniped!');
      case PosterOutcome.wrong:
        fx.miss(label: 'Not quite');
      case PosterOutcome.lost:
        fx.miss(label: 'So close!');
      case PosterOutcome.failed || PosterOutcome.ignored:
        return;
    }
    if (mounted) _input.clear();
  }

  String get _status {
    final left = kPosterAttempts - widget.guesses.length;
    final tries = left == 1 ? 'Last try' : '$left tries left';
    final last = widget.guesses.lastOrNull;
    if (last == null) return '$tries · a miss sharpens it';
    return last == kPosterSkip ? '$tries · skipped' : '$tries · not $last';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final session = widget.session;
    final enabled = !session.submitting && !_imageFailed;

    return LayoutBuilder(
      // The scroll view stays in the tree at every height, so the field
      // keeps focus when the keyboard opens.
      builder: (context, constraints) => SingleChildScrollView(
        reverse: true,
        child: SizedBox(
          height: max(
            constraints.maxHeight,
            MediaQuery.textScalerOf(context).scale(PosterPlayView.minHeight),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: BlurredPoster(
                          puzzle: session.puzzle,
                          sigma: posterSigmaFor(widget.guesses.length),
                          onLoadError: (failed) =>
                              setState(() => _imageFailed = failed),
                        ),
                      ),
                      // Overlays the poster so nothing below jumps.
                      if (_suggestions.isNotEmpty)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: SingleChildScrollView(
                            child: TitleSuggestions(
                              titles: _suggestions,
                              onSelected: _select,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AttemptMeter(used: widget.guesses.length, won: false),
                const SizedBox(height: 12),
                PosterGuessInput(
                  controller: _input,
                  enabled: enabled,
                  submitting: session.submitting,
                  status: _status,
                  error: _imageFailed
                      ? 'Poster did not load. Tap it to retry.'
                      : session.error,
                  onChanged: _onChanged,
                  onGuess: () {
                    if (_input.text.trim().isNotEmpty) _run(_input.text);
                  },
                  onSkip: () => _run(kPosterSkip),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
