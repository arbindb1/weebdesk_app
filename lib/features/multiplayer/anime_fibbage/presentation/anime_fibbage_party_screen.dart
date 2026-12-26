import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../application/anime_fibbage_match_controller.dart';
import '../domain/anime_fibbage_models.dart';
import 'widgets/fibbage_bluff_pad.dart';
import 'widgets/fibbage_countdown_overlay.dart';
import 'widgets/fibbage_header.dart';
import 'widgets/fibbage_leave_sheet.dart';
import 'widgets/fibbage_party_result_view.dart';
import 'widgets/fibbage_reveal_view.dart';
import 'widgets/fibbage_voting_list.dart';

/// Live Anime Fibbage party arena (3-8 players).
class AnimeFibbagePartyScreen extends ConsumerStatefulWidget {
  const AnimeFibbagePartyScreen({super.key, required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<AnimeFibbagePartyScreen> createState() =>
      _AnimeFibbagePartyScreenState();
}

class _AnimeFibbagePartyScreenState
    extends ConsumerState<AnimeFibbagePartyScreen> {
  bool _leaving = false;

  late final _provider = animeFibbageMatchControllerProvider(widget.roomCode);

  AnimeFibbageMatchController get _ctrl => ref.read(_provider.notifier);

  Future<void> _confirmLeave() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => const FibbageLeaveSheet(),
    );
    if (ok != true) return;
    setState(() => _leaving = true);
    await _ctrl.leaveMatch();
    if (mounted) context.go('/arcade/multiplayer');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider.select((s) => s.phase), (prev, next) {
      if (next == FibbagePhase.finished && prev != FibbagePhase.finished) {
        FocusScope.of(context).unfocus();
        HapticFeedback.heavyImpact();
      }
    });
    final s = ref.watch(_provider);

    return PopScope(
      canPop: _leaving || s.isFinished || s.room == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(child: _body(context, s)),
      ),
    );
  }

  Widget _body(BuildContext context, FibbageMatchState s) {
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
                s.error ?? 'Could not load this party.',
                textAlign: TextAlign.center,
                style: text.bodyLarge!.copyWith(color: t.ink),
              ),
              ArcadeButton(
                label: 'Try Again',
                accent: t.malClash,
                onPressed: _ctrl.retry,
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
    if (s.isFinished) return FibbagePartyResultView(s: s);

    FibbageMatchState read() => ref.read(_provider);
    return Column(
      children: [
        FibbageTopBar(s: s, onLeave: _confirmLeave),
        FibbagePlayerStrip(s: s),
        FibbageTimerBar(read: read),
        FibbageSystemBanner(message: s.systemBanner),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey('${s.phase}:${s.currentRound}'),
              child: _phase(s, read),
            ),
          ),
        ),
      ],
    );
  }

  Widget _phase(FibbageMatchState s, FibbageMatchState Function() read) =>
      switch (s.phase) {
        FibbagePhase.countdown => FibbageCountdown(read: read),
        FibbagePhase.submittingLies => FibbageBluffPad(
          s: s,
          onSubmit: _ctrl.submitLie,
        ),
        FibbagePhase.voting => FibbageVotingList(
          s: s,
          onVote: _ctrl.submitVote,
        ),
        FibbagePhase.roundReveal => FibbageRevealView(s: s),
        _ => const Center(child: CircularProgressIndicator()),
      };
}
