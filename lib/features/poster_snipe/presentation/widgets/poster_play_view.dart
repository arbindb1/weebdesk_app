import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/poster_snipe_controller.dart';
import '../../data/poster_snipe_repository.dart';
import '../../domain/poster_puzzle.dart';
import 'attempt_meter.dart';
import 'blurred_poster.dart';
import 'poster_choice_grid.dart';
import 'poster_hint_banner.dart';
import 'poster_search_field.dart';
import 'poster_status_line.dart';
import 'title_suggestions.dart';

/// Playing state: the sniper panel, hints, and multiple choice or search.
class PosterPlayView extends ConsumerStatefulWidget {
  const PosterPlayView({
    super.key,
    required this.session,
    required this.guesses,
    this.onSubmit,
  });

  final PosterSnipeSession session;
  final List<String> guesses;

  /// Endless rounds judge their own guesses; null uses the daily controller.
  final Future<PosterOutcome> Function(String guess)? onSubmit;

  /// Below these heights the view scrolls instead of shrinking the poster.
  static const double choiceMinHeight = 470;
  static const double searchMinHeight = 440;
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

  Future<PosterOutcome> _send(String guess) {
    final custom = widget.onSubmit;
    if (custom != null) return custom(guess);
    final controller = ref.read(posterSnipeControllerProvider.notifier);
    return guess == kPosterSkip ? controller.skip() : controller.guess(guess);
  }

  Future<void> _run(String guess) async {
    if (widget.session.submitting || _imageFailed) return;
    _clearSuggestions();
    // Resolved before the await: a finished round replaces this view.
    final fx = ArcadeFx.of(context);
    final sfx = ref.read(arcadeSfxServiceProvider);
    switch (await _send(guess)) {
      case PosterOutcome.correct:
        sfx.play(ArcadeSound.win);
        fx.celebrate(label: 'Sniped!');
      case PosterOutcome.wrong:
        fx.miss(label: 'Not quite');
      case PosterOutcome.lost:
        sfx.play(ArcadeSound.lose);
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
    if (last == null) return '$tries · a miss zooms out';
    return last == kPosterSkip ? '$tries · skipped' : '$tries · not $last';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final session = widget.session;
    final puzzle = session.puzzle;
    final misses = widget.guesses.length;
    final searching = puzzle.choices.isEmpty;
    final enabled = !session.submitting && !_imageFailed;
    final minHeight = searching
        ? PosterPlayView.searchMinHeight
        : PosterPlayView.choiceMinHeight;

    return LayoutBuilder(
      // The scroll view stays in the tree at every height, so the search field
      // keeps focus when the keyboard opens.
      builder: (context, constraints) => SingleChildScrollView(
        reverse: searching,
        child: SizedBox(
          height: max(
            constraints.maxHeight,
            MediaQuery.textScalerOf(context).scale(minHeight),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: BlurredPoster(
                          puzzle: puzzle,
                          sigma: posterSigmaFor(misses),
                          scale: posterScaleFor(misses),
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
                              onSelected: _run,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (puzzle.hints.isNotEmpty)
                  PosterHintBanner(
                    key: ValueKey('poster-hints-${puzzle.id}'),
                    hints: puzzle.hints,
                    misses: misses,
                  ),
                AttemptMeter(used: misses, won: false, height: 22),
                PosterStatusLine(
                  status: _status,
                  error: _imageFailed
                      ? 'Retry the poster to keep guessing.'
                      : session.error,
                ),
                if (searching)
                  PosterSearchField(
                    controller: _input,
                    enabled: enabled,
                    onChanged: _onChanged,
                    onSubmitted: (text) {
                      if (text.trim().isNotEmpty) _run(text.trim());
                    },
                  )
                else
                  PosterChoiceGrid(
                    choices: puzzle.choices,
                    missed: widget.guesses,
                    enabled: enabled,
                    onSelected: _run,
                  ),
                ArcadeButton(
                  key: const Key('poster-skip-button'),
                  label: 'Skip · zoom out',
                  icon: Icons.skip_next_rounded,
                  accent: t.posterSnipe,
                  variant: ArcadeButtonVariant.outline,
                  loading: session.submitting,
                  onPressed: enabled ? () => _run(kPosterSkip) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
