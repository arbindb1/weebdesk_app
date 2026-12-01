import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/poster_snipe_controller.dart';
import '../domain/poster_snipe_result.dart';
import 'widgets/poster_play_view.dart';
import 'widgets/poster_practice_view.dart';
import 'widgets/poster_result_view.dart';

class PosterSnipeScreen extends ConsumerStatefulWidget {
  const PosterSnipeScreen({super.key});

  @override
  ConsumerState<PosterSnipeScreen> createState() => _PosterSnipeScreenState();
}

class _PosterSnipeScreenState extends ConsumerState<PosterSnipeScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _practice = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          ref.read(posterSnipeControllerProvider.notifier).checkDay(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.arcade.posterSnipe;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: _practice ? 'Practice · Poster' : 'Daily · Poster',
              title: ArcadeMode.posterSnipe.label,
              accent: accent,
            ),
            Expanded(
              child: _practice
                  ? const PosterPracticeView()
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
    final accent = context.arcade.posterSnipe;
    final async = ref.watch(posterSnipeControllerProvider);
    final arcade = ref.watch(arcadeStateControllerProvider);

    return switch (async) {
      AsyncData(:final value) => _content(value, arcade),
      AsyncError(:final error) => ArcadeErrorView(
        message: posterErrorMessage(error),
        accent: accent,
        retryKey: const Key('poster-snipe-retry'),
        onRetry: () => ref.invalidate(posterSnipeControllerProvider),
      ),
      _ => Center(child: CircularProgressIndicator(color: accent)),
    };
  }

  Widget _content(PosterSnipeSession session, ArcadeState arcade) {
    final round = arcade.posterSnipe;
    if (!round.isFinished) {
      return PosterPlayView(session: session, guesses: round.guesses);
    }
    final streak = arcade.bonus(ArcadeMode.posterSnipe.name);
    return PosterResultView(
      puzzle: session.puzzle,
      answerTitle: round.answerTitle,
      // Offline there is only the one bundled puzzle.
      onKeepPlaying: session.puzzle.isOffline ? null : onKeepPlaying,
      result: PosterSnipeResult(
        puzzleNumber: round.puzzleNumber,
        dateKey: round.dateKey ?? '',
        won: round.status == DailyDropStatus.won,
        guessCount: round.guesses.length,
        streak: streak.streak,
        bestStreak: streak.bestStreak,
      ),
    );
  }
}
