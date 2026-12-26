import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../poster_snipe/domain/poster_snipe_models.dart';
import '../../presentation/widgets/pvp_forfeit_sheet.dart';
import '../../presentation/widgets/pvp_match_result_view.dart';
import '../application/anime_blitz_match_controller.dart';
import '../domain/anime_blitz_models.dart';
import 'widgets/blitz_countdown_overlay.dart';
import 'widgets/blitz_hud.dart';
import 'widgets/blitz_option_stack.dart';
import 'widgets/blitz_question_card.dart';
import 'widgets/blitz_timer_bar.dart';

/// Live Anime Blitz Duel 1v1 arena, driven by the server-synced controller.
class AnimeBlitzPvpScreen extends ConsumerWidget {
  const AnimeBlitzPvpScreen({super.key, required this.roomCode});

  final String roomCode;

  Future<void> _confirmForfeit(BuildContext context, WidgetRef ref) async {
    final ranked =
        ref.read(animeBlitzMatchControllerProvider(roomCode)).room?.isRanked ??
        false;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => PvpForfeitSheet(ranked: ranked),
    );
    if (ok == true) {
      await ref
          .read(animeBlitzMatchControllerProvider(roomCode).notifier)
          .forfeit();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = animeBlitzMatchControllerProvider(roomCode);
    ref.listen(provider.select((s) => s.phase), (prev, next) {
      if (next == PosterSnipePhase.finished &&
          prev != PosterSnipePhase.finished) {
        final st = ref.read(provider);
        if (pvpOutcome(st.settlement, st.myId) == PvpOutcome.victory) {
          HapticFeedback.heavyImpact();
        }
      }
    });
    final s = ref.watch(provider);
    final ctrl = ref.read(provider.notifier);
    AnimeBlitzMatchState read() => ref.read(provider);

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
    AnimeBlitzMatchState s,
    AnimeBlitzMatchController ctrl,
    AnimeBlitzMatchState Function() read,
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
    if (s.isFinished) {
      return PvpMatchResultView(
        room: s.room!,
        myId: s.myId,
        scores: s.scores,
        settlement: s.settlement,
        accent: ArcadePalette.dailyDrop,
      );
    }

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
                  Expanded(child: BlitzHud(s: s)),
                ],
              ),
              BlitzTimerBar(read: read),
              Expanded(child: BlitzQuestionCard(s: s)),
              if (ready) BlitzOptionStack(s: s, onPick: ctrl.submitAnswer),
            ],
          ),
        ),
        if (s.phase == PosterSnipePhase.countdown)
          Positioned.fill(child: BlitzCountdownOverlay(read: read)),
      ],
    );
  }
}
