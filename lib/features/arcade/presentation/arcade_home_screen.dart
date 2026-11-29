import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_header.dart';
import '../domain/arcade_mode.dart';
import 'arcade_mode_style.dart';
import 'widgets/mode_tile.dart';
import 'widgets/passport_progress_tile.dart';
import 'widgets/streak_pill.dart';

class ArcadeHomeScreen extends ConsumerStatefulWidget {
  const ArcadeHomeScreen({super.key});

  @override
  ConsumerState<ArcadeHomeScreen> createState() => _ArcadeHomeScreenState();
}

class _ArcadeHomeScreenState extends ConsumerState<ArcadeHomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(arcadeStateControllerProvider.notifier).checkDay(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arcade = ref.watch(arcadeStateControllerProvider);
    final t = context.arcade;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(t.gutter),
          children: [
            _TopBar(streak: arcade.dailyDrop.streak),
            const SizedBox(height: 20),
            ArcadeHeader(
              eyebrow: 'Arcade',
              title: 'Pick your game',
              accent: t.dailyDrop,
              hero: true,
            ),
            const SizedBox(height: 20),
            PassportProgressTile(
              progress: arcade.passportProgress,
              total: ArcadeState.passportTotal,
              unlocked: arcade.passport.unlocked,
              onTap: () => context.go('/passport'),
            ),
            const SizedBox(height: 24),
            for (final (i, mode) in ArcadeMode.values.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              ModeTile(
                mode: mode,
                number: i + 1,
                status: _statusFor(mode, arcade),
                stamped: arcade.stamps.contains(mode.stamp),
                onTap: mode.isAvailable && mode.route != null
                    ? () => context.push(mode.route!)
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _statusFor(ArcadeMode mode, ArcadeState s) {
    if (!mode.isAvailable) return 'Coming soon';
    return switch (mode) {
      ArcadeMode.malClash when s.malClash.highScore > 0 =>
        'Best ${s.malClash.highScore}',
      ArcadeMode.redFlagScanner when s.redFlag.archetypeId != null => 'Diagnosed',
      ArcadeMode.arena1v1 when s.arena.championId != null => 'Champion crowned',
      ArcadeMode.dailyDrop when s.dailyDrop.isFinished => 'Done today',
      _ => 'Play',
    };
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Row(
      children: [
        Expanded(
          child: Text(
            'ANIRANK',
            style: text.labelMedium!.copyWith(
              color: context.arcade.paperMuted,
              letterSpacing: 2.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        StreakPill(streak: streak),
      ],
    );
  }
}
