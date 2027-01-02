import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/poster_snipe_controller.dart';
import '../../data/poster_snipe_mock_deck.dart';
import '../../data/poster_snipe_repository.dart';
import '../../domain/poster_puzzle.dart';
import '../../domain/poster_title.dart';
import 'attempt_meter.dart';
import 'blurred_poster.dart';
import 'poster_hint_banner.dart';
import 'poster_search_field.dart';
import 'poster_status_line.dart';
import 'poster_title_chips.dart';

/// Playing state: the sniper panel, the hint pill, title chips, then search
/// beside Skip.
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

  /// Below this height (keyboard up, small phones) the extras give way.
  static const double tightHeight = 430;

  /// Below this the chips also push the hint pill out.
  static const double crampedHeight = 360;

  /// Below this the view scrolls, staying pinned to the search bar.
  static const double minHeight = 270;

  static const double skipWidth = 128;
  static const Duration searchDebounce = Duration(milliseconds: 300);

  @override
  ConsumerState<PosterPlayView> createState() => _PosterPlayViewState();
}

class _PosterPlayViewState extends ConsumerState<PosterPlayView> {
  final _input = TextEditingController();
  Timer? _debounce;
  List<PosterTitle> _remote = const [];
  int _query = 0;
  bool _imageFailed = false;

  /// Guesses already spent when this view opened. Their wrong answers are
  /// not repeated back to a player who left and came back.
  int _priorGuesses = 0;

  @override
  void initState() {
    super.initState();
    _priorGuesses = widget.guesses.length;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _input.dispose();
    super.dispose();
  }

  List<PosterTitle> get _catalog =>
      ref.read(posterCatalogProvider).valueOrNull ??
      PosterSnipeMockDeck.catalog;

  List<PosterTitle> _matches(int limit) => matchPosterTitles(
    mergePosterTitles(_catalog, _remote),
    _input.text,
    guessed: widget.guesses,
    limit: limit,
  );

  /// The catalog answers at once. The server is only asked when it leaves
  /// room for more chips.
  void _onChanged(String text) {
    _debounce?.cancel();
    final query = ++_query;
    final term = text.trim();
    setState(() => _remote = const []);
    if (term.length < kPosterSearchMinChars ||
        matchPosterTitles(_catalog, term).length >= kPosterChipLimit) {
      return;
    }
    _debounce = Timer(PosterPlayView.searchDebounce, () async {
      final found = await ref.read(posterSnipeRepositoryProvider).search(term);
      // A newer keystroke or guess makes this response stale.
      if (mounted && query == _query) setState(() => _remote = found);
    });
  }

  /// The name of [entry] to send. On-device puzzles only know the bundled
  /// names, which may not include the catalog's display title.
  String _guessFor(PosterTitle entry) {
    final answer = widget.session.puzzle.title;
    if (answer == null) return entry.title;
    return entry.names.firstWhere(
      (name) => PosterSnipeMockDeck.matches(answer, name),
      orElse: () => entry.title,
    );
  }

  Future<PosterOutcome> _send(String guess) {
    final custom = widget.onSubmit;
    if (custom != null) return custom(guess);
    final controller = ref.read(posterSnipeControllerProvider.notifier);
    return guess == kPosterSkip ? controller.skip() : controller.guess(guess);
  }

  Future<void> _run(String guess) async {
    if (widget.session.submitting || _imageFailed) return;
    _debounce?.cancel();
    _query++;
    setState(() {
      _input.clear();
      _remote = const [];
    });
    FocusManager.instance.primaryFocus?.unfocus();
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
  }

  String get _status {
    final left = kPosterAttempts - widget.guesses.length;
    final tries = left == 1 ? 'Last try' : '$left tries left';
    final last = widget.guesses.length > _priorGuesses
        ? widget.guesses.last
        : null;
    if (last == null) return '$tries · a miss zooms out';
    if (last == kPosterSkip) return '$tries · skipped';
    return '$tries · not ${englishPosterName(_catalog, last)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Rebuilds the chips when the catalog arrives.
    ref.watch(posterCatalogProvider);
    final session = widget.session;
    final puzzle = session.puzzle;
    final misses = widget.guesses.length;
    final enabled = !session.submitting && !_imageFailed;
    final error = _imageFailed
        ? 'Retry the poster to keep guessing.'
        : session.error;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final tight = height < PosterPlayView.tightHeight;
        final chips = enabled
            ? _matches(tight ? kPosterChipLimit - 1 : kPosterChipLimit)
            : const <PosterTitle>[];
        final hideHint =
            chips.isNotEmpty && height < PosterPlayView.crampedHeight;

        // The scroll view stays in the tree at every height, so the search
        // field keeps focus when the keyboard opens.
        return SingleChildScrollView(
          reverse: true,
          child: SizedBox(
            height: max(
              height,
              MediaQuery.textScalerOf(context).scale(PosterPlayView.minHeight),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                t.gutter,
                0,
                t.gutter,
                tight ? 8 : t.gutter,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Expanded(
                    key: const ValueKey('poster-stage'),
                    child: Center(
                      child: BlurredPoster(
                        puzzle: puzzle,
                        sigma: posterSigmaFor(misses),
                        scale: posterScaleFor(misses),
                        onLoadError: (failed) =>
                            setState(() => _imageFailed = failed),
                      ),
                    ),
                  ),
                  if (puzzle.hints.isNotEmpty)
                    Visibility(
                      key: ValueKey('poster-hints-${puzzle.id}'),
                      visible: !hideHint,
                      maintainState: true,
                      child: PosterHintBanner(
                        hints: puzzle.hints,
                        misses: misses,
                      ),
                    ),
                  if (!tight)
                    AttemptMeter(used: misses, won: false, height: 22),
                  if (!tight || error != null)
                    PosterStatusLine(status: _status, error: error),
                  if (chips.isNotEmpty)
                    PosterTitleChips(
                      titles: chips,
                      onSelected: (entry) => _run(_guessFor(entry)),
                    ),
                  Row(
                    key: const ValueKey('poster-search-row'),
                    spacing: 8,
                    children: [
                      Expanded(
                        child: PosterSearchField(
                          controller: _input,
                          enabled: !_imageFailed,
                          onChanged: _onChanged,
                          onSubmitted: () {
                            if (chips.isNotEmpty) _run(_guessFor(chips.first));
                          },
                        ),
                      ),
                      SizedBox(
                        width: PosterPlayView.skipWidth,
                        child: TextFieldTapRegion(
                          child: ArcadeButton(
                            key: const Key('poster-skip-button'),
                            label: misses >= kPosterAttempts - 1
                                ? 'Give Up'
                                : 'Skip (+Hint)',
                            accent: t.posterSnipe,
                            loading: session.submitting,
                            onPressed: enabled ? () => _run(kPosterSkip) : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
