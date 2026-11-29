import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_puzzle.dart';

/// One block per attempt: miss (cross), hit (check), or unused (empty).
class AttemptMeter extends StatelessWidget {
  const AttemptMeter({
    super.key,
    required this.used,
    required this.won,
    this.height = 28,
  });

  final int used;
  final bool won;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: '$used of $kPosterAttempts attempts used',
      child: Row(
        spacing: 6,
        children: [
          for (var i = 0; i < kPosterAttempts; i++)
            Expanded(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: i >= used
                      ? t.surface
                      : (won && i == used - 1 ? t.posterSnipe : t.redFlag),
                  borderRadius: BorderRadius.circular(t.radius / 2),
                  border: Border.all(color: t.ink, width: 2),
                ),
                child: i >= used
                    ? null
                    : Icon(
                        won && i == used - 1
                            ? Icons.check_rounded
                            : Icons.close_rounded,
                        size: 18,
                        color: t.ink,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
