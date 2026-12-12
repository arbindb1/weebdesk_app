import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_footer_mark.dart';
import '../../anime_imposter/presentation/widgets/imposter_entry_tile.dart';
import '../domain/arcade_mode.dart';
import 'arcade_mode_style.dart';
import 'widgets/bento_mode_tile.dart';
import 'widgets/daily_ticket.dart';
import 'widgets/featured_mode_grid.dart';
import 'widgets/home_greeting_strip.dart';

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
      onResume: () =>
          ref.read(arcadeStateControllerProvider.notifier).checkDay(),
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
    final gutter = context.arcade.gutter;
    final hero = ArcadeMode.core.first;
    // Preloads the sound effects before the first tap.
    ref.watch(arcadeSfxServiceProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(0, gutter, 0, gutter + 32),
          children: [
            _Padded(
              HomeGreetingStrip(
                streak: arcade.bonus(hero.name).streak,
                progress: arcade.passportProgress,
                total: ArcadeState.passportTotal,
                unlocked: arcade.passport.unlocked,
                onPassportTap: () => context.go('/passport'),
              ),
            ),
            const SizedBox(height: 16),
            _Padded(
              DailyTicket(
                mode: hero,
                kicker: 'DAILY · POSTER',
                status: _statusFor(hero, arcade),
                stamped: arcade.stamps.contains(hero.stamp),
                onTap: _openFor(context, hero),
              ),
            ),
            const SizedBox(height: 12),
            _Padded(
              FeaturedModeGrid(
                modes: ArcadeMode.core.skip(1).toList(),
                tileFor: (mode) => _tile(context, mode, arcade),
              ),
            ),
            const SizedBox(height: 12),
            _Padded(
              ImposterEntryTile(
                onTap: () => context.push('/arcade/imposter'),
              ),
            ),
            const SizedBox(height: 28),
            const _Padded(ArcadeFooterMark('AniArcade')),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, ArcadeMode mode, ArcadeState arcade) =>
      BentoModeTile(
        key: Key('mode-${mode.name}'),
        mode: mode,
        status: _statusFor(mode, arcade),
        stamped: arcade.stamps.contains(mode.stamp),
        onTap: _openFor(context, mode),
      );

  static VoidCallback? _openFor(BuildContext context, ArcadeMode mode) =>
      mode.isAvailable && mode.route != null
      ? () => context.push(mode.route!)
      : null;

  static String _statusFor(ArcadeMode mode, ArcadeState s) {
    if (!mode.isAvailable) return 'Coming soon';
    return switch (mode) {
      ArcadeMode.redFlagScanner when s.redFlag.archetypeId != null =>
        'Diagnosed',
      ArcadeMode.blindRank when s.bonus(mode.name).plays > 0 =>
        'Ranked ${s.bonus(mode.name).plays}x',
      ArcadeMode.animeBlitz when s.bonus(mode.name).highScore > 0 =>
        'Best ${s.bonus(mode.name).highScore}',
      // `dailyDrop.dateKey` is always rolled to today.
      ArcadeMode.posterSnipe
          when s.posterSnipe.isFinished &&
              s.posterSnipe.dateKey == s.dailyDrop.dateKey =>
        'Done today',
      _ => 'Play',
    };
  }
}

class _Padded extends StatelessWidget {
  const _Padded(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: context.arcade.gutter),
    child: child,
  );
}
