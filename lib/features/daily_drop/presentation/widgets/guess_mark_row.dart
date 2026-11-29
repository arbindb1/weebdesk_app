import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/daily_drop_round.dart';

/// Wordle-style row of squares. Each mark has its own icon, not just a color.
class GuessMarkRow extends StatelessWidget {
  const GuessMarkRow({super.key, required this.marks, this.maxSquare = 40});

  final List<GuessMark> marks;
  final double maxSquare;

  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final label = marks.map(_describe).join(', ');
    return Semantics(
      label: 'Guesses: $label',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fit =
              (constraints.maxWidth - _gap * (marks.length - 1)) / marks.length;
          final side = fit.clamp(16.0, maxSquare);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, mark) in marks.indexed) ...[
                if (i > 0) const SizedBox(width: _gap),
                _MarkSquare(mark: mark, side: side),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _describe(GuessMark m) => switch (m) {
    GuessMark.correct => 'correct',
    GuessMark.wrong => 'wrong',
    GuessMark.skipped => 'skipped',
    GuessMark.unused => 'unused',
  };
}

class _MarkSquare extends StatelessWidget {
  const _MarkSquare({required this.mark, required this.side});

  final GuessMark mark;
  final double side;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final (fill, border, icon, iconColor) = switch (mark) {
      GuessMark.correct => (
        t.dailyDrop,
        t.dailyDrop,
        Icons.check_rounded,
        t.ink,
      ),
      GuessMark.wrong => (t.surface, t.ink, Icons.close_rounded, t.ink),
      GuessMark.skipped => (
        t.surface,
        t.inkMuted,
        Icons.skip_next_rounded,
        t.inkMuted,
      ),
      GuessMark.unused => (
        t.surface,
        t.inkMuted.withValues(alpha: 0.3),
        null,
        t.inkMuted,
      ),
    };

    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: t.borderRadius,
        border: Border.all(color: border, width: t.borderWidth),
      ),
      child: icon == null
          ? null
          : Icon(icon, size: side * 0.6, color: iconColor),
    );
  }
}
