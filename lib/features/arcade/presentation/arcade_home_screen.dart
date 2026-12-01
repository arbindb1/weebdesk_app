import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_footer_mark.dart';
import '../../../core/ui/arcade_section_title.dart';
import '../domain/arcade_mode.dart';
import 'arcade_mode_style.dart';
import 'widgets/bento_mode_tile.dart';
import 'widgets/daily_ticket.dart';
import 'widgets/featured_mode_grid.dart';
import 'widgets/home_greeting_strip.dart';
import 'widgets/mode_bento.dart';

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
    const daily = ArcadeMode.dailyDrop;
    // Preloads the sound effects before the first tap.
    ref.watch(arcadeSfxServiceProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: gutter),
          children: [
            _Padded(
              HomeGreetingStrip(
                streak: arcade.dailyDrop.streak,
                progress: arcade.passportProgress,
                total: ArcadeState.passportTotal,
                unlocked: arcade.passport.unlocked,
                onPassportTap: () => context.go('/passport'),
              ),
            ),
            const SizedBox(height: 16),
            _Padded(
              FeaturedModeGrid(
                modes: _featured,
                tileFor: (mode) => _tile(context, mode, arcade),
              ),
            ),
            const SizedBox(height: 28),
            const _Padded(ArcadeSectionTitle('More games')),
            const SizedBox(height: 16),
            _Padded(
              DailyTicket(
                status: _statusFor(daily, arcade),
                stamped: arcade.stamps.contains(daily.stamp),
                onTap: _openFor(context, daily),
              ),
            ),
            const SizedBox(height: 16),
            ModeBento(
              gutter: gutter,
              modes: [
                for (final m in ArcadeMode.values)
                  if (m != daily && !_featured.contains(m)) m,
              ],
              tileFor: (mode, {big = false}) =>
                  _tile(context, mode, arcade, big: big),
            ),
            const SizedBox(height: 28),
            const _Padded(ArcadeFooterMark('AniRank')),
          ],
        ),
      ),
    );
  }

  /// Shown first, in this order.
  static const List<ArcadeMode> _featured = [
    ArcadeMode.wouldYouRather,
    ArcadeMode.tierList,
    ArcadeMode.chronoDrop,
    ArcadeMode.posterSnipe,
    ArcadeMode.emojiPlot,
    ArcadeMode.squadBuilder,
    ArcadeMode.keepBenchCut,
    ArcadeMode.realOrFake,
  ];

  Widget _tile(
    BuildContext context,
    ArcadeMode mode,
    ArcadeState arcade, {
    bool big = false,
  }) => BentoModeTile(
    key: Key('mode-${mode.name}'),
    mode: mode,
    big: big,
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
      ArcadeMode.malClash when s.malClash.highScore > 0 =>
        'Best ${s.malClash.highScore}',
      ArcadeMode.redFlagScanner when s.redFlag.archetypeId != null =>
        'Diagnosed',
      ArcadeMode.arena1v1 when s.arena.championId != null => 'Champion',
      ArcadeMode.dailyDrop when s.dailyDrop.isFinished => 'Done today',
      ArcadeMode.blindRank when s.bonus(mode.name).plays > 0 =>
        'Ranked ${s.bonus(mode.name).plays}x',
      ArcadeMode.chronoDrop || ArcadeMode.realOrFake
          when s.bonus(mode.name).highScore > 0 =>
        'Best ${s.bonus(mode.name).highScore}',
      // `dailyDrop.dateKey` is always rolled to today.
      ArcadeMode.posterSnipe
          when s.posterSnipe.isFinished &&
              s.posterSnipe.dateKey == s.dailyDrop.dateKey =>
        'Done today',
      ArcadeMode.emojiPlot
          when s.emojiPlot.isFinished &&
              s.emojiPlot.dateKey == s.dailyDrop.dateKey =>
        'Done today',
      ArcadeMode.aniGrid || ArcadeMode.characterWordle || ArcadeMode.connections
          when s.bonus(mode.name).lastCompletedDateKey == s.dailyDrop.dateKey =>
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
