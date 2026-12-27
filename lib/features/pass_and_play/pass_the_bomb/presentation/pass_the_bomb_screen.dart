import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_screen_header.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';
import '../application/bomb_game_controller.dart';
import '../domain/bomb_fuse.dart';
import 'widgets/bomb_boom_view.dart';
import 'widgets/bomb_round_view.dart';
import 'widgets/bomb_setup_view.dart';

/// Pass the Bomb: one phone, a hidden fuse, and a prompt to answer before
/// handing it on.
class PassTheBombScreen extends ConsumerWidget {
  const PassTheBombScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(bombGameControllerProvider);
    final controller = ref.read(bombGameControllerProvider.notifier);
    final accent = ArcadeMode.passTheBomb.accent(context.arcade);
    final inSetup = game.phase == BombPhase.setup;
    // Held for the life of the screen, so setup does not refetch every visit.
    ref.watch(bombPacksProvider);

    return PopScope(
      // Mid-game, back returns to setup rather than leaving by accident.
      canPop: inSetup,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.changePack();
      },
      child: Scaffold(
        body: game.phase == BombPhase.boom
            ? BombBoomView(
                game: game,
                accent: accent,
                onNext: controller.nextRound,
                onChangePack: controller.changePack,
                onExit: () {
                  // Leave the boom phase first so the pop is allowed.
                  controller.changePack();
                  final navigator = Navigator.of(context);
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => navigator.maybePop(),
                  );
                },
              )
            : SafeArea(
                child: Column(
                  children: [
                    ArcadeScreenHeader(
                      title: ArcadeMode.passTheBomb.label,
                      eyebrow: inSetup ? 'PASS & PLAY' : game.roundLabel,
                      accent: accent,
                    ),
                    Expanded(
                      child: inSetup
                          ? BombSetupView(
                              game: game,
                              controller: controller,
                              accent: accent,
                            )
                          : BombRoundView(
                              key: ValueKey(game.serial),
                              game: game,
                              controller: controller,
                              accent: accent,
                              fuse: () => BombFuse.random(
                                ref.read(bombRandomProvider),
                                min: game.prompt!.minFuseSeconds,
                                max: game.prompt!.maxFuseSeconds,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
