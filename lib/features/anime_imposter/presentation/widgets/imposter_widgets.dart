import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/imposter_models.dart';

/// Accent used across the Imposter screens.
Color imposterAccent(BuildContext context) => context.arcade.tierList;

/// Two-option pill switch.
class ImposterTabs extends StatelessWidget {
  const ImposterTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.pillRadius,
        border: t.outline,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: ArcadePressable(
                semanticLabel: labels[i],
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? imposterAccent(context) : null,
                    borderRadius: t.pillRadius,
                    border: i == index
                        ? Border.all(color: t.ink, width: t.borderWidth)
                        : null,
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.arcadeText.labelLarge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Face-first portrait with an initial fallback. Fills its parent.
class ImposterPortrait extends StatelessWidget {
  const ImposterPortrait({super.key, required this.character});

  final ImposterCharacter character;

  static ImageProvider? artFor(ImposterCharacter c) =>
      c.imageUrl == null ? null : CachedNetworkImageProvider(c.imageUrl!);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final url = character.imageUrl;
    final fallback = Center(
      child: Text(
        character.name.characters.take(1).toString().toUpperCase(),
        style: context.arcadeText.displaySmall,
        textScaler: TextScaler.noScaling,
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              width: double.infinity,
              height: double.infinity,
              fadeInDuration: Duration.zero,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

/// What a player is dealt: the character, or the red IMPOSTER card.
class SecretCardBody extends StatelessWidget {
  const SecretCardBody({super.key, required this.secret, this.portraitSize = 120});

  final ImposterSecret secret;
  final double portraitSize;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    if (secret.isImposter) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.slashRed,
          borderRadius: t.borderRadius,
          border: t.outline,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'IMPOSTER',
              style: text.headlineMedium!.copyWith(color: t.surface),
              maxLines: 1,
            ),
            const SizedBox(height: 4),
            Text(
              secret.hint == null
                  ? 'Blend in. Guess the character.'
                  : 'Hint: ${secret.hint}',
              textAlign: TextAlign.center,
              style: text.titleMedium!.copyWith(color: t.surface),
            ),
          ],
        ),
      );
    }
    final c = secret.character ?? const ImposterCharacter(name: '???');
    return Row(
      children: [
        SizedBox(
          width: portraitSize * 0.75,
          height: portraitSize,
          child: ImposterPortrait(character: c),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('YOUR CHARACTER', style: text.labelSmall),
              Text(c.name, style: text.titleLarge, maxLines: 2),
              if (c.series != null)
                Text(c.series!, style: text.bodySmall, maxLines: 1),
            ],
          ),
        ),
      ],
    );
  }
}

/// Manga speech bubble holding one clue word.
class WordBubble extends StatelessWidget {
  const WordBubble({super.key, required this.word, this.sus = false});

  final String word;
  final bool sus;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      constraints: const BoxConstraints(maxWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: sus ? t.redFlag : t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      child: Text(
        word,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.arcadeText.labelLarge,
      ),
    );
  }
}
