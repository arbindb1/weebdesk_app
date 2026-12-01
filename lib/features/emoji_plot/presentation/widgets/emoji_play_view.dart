import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../../poster_snipe/presentation/widgets/title_suggestions.dart';
import '../../application/emoji_plot_controller.dart';
import '../../data/emoji_plot_repository.dart';
import '../../domain/emoji_puzzle.dart';
import 'emoji_guess_input.dart';
import 'emoji_slot_grid.dart';

/// Playing state: the emoji card and the autocomplete guess input.
class EmojiPlayView extends ConsumerStatefulWidget {
  const EmojiPlayView({
    super.key,
    required this.session,
    required this.emojis,
    required this.guesses,
    this.onSubmit,
  });

  final EmojiPlotSession session;
  final List<String> emojis;
  final List<String> guesses;

  /// Practice rounds judge their own guesses; null uses the daily controller.
  final Future<EmojiOutcome> Function(String guess)? onSubmit;

  /// Below this height (keyboard up) the view scrolls instead of shrinking.
  static const double minHeight = 340;
  static const double cardWidth = 320;
  static const Duration searchDebounce = Duration(milliseconds: 300);

  @override
  ConsumerState<EmojiPlayView> createState() => _EmojiPlayViewState();
}

class _EmojiPlayViewState extends ConsumerState<EmojiPlayView> {
  final _input = TextEditingController();
  Timer? _debounce;
  List<String> _suggestions = const [];
  int _query = 0;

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
    _debounce = Timer(EmojiPlayView.searchDebounce, () async {
      final titles = await ref.read(emojiPlotRepositoryProvider).search(term);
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

  Future<void> _guess() async {
    _clearSuggestions();
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final submit =
        widget.onSubmit ?? ref.read(emojiPlotControllerProvider.notifier).guess;
    // Resolved before the await: a finished round replaces this view.
    final fx = ArcadeFx.of(context);
    switch (await submit(text)) {
      case EmojiOutcome.correct:
        fx.celebrate(label: 'Nailed it!');
      case EmojiOutcome.wrong:
        fx.miss(label: 'Nope!');
      case EmojiOutcome.lost:
        fx.miss(label: 'So close!');
      case EmojiOutcome.failed || EmojiOutcome.ignored:
        return;
    }
    if (mounted) _input.clear();
  }

  String get _status {
    final left = kEmojiAttempts - widget.guesses.length;
    final tries = left == 1 ? 'Last try' : '$left tries left';
    final last = widget.guesses.lastOrNull;
    return last == null
        ? '$tries · a miss opens one more'
        : '$tries · not $last';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final session = widget.session;
    final open = widget.emojis
        .take(emojiRevealedFor(widget.guesses.length))
        .toList();

    return LayoutBuilder(
      // The scroll view stays in the tree at every height, so the field
      // keeps focus when the keyboard opens.
      builder: (context, constraints) => SingleChildScrollView(
        reverse: true,
        child: SizedBox(
          height: max(
            constraints.maxHeight,
            MediaQuery.textScalerOf(context).scale(EmojiPlayView.minHeight),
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
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: EmojiPlayView.cardWidth,
                            child: _EmojiCard(open: open),
                          ),
                        ),
                      ),
                      // Overlays the card so nothing below jumps.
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
                EmojiGuessInput(
                  controller: _input,
                  submitting: session.submitting,
                  status: _status,
                  error: session.error,
                  onChanged: _onChanged,
                  onGuess: _guess,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiCard extends StatelessWidget {
  const _EmojiCard({required this.open});

  final List<String> open;

  @override
  Widget build(BuildContext context) {
    return ArcadeTile(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(
            'GUESS THE ANIME',
            textScaler: TextScaler.noScaling,
            style: context.arcadeText.headlineSmall,
          ),
          EmojiSlotGrid(emojis: open),
          Text(
            '${open.length} of $kEmojiSlots revealed',
            textScaler: TextScaler.noScaling,
            style: context.arcadeText.labelMedium!.tabular,
          ),
        ],
      ),
    );
  }
}
