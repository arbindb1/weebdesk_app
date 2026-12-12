import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/imposter_models.dart';
import 'imposter_widgets.dart';

/// One line of the clue recap.
class ImposterClueEntry {
  const ImposterClueEntry({
    required this.player,
    required this.word,
    required this.isImposter,
  });

  final String player;
  final String word;
  final bool isImposter;
}

/// 9:16 card body. Wrap in [ShareCardFrame] for preview and export.
class ImposterShareCard extends StatelessWidget {
  const ImposterShareCard({
    super.key,
    required this.character,
    required this.imposterName,
    required this.clues,
  });

  final ImposterCharacter character;
  final String imposterName;
  final List<ImposterClueEntry> clues;

  /// The Imposter's words are the funniest, then the rest.
  List<ImposterClueEntry> get _funniest {
    final sorted = [...clues]
      ..sort((a, b) => (b.isImposter ? 1 : 0) - (a.isImposter ? 1 : 0));
    return sorted.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        children: [
          Text('ANIME IMPOSTER', style: text.labelMedium),
          const SizedBox(height: 12),
          SizedBox(
            width: 132,
            height: 168,
            child: ImposterPortrait(character: character),
          ),
          const SizedBox(height: 8),
          Text(
            character.name,
            style: text.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            'Imposter: $imposterName',
            style: text.titleMedium!.copyWith(color: t.slashRed),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),
          for (final c in _funniest)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(c.player, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  WordBubble(word: c.word, sus: c.isImposter),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
