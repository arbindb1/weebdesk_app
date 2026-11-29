import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/arena_run_state.dart';
import '../../domain/arena_contender.dart';
import '../../domain/arena_match.dart';
import 'contender_tile.dart';
import 'round_indicator.dart';
import 'versus_pair.dart';

/// Round indicator, the two contenders, and a one-line status.
class MatchupView extends StatelessWidget {
  const MatchupView({super.key, required this.run, required this.onPick});

  final ArenaRunState run;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final match = run.match!;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoundIndicator(run: run),
          const SizedBox(height: 12),
          Expanded(
            child: IgnorePointer(
              ignoring: run.phase != ArenaPhase.picking,
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0.15, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: VersusPair(
                  key: ValueKey('${run.rounds.length}-${run.matchIndex}'),
                  first: _tile('arena-left', match, match.left),
                  second: _tile('arena-right', match, match.right),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              _status(match),
              key: const Key('arena-status'),
              textAlign: TextAlign.center,
              style: context.arcadeText.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _status(ArenaMatch match) {
    if (run.error != null) return run.error!;
    if (match.winnerId == null) return 'Tap the one that goes through.';
    return match.crowdAgrees
        ? 'The crowd agrees with you.'
        : 'Upset! The crowd backed the other one.';
  }

  Widget _tile(String key, ArenaMatch match, ArenaContender contender) {
    final ContenderStatus status;
    if (match.winnerId != null) {
      status = match.winnerId == contender.id
          ? ContenderStatus.advances
          : ContenderStatus.out;
    } else {
      status = run.pickedId == contender.id
          ? ContenderStatus.pending
          : ContenderStatus.open;
    }
    return ContenderTile(
      key: Key(key),
      contender: contender,
      status: status,
      onTap: () => onPick(contender.id),
    );
  }
}
