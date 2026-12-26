import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../application/poster_snipe_match_controller.dart';
import '../domain/poster_snipe_models.dart';
import 'widgets/answer_panel.dart';
import 'widgets/battle_hud.dart';
import 'widgets/countdown_overlay.dart';
import 'widgets/poster_snipe_result_view.dart';
import 'widgets/poster_viewport.dart';
import 'widgets/round_timer_bar.dart';

/// Live Poster Snipe 1v1 arena, driven by the server-synced controller.
class PosterSnipePvpScreen extends ConsumerWidget {
  const PosterSnipePvpScreen({super.key, required this.roomCode});

  final String roomCode;

  Future<void> _confirmForfeit(BuildContext context, WidgetRef ref) async {
    final ranked =
        ref.read(posterSnipeMatchControllerProvider(roomCode)).room?.isRanked ??
        false;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => _ForfeitSheet(ranked: ranked),
    );
    if (ok == true) {
      await ref
          .read(posterSnipeMatchControllerProvider(roomCode).notifier)
          .forfeit();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = posterSnipeMatchControllerProvider(roomCode);
    ref.listen(provider.select((s) => s.phase), (prev, next) {
      if (next == PosterSnipePhase.finished &&
          prev != PosterSnipePhase.finished &&
          posterSnipeOutcome(ref.read(provider)) ==
              PosterSnipeOutcome.victory) {
        HapticFeedback.heavyImpact();
      }
    });
    final s = ref.watch(provider);
    final ctrl = ref.read(provider.notifier);
    PosterSnipeMatchState read() => ref.read(provider);

    return PopScope(
      canPop: s.isFinished || s.room == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmForfeit(context, ref);
      },
      child: Scaffold(
        body: SafeArea(child: _body(context, ref, s, ctrl, read)),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    PosterSnipeMatchState s,
    PosterSnipeMatchController ctrl,
    PosterSnipeMatchState Function() read,
  ) {
    final t = context.arcade;
    final text = context.arcadeText;
    if (s.room == null) {
      if (s.loading) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Padding(
          padding: EdgeInsets.all(t.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Text(
                s.error ?? 'Could not load this match.',
                textAlign: TextAlign.center,
                style: text.bodyLarge!.copyWith(color: t.ink),
              ),
              ArcadeButton(
                label: 'Try Again',
                accent: t.malClash,
                onPressed: ctrl.retry,
              ),
              ArcadeButton(
                label: 'Back',
                accent: t.surface,
                variant: ArcadeButtonVariant.outline,
                onPressed: () => context.go('/arcade/multiplayer'),
              ),
            ],
          ),
        ),
      );
    }
    if (s.isFinished) return PosterSnipeResultView(s: s);

    final ready = s.activeRound != null;
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, t.gutter),
          child: Column(
            spacing: 10,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Forfeit',
                    icon: Icon(Icons.close_rounded, color: t.ink),
                    onPressed: () => _confirmForfeit(context, ref),
                  ),
                  Expanded(child: BattleHud(s: s)),
                ],
              ),
              RoundTimerBar(read: read),
              Expanded(child: PosterViewport(read: read)),
              if (ready) AnswerPanel(s: s, onPick: ctrl.submitAnswer),
            ],
          ),
        ),
        if (s.phase == PosterSnipePhase.countdown)
          Positioned.fill(child: CountdownOverlay(read: read)),
      ],
    );
  }
}

class _ForfeitSheet extends StatelessWidget {
  const _ForfeitSheet({required this.ranked});

  final bool ranked;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(
              'Forfeit this match?',
              style: text.titleLarge!.copyWith(color: t.ink),
            ),
            Text(
              ranked
                  ? 'Leaving counts as a loss and costs you Elo.'
                  : 'Leaving counts as a loss for this duel.',
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: t.inkMuted),
            ),
            SizedBox(
              width: double.infinity,
              child: ArcadeButton(
                label: 'Forfeit Match',
                icon: Icons.flag_rounded,
                accent: t.redFlag,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ArcadeButton(
                label: 'Keep Playing',
                accent: t.surface,
                variant: ArcadeButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
