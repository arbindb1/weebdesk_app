import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/daily_drop_result.dart';
import 'guess_mark_row.dart';

/// 9:16 Daily Drop result. Pure: renders [result] only. Designed for the
/// 360x640 [ShareCardFrame]; wrap in one for preview or export.
class DailyDropResultCard extends StatelessWidget {
  const DailyDropResultCard({super.key, required this.result});

  final DailyDropResult result;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Padding(
      key: const Key('daily-drop-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Masthead(result: result),
          const Spacer(),
          Text(
            result.won ? 'Named it in' : 'The drop got me',
            style: text.labelMedium!.copyWith(
              color: t.inkMuted,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              result.score,
              key: const Key('daily-drop-score'),
              style: text.displayLarge!.tabular,
            ),
          ),
          if (result.answerTitle != null) ...[
            const SizedBox(height: 8),
            Text(
              result.answerTitle!.toUpperCase(),
              style: text.headlineSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 20),
          GuessMarkRow(marks: result.marks),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _Stat(label: 'Streak', value: '${result.streak}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stat(label: 'Best', value: '${result.bestStreak}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  const _Masthead({required this.result});

  final DailyDropResult result;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final number = result.puzzleNumber > 0
        ? '#${result.puzzleNumber}'
        : result.dateKey;

    return Row(
      children: [
        Expanded(
          child: Text(
            'DAILY DROP',
            style: text.titleLarge!.copyWith(letterSpacing: 1),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: t.borderRadius,
            border: Border.all(color: t.ink, width: t.borderWidth),
          ),
          child: Text(
            number,
            style: text.labelMedium!.copyWith(color: t.ink).tabular,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: t.dailyDrop, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: text.labelSmall!.copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 2),
          Text(value, style: text.headlineMedium!.tabular, maxLines: 1),
        ],
      ),
    );
  }
}
