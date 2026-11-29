import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/connections_controller.dart';
import 'widgets/connections_done_view.dart';
import 'widgets/connections_play_view.dart';
import 'widgets/connections_result_view.dart';

class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  late final AppLifecycleListener _lifecycle;

  void _checkDay() =>
      ref.read(connectionsControllerProvider.notifier).checkDay();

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
              eyebrow: 'Daily · 4 Groups',
              title: ArcadeMode.connections.label,
              accent: context.arcade.connections,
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
    final accent = context.arcade.connections;
    final async = ref.watch(connectionsControllerProvider);

    return switch (async) {
      AsyncData(:final value) => _content(ref, value),
      AsyncError(:final error) => ArcadeErrorView(
        message: apiErrorMessage(error),
        accent: accent,
        retryKey: const Key('connections-retry'),
        onRetry: () => ref.invalidate(connectionsControllerProvider),
      ),
      _ => Center(child: CircularProgressIndicator(color: accent)),
    };
  }

  Widget _content(WidgetRef ref, ConnectionsSession session) {
    if (session.isDoneEarlier) {
      final progress = ref
          .watch(arcadeStateControllerProvider)
          .bonus(ArcadeMode.connections.name);
      return ConnectionsDoneView(
        streak: progress.streak,
        bestStreak: progress.bestStreak,
      );
    }
    return session.board.isFinished
        ? ConnectionsResultView(session: session)
        : ConnectionsPlayView(session: session);
  }
}
