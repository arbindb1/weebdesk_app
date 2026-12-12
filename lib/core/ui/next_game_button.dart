import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/arcade/domain/arcade_mode.dart';
import 'arcade_button.dart';

/// Way out of a finished once-a-day round: jumps to the next daily mode.
class NextGameButton extends StatelessWidget {
  const NextGameButton({
    super.key,
    required this.current,
    required this.accent,
    this.beforeNavigate,
  });

  final ArcadeMode current;
  final Color accent;

  /// Runs just before navigating, e.g. to close a raw route above this screen.
  final VoidCallback? beforeNavigate;

  /// One route per [ArcadeMode.core] entry; retired modes are never targeted.
  static const Map<ArcadeMode, String> routes = {
    ArcadeMode.posterSnipe: '/arcade/poster-snipe',
    ArcadeMode.squadBuilder: '/arcade/squad-builder',
    ArcadeMode.keepBenchCut: '/arcade/keep-bench-cut',
    ArcadeMode.wouldYouRather: '/arcade/would-you-rather',
    ArcadeMode.animeBlitz: '/arcade/blitz',
    ArcadeMode.redFlagScanner: '/arcade/red-flag-scanner',
    ArcadeMode.blindRank: '/arcade/blind-rank',
    ArcadeMode.guildGatekeeper: '/arcade/gatekeeper',
    ArcadeMode.truckKunSurvival: '/arcade/truck-kun',
    ArcadeMode.animeImposter: '/arcade/imposter',
    ArcadeMode.animeGuessWho: '/arcade/guess-who',
  };

  /// The active mode after [current]; a retired [current] starts at the top.
  ArcadeMode get next {
    const modes = ArcadeMode.active;
    return modes[(modes.indexOf(current) + 1) % modes.length];
  }

  @override
  Widget build(BuildContext context) {
    return ArcadeButton(
      key: const Key('next-game'),
      label: 'Next: ${next.label}',
      icon: Icons.arrow_forward_rounded,
      accent: accent,
      onPressed: () {
        // Grab the router first: the route holding [context] may be popped.
        final router = GoRouter.of(context);
        beforeNavigate?.call();
        router.pushReplacement(routes[next]!);
      },
    );
  }
}
