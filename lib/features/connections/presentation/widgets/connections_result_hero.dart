import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/connections_board.dart';
import 'mistake_pips.dart';

/// Accent block: connected or not, and the mistakes used.
class ConnectionsResultHero extends StatelessWidget {
  const ConnectionsResultHero({super.key, required this.board});

  final ConnectionsBoard board;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Container(
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: t.connections,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                board.won ? Icons.verified_rounded : Icons.cancel_rounded,
                size: 22,
                color: t.ink,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    board.won ? 'ALL CONNECTED' : 'OUT OF MISTAKES',
                    key: const Key('connections-result-label'),
                    style: text.headlineMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${board.solved.length}/4 groups  ·  ${board.mistakes} '
            '${board.mistakes == 1 ? 'mistake' : 'mistakes'}',
            key: const Key('connections-result-summary'),
            style: text.titleMedium!.tabular,
          ),
          const SizedBox(height: 8),
          MistakePips(
            left: board.mistakesLeft,
            total: board.maxMistakes,
            showLabel: false,
          ),
        ],
      ),
    );
  }
}
