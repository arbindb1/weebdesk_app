import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../application/guess_who_controller.dart';
import '../domain/guess_who_models.dart';
import 'widgets/gw_action_tray.dart';
import 'widgets/gw_board_grid.dart';
import 'widgets/gw_hud.dart';
import 'widgets/gw_lobby_view.dart';
import 'widgets/gw_portrait.dart';
import 'widgets/gw_result_view.dart';

class GuessWhoScreen extends ConsumerWidget {
  const GuessWhoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(guessWhoControllerProvider.select((s) => s.phase));
    return Scaffold(
      backgroundColor: context.arcade.canvas,
      body: SafeArea(
        bottom: false,
        child: switch (phase) {
          GwPhase.lobby => const GwLobbyView(),
          GwPhase.waitingJoin => const GwWaitingJoinView(),
          GwPhase.finished => const GwResultView(),
          _ => const _BoardView(),
        },
      ),
    );
  }
}

class _BoardView extends ConsumerWidget {
  const _BoardView();

  Future<void> _confirmGuess(
    BuildContext context,
    WidgetRef ref,
    GwCharacter ch,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _GuessDialog(character: ch),
    );
    if (ok == true) ref.read(guessWhoControllerProvider.notifier).guess(ch.id);
  }

  void _exit(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/arcade');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final s = ref.watch(guessWhoControllerProvider);
    final c = ref.read(guessWhoControllerProvider.notifier);
    final picking = s.phase == GwPhase.pick;
    final playing = s.phase == GwPhase.playing;

    void Function(GwCharacter)? cardTap;
    if (picking) {
      cardTap = s.busy ? null : (ch) => c.pickCharacter(ch.id);
    } else if (playing) {
      cardTap = (ch) {
        if (s.guessMode) {
          if (!s.crossed.contains(ch.id) && s.myTurn && !s.busy) {
            _confirmGuess(context, ref, ch);
          }
        } else {
          c.toggleCross(ch.id);
        }
      };
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Column(
        children: [
          if (playing) ...[
            Row(
              children: [
                ArcadeIconTile(
                  icon: Icons.arrow_back,
                  label: 'Leave game',
                  accent: t.characterWordle,
                  onTap: () => _exit(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: GwSecretPill(character: s.byId(s.mySecretId)),
                  ),
                ),
                const SizedBox(width: 8),
                GwTurnPill(myTurn: s.myTurn, busy: s.busy),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${s.remaining} / ${s.board.length} suspects left',
                style: context.arcadeText.labelMedium,
              ),
            ),
            const SizedBox(height: 4),
            GwToastBanner(text: s.error ?? s.toast, error: s.error != null),
          ] else
            Row(
              children: [
                ArcadeIconTile(
                  icon: Icons.arrow_back,
                  label: 'Leave game',
                  accent: t.characterWordle,
                  onTap: () => _exit(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PickBanner(
                    waiting: s.phase == GwPhase.waitingRival,
                    error: s.error,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Expanded(
            child: GwBoardGrid(
              board: s.board,
              crossed: s.crossed,
              delays: s.elimDelays,
              mySecretId: s.mySecretId,
              guessMode: s.guessMode,
              onTap: cardTap,
            ),
          ),
          if (playing) ...[
            const SizedBox(height: 8),
            GwActionTray(
              asked: s.asked,
              myTurn: s.myTurn && !s.busy,
              guessMode: s.guessMode,
              onAsk: c.ask,
              onToggleGuess: () => c.setGuessMode(!s.guessMode),
            ),
          ],
        ],
      ),
    );
  }
}

class _PickBanner extends StatelessWidget {
  const _PickBanner({required this.waiting, this.error});

  final bool waiting;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final label =
        error ??
        (waiting
            ? 'WAITING FOR RIVAL TO PICK...'
            : 'TAP YOUR SECRET CHARACTER');
    return Container(
      height: 48,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: error != null ? t.redFlag : t.ink,
        borderRadius: t.borderRadius,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: context.arcadeText.titleLarge!.copyWith(
            color: error != null ? t.ink : t.surface,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _GuessDialog extends StatelessWidget {
  const _GuessDialog({required this.character});

  final GwCharacter character;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: t.borderRadius,
        side: BorderSide(color: t.ink, width: t.borderWidth),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('FINAL GUESS?', style: text.titleLarge),
            const SizedBox(height: 10),
            SizedBox(
              width: 110,
              height: 140,
              child: GwPortrait(
                url: character.imageUrl,
                name: character.name,
                radius: 14,
                cacheWidth: 330,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              character.name,
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
            const SizedBox(height: 2),
            Text('A wrong guess loses the game.', style: text.bodySmall),
            const SizedBox(height: 14),
            ArcadeButton(
              label: "Yes, that's them!",
              accent: t.redFlag,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 8),
            ArcadeButton(
              label: 'Not yet',
              accent: t.surface,
              variant: ArcadeButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
