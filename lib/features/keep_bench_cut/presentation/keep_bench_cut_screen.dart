import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../application/kbc_controller.dart';
import 'widgets/kbc_character_card.dart';
import 'widgets/kbc_result_actions.dart';
import 'widgets/kbc_top_bar.dart';

class KeepBenchCutScreen extends ConsumerWidget {
  const KeepBenchCutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(kbcControllerProvider);
    final round = async.isLoading ? null : async.valueOrNull;

    ref.listen(kbcControllerProvider, (previous, next) {
      final wasRevealed = previous?.valueOrNull?.isRevealed ?? false;
      if (!wasRevealed && (next.valueOrNull?.isRevealed ?? false)) {
        HapticFeedback.mediumImpact();
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.arcade.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KbcTopBar(
                title: ArcadeMode.keepBenchCut.label,
                status: _status(round),
              ),
              const SizedBox(height: 12),
              if (round == null)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                Expanded(child: _Cards(round: round)),
                if (round.isRevealed) ...[
                  const SizedBox(height: 8),
                  KbcResultActions(
                    round: round,
                    onNext: ref.read(kbcControllerProvider.notifier).nextTrio,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _status(KbcRound? round) {
    if (round == null) return 'Loading trio…';
    if (!round.isRevealed) return 'One Keep, one Bench, one Cut.';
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

  static const double _gap = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final accents = [t.malClash, t.tierList, t.characterWordle];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Share the height three ways; scroll when cards need more.
        final height = math.max(
          0.0,
          (constraints.maxHeight - 2 * _gap - t.offset) / 3,
        );
        return SingleChildScrollView(
          // Room so the hard shadows are not clipped.
          padding: EdgeInsets.only(right: t.offset, bottom: t.offset),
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
                  minHeight: height,
                  onPick: (role) => ref
                      .read(kbcControllerProvider.notifier)
                      .pick(character.id, role),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
