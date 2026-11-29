import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/character_wordle_controller.dart';
import 'widgets/wordle_done_view.dart';
import 'widgets/wordle_play_view.dart';
import 'widgets/wordle_result_view.dart';

class CharacterWordleScreen extends ConsumerStatefulWidget {
  const CharacterWordleScreen({super.key});

  @override
  ConsumerState<CharacterWordleScreen> createState() =>
      _CharacterWordleScreenState();
}

class _CharacterWordleScreenState extends ConsumerState<CharacterWordleScreen> {
  late final AppLifecycleListener _lifecycle;

  void _checkDay() =>
      ref.read(characterWordleControllerProvider.notifier).checkDay();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkDay);
    // The provider outlives the screen, so yesterday's board may linger.
    Future.microtask(() {
      if (mounted) _checkDay();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Daily · 6 Guesses',
              title: ArcadeMode.characterWordle.label,
              accent: context.arcade.characterWordle,
            ),
            const Expanded(child: _Body()),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = context.arcade.characterWordle;
    final async = ref.watch(characterWordleControllerProvider);

    return switch (async) {
      AsyncData(:final value) => _content(ref, value),
      AsyncError(:final error) => ArcadeErrorView(
        message: apiErrorMessage(error),
        accent: accent,
        retryKey: const Key('wordle-retry'),
        onRetry: () => ref.invalidate(characterWordleControllerProvider),
      ),
      _ => Center(child: CircularProgressIndicator(color: accent)),
    };
  }

  Widget _content(WidgetRef ref, WordleSession session) {
    if (session.isDoneEarlier) {
      final progress = ref
          .watch(arcadeStateControllerProvider)
          .bonus(ArcadeMode.characterWordle.name);
      return WordleDoneView(
        streak: progress.streak,
        bestStreak: progress.bestStreak,
      );
    }
    return session.board.isFinished
        ? WordleResultView(session: session)
        : WordlePlayView(session: session);
  }
}
