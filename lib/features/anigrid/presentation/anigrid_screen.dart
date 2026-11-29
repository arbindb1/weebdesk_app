import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/anigrid_controller.dart';
import 'widgets/anigrid_done_view.dart';
import 'widgets/anigrid_play_view.dart';
import 'widgets/anigrid_result_view.dart';

class AniGridScreen extends ConsumerStatefulWidget {
  const AniGridScreen({super.key});

  @override
  ConsumerState<AniGridScreen> createState() => _AniGridScreenState();
}

class _AniGridScreenState extends ConsumerState<AniGridScreen> {
  late final AppLifecycleListener _lifecycle;

  void _checkDay() => ref.read(aniGridControllerProvider.notifier).checkDay();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkDay);
    // The provider outlives the screen, so a board from yesterday may linger.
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
              eyebrow: 'Daily · 3x3 Grid',
              title: ArcadeMode.aniGrid.label,
              accent: context.arcade.aniGrid,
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
    final accent = context.arcade.aniGrid;
    final async = ref.watch(aniGridControllerProvider);

    return switch (async) {
      AsyncData(:final value) => _content(ref, value),
      AsyncError(:final error) => ArcadeErrorView(
        message: apiErrorMessage(error),
        accent: accent,
        retryKey: const Key('anigrid-retry'),
        onRetry: () => ref.invalidate(aniGridControllerProvider),
      ),
      _ => Center(child: CircularProgressIndicator(color: accent)),
    };
  }

  Widget _content(WidgetRef ref, AniGridSession session) {
    if (session.isDoneEarlier) {
      final progress = ref
          .watch(arcadeStateControllerProvider)
          .bonus(ArcadeMode.aniGrid.name);
      return AniGridDoneView(
        bestScore: progress.highScore,
        streak: progress.streak,
      );
    }
    return session.board.isFinished
        ? AniGridResultView(session: session)
        : AniGridPlayView(session: session);
  }
}
