import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/chrono_drop_state.dart';
import '../../domain/chrono_timeline.dart';
import 'chrono_score_row.dart';
import 'drop_dock.dart';
import 'timeline_list.dart';

/// Scrolling timeline above, dealt card pinned below so its reveal is always
/// in view.
class ChronoPlayView extends StatelessWidget {
  const ChronoPlayView({
    super.key,
    required this.run,
    required this.onSide,
    required this.onGap,
  });

  final ChronoDropState run;
  final ValueChanged<ChronoSide> onSide;
  final ValueChanged<int> onGap;

  /// Share of the height the dock may take before it scrolls internally
  /// (large text on short screens).
  static const double maxDockFraction = 0.65;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChronoScoreRow(
            streak: run.streak,
            best: run.best,
            isOffline: run.isOffline,
          ),
          Expanded(
            child: ListView(
              key: const Key('chrono-timeline'),
              padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
              children: timelineRows(
                run.timeline!,
                showGaps: run.usesGaps,
                onGap: run.phase == ChronoPhase.guessing ? onGap : null,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * maxDockFraction,
            ),
            child: SingleChildScrollView(
              child: DropDock(run: run, onSide: onSide),
            ),
          ),
        ],
      ),
    );
  }
}
