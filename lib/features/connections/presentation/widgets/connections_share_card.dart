import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/connections_puzzle.dart';
import 'group_banner.dart';

/// 9:16 spoiler-free result: one row of four colored squares per guess, no
/// titles or categories. Pure; wrap in a [ShareCardFrame] for preview or
/// export.
class ConnectionsShareCard extends StatelessWidget {
  const ConnectionsShareCard({
    super.key,
    required this.rows,
    required this.won,
    required this.mistakes,
    required this.puzzleNumber,
    required this.dateKey,
    required this.streak,
  });

  /// From `ConnectionsBoard.shareRows`; null squares are unknown.
  final List<List<ConnectionsTier?>> rows;
  final bool won;
  final int mistakes;
  final int puzzleNumber;
  final String dateKey;
  final int streak;

  static const double gap = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final number = puzzleNumber > 0 ? '#$puzzleNumber' : dateKey;

    return Padding(
      key: const Key('connections-share-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('ANICONNECTIONS', style: text.displayMedium),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text(number, style: text.labelMedium!.tabular)),
              _ResultPill(won: won, mistakes: mistakes),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final n = max(rows.length, 1);
                final side = min(
                  (c.maxWidth - gap * (kGroupSize - 1)) / kGroupSize,
                  (c.maxHeight - gap * (n - 1)) / n,
                );
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: gap,
                    children: [
                      for (final row in rows)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: gap,
                          children: [
                            for (final tier in row)
                              _Square(tier: tier, side: side),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: t.borderRadius,
              border: t.outline,
            ),
            child: Text(
              'STREAK $streak',
              key: const Key('connections-card-streak'),
              textAlign: TextAlign.center,
              style: text.headlineSmall!.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _Square extends StatelessWidget {
  const _Square({required this.tier, required this.side});

  final ConnectionsTier? tier;
  final double side;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final tier = this.tier;
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tier?.fill(t) ?? t.hintMiss,
        borderRadius: BorderRadius.circular(side * 0.18),
        border: Border.all(color: t.ink, width: 2.5),
      ),
      child: Text(
        tier?.letter ?? '?',
        style: context.arcadeText.labelMedium!.copyWith(fontSize: side * 0.28),
      ),
    );
  }
}

class _ResultPill extends StatelessWidget {
  const _ResultPill({required this.won, required this.mistakes});

  final bool won;
  final int mistakes;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.connections,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            won ? Icons.verified_rounded : Icons.cancel_rounded,
            size: 16,
            color: t.ink,
          ),
          const SizedBox(width: 4),
          Text(
            won ? '$mistakes MISS' : 'STUMPED',
            style: context.arcadeText.titleLarge!.tabular,
          ),
        ],
      ),
    );
  }
}
