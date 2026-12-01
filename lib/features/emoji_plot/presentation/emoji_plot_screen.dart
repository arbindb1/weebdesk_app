import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/emoji_plot_controller.dart';
import '../domain/emoji_plot_result.dart';
import '../domain/emoji_puzzle.dart';
import 'widgets/emoji_play_view.dart';
import 'widgets/emoji_practice_view.dart';
import 'widgets/emoji_result_view.dart';

class EmojiPlotScreen extends ConsumerStatefulWidget {
  const EmojiPlotScreen({super.key});

  @override
  ConsumerState<EmojiPlotScreen> createState() => _EmojiPlotScreenState();
}

class _EmojiPlotScreenState extends ConsumerState<EmojiPlotScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _practice = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(emojiPlotControllerProvider.notifier).checkDay(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.arcade.emojiPlot;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: _practice ? 'Practice · Emoji' : 'Daily · Emoji',
              title: ArcadeMode.emojiPlot.label,
              accent: accent,
            ),
            Expanded(
              child: _practice
                  ? const EmojiPracticeView()
                  : _Body(
                      onKeepPlaying: () => setState(() => _practice = true),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.onKeepPlaying});

  final VoidCallback onKeepPlaying;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = context.arcade.emojiPlot;
    final async = ref.watch(emojiPlotControllerProvider);
    final arcade = ref.watch(arcadeStateControllerProvider);

    return switch (async) {
      AsyncData(:final value) => _content(value, arcade),
      AsyncError(:final error) => ArcadeErrorView(
        message: emojiErrorMessage(error),
        accent: accent,
        retryKey: const Key('emoji-plot-retry'),
        onRetry: () => ref.invalidate(emojiPlotControllerProvider),
      ),
      _ => Center(child: CircularProgressIndicator(color: accent)),
    };
  }

  Widget _content(EmojiPlotSession session, ArcadeState arcade) {
    final round = arcade.emojiPlot;
    if (!round.isFinished) {
      return EmojiPlayView(
        session: session,
        emojis: round.emojis,
        guesses: round.guesses,
      );
    }
    final streak = arcade.bonus(ArcadeMode.emojiPlot.name);
    // Misses before the final guess decide what was open when it was made.
    final seen = emojiRevealedFor(round.guesses.length - 1);
    return EmojiResultView(
      emojis: round.emojis,
      answerTitle: round.answerTitle,
      posterUrl: round.posterUrl,
      onKeepPlaying: (round.puzzleId ?? '').startsWith(kLocalEmojiPrefix)
          ? null
          : onKeepPlaying,
      result: EmojiPlotResult(
        puzzleNumber: round.puzzleNumber,
        dateKey: round.dateKey ?? '',
        won: round.status == DailyDropStatus.won,
        guessCount: round.guesses.length,
        seenEmojis: round.emojis.take(seen).toList(),
        streak: streak.streak,
        bestStreak: streak.bestStreak,
      ),
    );
  }
}
