import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/wordle_character.dart';

/// One search hit: portrait (or initial), name, series, and a "Guessed" tag
/// when it was already tried (and so cannot be picked).
class SuggestionRow extends StatelessWidget {
  const SuggestionRow({
    super.key,
    required this.suggestion,
    required this.guessed,
    required this.onTap,
  });

  final WordleSuggestion suggestion;
  final bool guessed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final series = suggestion.series;

    return ArcadePressable(
      semanticLabel: guessed
          ? '${suggestion.name}, already guessed'
          : suggestion.name,
      onTap: guessed ? null : onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              _Portrait(suggestion: suggestion),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      suggestion.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    if (series != null && series.isNotEmpty)
                      Text(
                        series,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (guessed)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: t.ink,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'GUESSED',
                    style: text.labelSmall!.copyWith(color: t.surface),
                  ),
                )
              else
                Icon(Icons.add_circle_outline_rounded, color: t.ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.suggestion});

  final WordleSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final url = suggestion.imageUrl;
    final initial = Center(
      child: Text(
        suggestion.name.characters.take(1).toString().toUpperCase(),
        style: context.arcadeText.titleLarge,
        textScaler: TextScaler.noScaling,
      ),
    );
    return Container(
      width: 40,
      height: 40,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.characterWordle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: url == null
          ? initial
          : Image(
              image: CachedNetworkImageProvider(url),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initial,
            ),
    );
  }
}
