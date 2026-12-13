import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_screen_header.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';
import '../application/charades_game_controller.dart';
import 'charades_system_ui.dart';
import 'widgets/charades_setup_view.dart';
import 'widgets/charades_stage.dart';
import 'widgets/charades_summary_view.dart';

/// Anime Forehead Charades: the guesser holds the phone to their forehead and
/// friends act out the card on it.
class ForeheadCharadesScreen extends ConsumerStatefulWidget {
  const ForeheadCharadesScreen({super.key});

  @override
  ConsumerState<ForeheadCharadesScreen> createState() =>
      _ForeheadCharadesScreenState();
}

class _ForeheadCharadesScreenState
    extends ConsumerState<ForeheadCharadesScreen> {
  @override
  void dispose() {
    CharadesSystemUi.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(charadesGameControllerProvider);
    final controller = ref.read(charadesGameControllerProvider.notifier);
    final accent = ArcadeMode.foreheadCharades.accent(context.arcade);
    final inSetup = game.phase == CharadesPhase.setup;

    return PopScope(
      // Mid-game, back returns to setup rather than leaving by accident.
      canPop: inSetup,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          CharadesSystemUi.release();
        } else {
          CharadesSystemUi.showPortrait();
          controller.backToSetup();
        }
      },
      child: Scaffold(
        body: game.inRound
            ? CharadesStage(game: game, controller: controller, accent: accent)
            : SafeArea(
                child: Column(
                  children: [
                    ArcadeScreenHeader(
                      title: inSetup ? 'Forehead Charades' : 'Time!',
                      eyebrow: 'PASS & PLAY',
                      accent: accent,
                    ),
                    Expanded(
                      child: inSetup
                          ? CharadesSetupView(
                              game: game,
                              controller: controller,
                              accent: accent,
                            )
                          : CharadesSummaryView(
                              game: game,
                              controller: controller,
                              accent: accent,
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
