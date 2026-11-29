import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/daily_drop_controller.dart';
import '../domain/daily_drop_result.dart';
import '../domain/daily_drop_round.dart';
import 'widgets/play_view.dart';
import 'widgets/result_view.dart';

class DailyDropScreen extends StatelessWidget {
  const DailyDropScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Mode 01 · Daily',
              title: 'Daily Drop',
              accent: t.dailyDrop,
            ),
            const Expanded(child: _DailyDropBody()),
          ],
        ),
      ),
    );
  }
}

class _DailyDropBody extends ConsumerWidget {
  const _DailyDropBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dailyDropControllerProvider);
    final progress = ref.watch(arcadeStateControllerProvider).dailyDrop;

    return switch (async) {
      AsyncData(:final value) => _content(value, progress),
      AsyncError(:final error) => _LoadError(
        message: apiErrorMessage(error),
        onRetry: () => ref.invalidate(dailyDropControllerProvider),
      ),
      _ => Center(
        child: CircularProgressIndicator(color: context.arcade.dailyDrop),
      ),
    };
  }

  Widget _content(DailyDropSession session, DailyDropState progress) {
    final round = DailyDropRound(puzzle: session.puzzle, progress: progress);
    if (round.isFinished) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ResultView(
          result: DailyDropResult.fromRound(round, answerTitle: session.answer?.title),
        ),
      );
    }
    return PlayView(round: round, session: session);
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Padding(
      padding: EdgeInsets.all(t.gutter),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.arcadeText.bodyMedium,
          ),
          const SizedBox(height: 16),
          ArcadeButton(
            key: const Key('daily-drop-retry'),
            label: 'Retry',
            icon: Icons.refresh_rounded,
            accent: t.dailyDrop,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
