import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_icon_tile.dart';
import '../../../../core/ui/arcade_screen_header.dart';
import '../../../../core/ui/arcade_sheet.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';
import '../application/weeb_feud_controller.dart';
import '../application/weeb_feud_state.dart';
import 'widgets/feud_board_view.dart';
import 'widgets/feud_fast_money_view.dart';
import 'widgets/feud_setup_view.dart';
import 'widgets/feud_strike_overlay.dart';
import 'widgets/feud_summary_view.dart';

/// Weeb Feud: a host runs a survey board for two teams on one phone.
class WeebFeudScreen extends ConsumerWidget {
  const WeebFeudScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(weebFeudControllerProvider);
    final controller = ref.read(weebFeudControllerProvider.notifier);
    final accent = ArcadeMode.weebFeud.accent(context.arcade);
    final inSetup = game.phase == FeudPhase.setup;
    final onBoard = !inSetup && game.phase != FeudPhase.summary;

    return PopScope(
      // Back steps to setup; mid-match it asks first, the scores would be lost.
      canPop: inSetup,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        // The finale steps back to the results, which are already saved.
        if (game.phase == FeudPhase.fastMoney) {
          return controller.leaveFastMoney();
        }
        if (!onBoard) return controller.quit();
        final quit = await showArcadeSheet<bool>(
          context,
          _QuitSheet(accent: accent),
        );
        if (quit == true && context.mounted) controller.quit();
      },
      child: Stack(
        children: [
          Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  ArcadeScreenHeader(
                    title: ArcadeMode.weebFeud.label,
                    eyebrow: 'PASS & PLAY',
                    accent: accent,
                    actions: [
                      if (onBoard)
                        ArcadeIconTile(
                          key: const Key('feud-peek'),
                          icon: game.peek
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          label: game.peek
                              ? 'Hide answers from host'
                              : 'Host peek',
                          accent: accent,
                          onTap: controller.togglePeek,
                        ),
                    ],
                  ),
                  Expanded(
                    child: switch (game.phase) {
                      FeudPhase.setup => FeudSetupView(
                        game: game,
                        controller: controller,
                        accent: accent,
                      ),
                      FeudPhase.summary => FeudSummaryView(
                        game: game,
                        controller: controller,
                        accent: accent,
                      ),
                      FeudPhase.fastMoney => FeudFastMoneyView(
                        game: game,
                        controller: controller,
                        accent: accent,
                      ),
                      _ => FeudBoardView(
                        game: game,
                        controller: controller,
                        accent: accent,
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(child: FeudStrikeOverlay(serial: game.strikeSerial)),
        ],
      ),
    );
  }
}

class _QuitSheet extends StatelessWidget {
  const _QuitSheet({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Quit this match?', style: context.arcadeText.headlineSmall),
        Text('The scores will be lost.', style: context.arcadeText.bodyMedium),
        ArcadeButton(
          label: 'Keep Playing',
          accent: accent,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        ArcadeButton(
          key: const Key('feud-quit'),
          label: 'Quit Match',
          accent: accent,
          variant: ArcadeButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
