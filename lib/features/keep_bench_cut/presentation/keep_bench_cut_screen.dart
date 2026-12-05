import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/kbc_controller.dart';
import '../domain/kbc_trio.dart';
import 'widgets/kbc_character_card.dart';
import 'widgets/kbc_result_actions.dart';
import 'widgets/kbc_role_style.dart';
import 'widgets/kbc_step_pill.dart';
import 'widgets/kbc_top_bar.dart';
import 'widgets/kbc_verdict_badge.dart';

class KeepBenchCutScreen extends ConsumerWidget {
  const KeepBenchCutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(kbcControllerProvider);
    final round = async.isLoading ? null : async.valueOrNull;
    final verdict = round?.verdict;
    final gutter = context.arcade.gutter;

    ref.listen(kbcControllerProvider, (previous, next) {
      _react(context, previous?.valueOrNull, next.valueOrNull);
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(gutter / 2, 8, gutter, 6),
              child: KbcTopBar(
                title: round?.trio.themeTitle ?? ArcadeMode.keepBenchCut.label,
                status: _status(round),
              ),
            ),
            if (round == null)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: verdict != null
                      ? KbcVerdictBadge(verdict: verdict)
                      : KbcStepPill(next: round.nextRole),
                ),
              ),
              Expanded(child: _Cards(round: round)),
              if (round.isRevealed)
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 8),
                  child: KbcResultActions(
                    round: round,
                    onNext: ref.read(kbcControllerProvider.notifier).nextTrio,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  /// Sound and haptic for each role as it lands.
  void _react(BuildContext context, KbcRound? before, KbcRound? after) {
    if (after == null) return;
    for (final MapEntry(key: role, value: id) in after.picks.entries) {
      if (before?.picks[role] == id) continue;
      playArcadeSfx(context, role.sound);
      switch (role) {
        case KbcRole.keep:
          HapticFeedback.mediumImpact();
        case KbcRole.bench:
          HapticFeedback.lightImpact();
        case KbcRole.cut:
          HapticFeedback.heavyImpact();
      }
    }
  }

  String _status(KbcRound? round) {
    if (round == null) return 'Loading trio…';
    if (!round.isRevealed) return 'Two taps. The third gets cut.';
    return switch (round.source) {
      KbcStatsSource.counting => 'Counting your vote…',
      KbcStatsSource.live => 'Live global votes',
      KbcStatsSource.lastKnown => 'Vote not sent. Showing earlier stats.',
      KbcStatsSource.sample => 'Offline. Sample stats, not real votes.',
      KbcStatsSource.unavailable => 'Stats unavailable right now.',
    };
  }
}

class _Cards extends ConsumerWidget {
  const _Cards({required this.round});

  final KbcRound round;

  static const double _gap = 14;
  static const double _inset = 10;
  static const double _minHeight = 126;
  static const double _maxHeight = 220;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final accents = [t.malClash, t.tierList, t.characterWordle];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Share the height three ways; scroll when cards need more.
        final height = ((constraints.maxHeight - 2 * _inset - 2 * _gap) / 3)
            .clamp(_minHeight, _maxHeight);
        final width = constraints.maxWidth - 2 * t.gutter;
        final portraitWidth = math.min(height * 0.76, width * 0.36);

        return SingleChildScrollView(
          // Room for the Keep zoom, glow, and hard shadows.
          padding: EdgeInsets.symmetric(horizontal: t.gutter, vertical: _inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, character) in round.trio.characters.indexed) ...[
                if (i > 0) const SizedBox(height: _gap),
                KbcCharacterCard(
                  key: ValueKey(character.id),
                  character: character,
                  round: round,
                  accent: accents[i],
                  height: height,
                  portraitWidth: portraitWidth,
                  onTap: () => ref
                      .read(kbcControllerProvider.notifier)
                      .tap(character.id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
