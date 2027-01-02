import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/poster_snipe_controller.dart';
import '../data/poster_snipe_mock_deck.dart';
import '../data/poster_snipe_repository.dart';
import '../domain/poster_puzzle.dart';
import '../domain/poster_snipe_result.dart';
import 'widgets/poster_endless_view.dart';
import 'widgets/poster_play_view.dart';
import 'widgets/poster_result_view.dart';

class PosterSnipeScreen extends ConsumerStatefulWidget {
  const PosterSnipeScreen({super.key});

  @override
  ConsumerState<PosterSnipeScreen> createState() => _PosterSnipeScreenState();
}

class _PosterSnipeScreenState extends ConsumerState<PosterSnipeScreen> {
  late final AppLifecycleListener _lifecycle;

  /// Set once the player moves past the daily result.
  PosterPuzzle? _endless;

  /// True when the visit opened on a fresh poster because today's daily
  /// round was already over.
  bool _startedFresh = false;

  @override
  void initState() {
    super.initState();
    _startFreshIfDailyIsOver();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          ref.read(posterSnipeControllerProvider.notifier).checkDay(),
    );
  }

  /// Re-entering never shows the last game's end screen: a finished daily
  /// round gives way to a new poster. An unfinished one resumes, because its
  /// attempts are already spent.
  void _startFreshIfDailyIsOver() {
    final round = ref.read(arcadeStateControllerProvider).posterSnipe;
    final today = dateKeyOf(ref.read(clockProvider)());
    if (!round.isFinished || round.dateKey != today) return;
    _startedFresh = true;
    _endless = PosterSnipeMockDeck.random(
      Random(),
      exclude: {
        ?round.puzzleId,
        ?PosterSnipeMockDeck.idForImage(round.imageUrl),
      },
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
    final endless = _endless;
    // Fetches the title catalog on entry and keeps it for the whole visit.
    ref.watch(posterCatalogProvider);
    // The header makes room for the poster while the keyboard is up.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSize(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: typing
                  ? const SizedBox(width: double.infinity, height: 8)
                  : ArcadeScreenHeader(
                      eyebrow: endless != null
                          ? 'Endless · Poster'
                          : 'Daily · Poster',
                      title: ArcadeMode.posterSnipe.label,
                      accent: accent,
                      actions: [
                        if (_startedFresh && endless != null)
                          ArcadeIconTile(
                            key: const Key('poster-daily-result'),
                            icon: Icons.fact_check_outlined,
                            label: "Today's result",
                            accent: accent,
                            onTap: () => setState(() => _endless = null),
                          ),
                      ],
                    ),
            ),
            Expanded(
              child: endless != null
                  ? PosterEndlessView(first: endless)
                  : _DailyBody(
                      onEndless: (puzzle) => setState(() => _endless = puzzle),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyBody extends ConsumerWidget {
  const _DailyBody({required this.onEndless});

  /// Called with the first endless puzzle.
  final ValueChanged<PosterPuzzle> onEndless;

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
    final puzzle = session.puzzle;
    final answer = round.answerTitle;
    final streak = arcade.bonus(ArcadeMode.posterSnipe.name);
    return PosterResultView(
      puzzle: puzzle,
      answerTitle: answer,
      onNext: () => onEndless(
        PosterSnipeMockDeck.random(
          Random(),
          exclude: {
            puzzle.id,
            ?PosterSnipeMockDeck.idForImage(puzzle.imageUrl),
          },
        ),
      ),
      onReplay: answer == null
          ? null
          : () => onEndless(PosterSnipeMockDeck.replay(puzzle, answer)),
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
