import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/scan_result.dart';
import 'character_avatar.dart';

/// The five picks with their scores, worst offender first.
class CharacterStrip extends StatelessWidget {
  const CharacterStrip({super.key, required this.results});

  final List<ScannedCharacter> results;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final scanned in results)
          Expanded(
            child: Semantics(
              label: '${scanned.character.name}, ${scanned.score}',
              excludeSemantics: true,
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: CharacterAvatar(character: scanned.character),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${scanned.score}',
                    style: text.labelMedium!.tabular,
                    maxLines: 1,
                  ),
                  Text(
                    scanned.character.name,
                    style: text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
