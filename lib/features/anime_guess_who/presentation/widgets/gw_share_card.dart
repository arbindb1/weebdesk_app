import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/guess_who_models.dart';
import 'gw_portrait.dart';

/// 9:16 share card (rendered inside [ShareCardFrame]).
class GwShareCard extends StatelessWidget {
  const GwShareCard({
    super.key,
    required this.won,
    required this.turns,
    required this.me,
    required this.rival,
  });

  final bool won;
  final int turns;
  final GwCharacter? me;
  final GwCharacter? rival;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        children: [
          Text(
            'ANIME GUESS WHO',
            style: text.labelMedium!.copyWith(letterSpacing: 3),
          ),
          const SizedBox(height: 8),
          Text(
            won ? 'I CRACKED IT!' : 'OUTSMARTED!',
            style: text.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            won
                ? 'Found the secret in $turns turns'
                : 'Rival got me in $turns turns',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _Side(label: 'YOU', ch: me, color: t.dailyDrop),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Side(label: 'RIVAL', ch: rival, color: t.redFlag),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.label, required this.ch, required this.color});

  final String label;
  final GwCharacter? ch;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: t.pillRadius,
            border: t.outline,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: text.labelMedium,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GwPortrait(
            url: ch?.imageUrl ?? '',
            name: ch?.name ?? '?',
            radius: 14,
            cacheWidth: 400,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ch?.name ?? '?',
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall,
        ),
      ],
    );
  }
}
